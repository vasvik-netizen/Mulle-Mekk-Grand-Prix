"""Silence-based audio slicer for Mulle Mekk & Bygde-Grand Prix.

Cuts a single WAV file containing multiple sound effects separated by silence
into individual, trimmed, peak-normalized WAV files based on tools/audio_slice_manifest.json.

Zero external Python dependencies (uses Python stdlib only).
If input is .mp3 or .ogg, automatically converts via ffmpeg if installed on PATH.

Usage:
    python tools/slice_audio.py
    python tools/slice_audio.py --input path/to/strip.wav --out-dir assets/audio/sfx --prefix custom_sfx
"""
import argparse
import json
import math
import shutil
import struct
import subprocess
import tempfile
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW_AUDIO_DIR = ROOT / "assets" / "raw_audio"
MANIFEST_PATH = ROOT / "tools" / "audio_slice_manifest.json"


def _ensure_wav(src: Path, tmp_dir: Path) -> Path:
    if src.suffix.lower() == ".wav":
        return src
    ffmpeg = shutil.which("ffmpeg")
    if not ffmpeg:
        raise RuntimeError(
            f"Kan ikke lese {src.name} uten ffmpeg. Konverter til 16-bit WAV eller installer ffmpeg."
        )
    out_wav = tmp_dir / f"{src.stem}.wav"
    subprocess.run(
        [ffmpeg, "-y", "-i", str(src), "-ac", "1", "-ar", "44100", "-sample_fmt", "s16", str(out_wav)],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    return out_wav


def _read_wav_mono(path: Path) -> tuple[list[float], int]:
    with wave.open(str(path), "rb") as wf:
        ch = wf.getnchannels()
        sw = wf.getsampwidth()
        sr = wf.getframerate()
        nframes = wf.getnframes()
        raw = wf.readframes(nframes)

    if sw != 2:
        raise ValueError(f"Støtter kun 16-bit PCM WAV (fant {sw * 8}-bit i {path.name}).")

    total_samples = nframes * ch
    ints = struct.unpack(f"<{total_samples}h", raw)
    if ch == 1:
        samples = [s / 32768.0 for s in ints]
    else:
        samples = [
            sum(ints[i + c] for c in range(ch)) / (ch * 32768.0)
            for i in range(0, total_samples, ch)
        ]
    return samples, sr


def _write_wav_mono(path: Path, samples: list[float], sr: int, peak_db: float = -1.5) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    peak = max((abs(s) for s in samples), default=0.0)
    target = 10.0 ** (peak_db / 20.0)
    scale = (target / peak) if peak > 1e-9 else 1.0

    # 5ms fade-in / 12ms fade-out to avoid clicks
    fi = min(len(samples) // 3, int(sr * 0.005))
    fo = min(len(samples) // 3, int(sr * 0.012))

    out_ints: list[int] = []
    n = len(samples)
    for i, s in enumerate(samples):
        val = s * scale
        if fi > 0 and i < fi:
            val *= i / fi
        if fo > 0 and i >= n - fo:
            val *= (n - 1 - i) / fo
        ival = max(-32768, min(32767, int(round(val * 32767.0))))
        out_ints.append(ival)

    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(struct.pack(f"<{len(out_ints)}h", *out_ints))


def detect_segments(
    samples: list[float],
    sr: int,
    threshold_db: float = -36.0,
    min_silence_ms: float = 180.0,
    min_sound_ms: float = 20.0,
    pad_ms: float = 20.0,
) -> list[tuple[int, int]]:
    win = max(1, int(sr * 0.005))  # 5ms RMS window
    thresh = 10.0 ** (threshold_db / 20.0)
    min_sil_wins = max(1, int(min_silence_ms / 5.0))
    min_snd_wins = max(1, int(min_sound_ms / 5.0))
    pad_samples = int(sr * pad_ms / 1000.0)

    is_loud: list[bool] = []
    for i in range(0, len(samples), win):
        chunk = samples[i : i + win]
        rms = math.sqrt(sum(s * s for s in chunk) / max(1, len(chunk)))
        is_loud.append(rms >= thresh)

    segments: list[tuple[int, int]] = []
    in_seg = False
    seg_start = 0
    sil_count = 0

    for w_idx, loud in enumerate(is_loud):
        if loud:
            if not in_seg:
                in_seg = True
                seg_start = w_idx
            sil_count = 0
        else:
            if in_seg:
                sil_count += 1
                if sil_count >= min_sil_wins:
                    seg_end = w_idx - sil_count + 1
                    if seg_end - seg_start >= min_snd_wins:
                        s0 = max(0, seg_start * win - pad_samples)
                        s1 = min(len(samples), seg_end * win + pad_samples)
                        segments.append((s0, s1))
                    in_seg = False
                    sil_count = 0

    if in_seg:
        seg_end = len(is_loud) - sil_count
        if seg_end - seg_start >= min_snd_wins:
            s0 = max(0, seg_start * win - pad_samples)
            s1 = min(len(samples), seg_end * win + pad_samples)
            segments.append((s0, s1))

    return segments


def slice_file(
    src: Path,
    out_dir: Path,
    names: list[str] | None = None,
    prefix: str = "clip",
    threshold_db: float = -36.0,
    min_silence_ms: float = 180.0,
    min_sound_ms: float = 20.0,
) -> list[Path]:
    with tempfile.TemporaryDirectory() as tmp:
        wav_path = _ensure_wav(src, Path(tmp))
        samples, sr = _read_wav_mono(wav_path)

    segs = detect_segments(samples, sr, threshold_db, min_silence_ms, min_sound_ms)
    written: list[Path] = []
    for idx, (s0, s1) in enumerate(segs):
        if names and idx < len(names):
            fname = names[idx]
        else:
            fname = f"{prefix}_{idx + 1:02d}"
        if not fname.endswith(".wav"):
            fname += ".wav"
        dst = out_dir / fname
        _write_wav_mono(dst, samples[s0:s1], sr)
        written.append(dst)
        dur_ms = (s1 - s0) * 1000.0 / sr
        print(f"  [OK] {dst.relative_to(ROOT) if dst.is_relative_to(ROOT) else dst} ({dur_ms:.0f} ms)")

    if names and len(segs) != len(names):
        print(f"  [WARN] {src.name}: fant {len(segs)} klipp, forventet {len(names)} (juster threshold_db / min_silence_ms).")
    return written


def run_manifest() -> None:
    if not MANIFEST_PATH.exists():
        print(f"[SKIP] Mangler {MANIFEST_PATH}")
        return
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    found_any = False
    for filename, cfg in manifest.get("strips", {}).items():
        src = RAW_AUDIO_DIR / filename
        if not src.exists():
            print(f"[SKIP] Mangler råfil i assets/raw_audio/: {filename}")
            continue
        found_any = True
        print(f"[SLICE] {filename}...")
        slice_file(
            src=src,
            out_dir=ROOT / cfg["out_dir"],
            names=cfg.get("names"),
            threshold_db=float(cfg.get("threshold_db", -36.0)),
            min_silence_ms=float(cfg.get("min_silence_ms", 180.0)),
            min_sound_ms=float(cfg.get("min_sound_ms", 60.0)),
        )
    if not found_any:
        print("Ingen samle-lydfiler funnet i assets/raw_audio/ ennå. Legg inn en WAV-fil og kjør igjen.")


def main() -> None:
    parser = argparse.ArgumentParser(description="Klipp samlede lydklipp til individuelle WAV-filer.")
    parser.add_argument("--input", type=Path, help="Valgfri enkeltfil å klippe direkte.")
    parser.add_argument("--out-dir", type=Path, default=ROOT / "assets" / "audio" / "sfx")
    parser.add_argument("--prefix", type=str, default="sfx_clip")
    parser.add_argument("--threshold-db", type=float, default=-36.0)
    parser.add_argument("--min-silence-ms", type=float, default=180.0)
    parser.add_argument("--min-sound-ms", type=float, default=20.0)
    args = parser.parse_args()

    if args.input:
        slice_file(args.input, args.out_dir, prefix=args.prefix, threshold_db=args.threshold_db, min_silence_ms=args.min_silence_ms, min_sound_ms=args.min_sound_ms)
    else:
        run_manifest()


if __name__ == "__main__":
    main()
