"""Automatic asset pipeline for Mulle Mekk & Bygde-Grand Prix.

Reads tools/sheet_manifest.json and processes all 64 canonical Google Drive files
placed inside assets/raw_sheets/:
  - mode='sprite': grid crop (uniform 'grid': [r, c] OR per-row 'row_cols': [4, 3]),
    alpha trim + 8px padding, edge warning, center/bottom anchor in 512x512 PNG
  - mode='seamless_tile': exact quadrant crop with ZERO padding, resized to 1024x1024 PNG
  - mode='copy_raw': copies clean 16:9 backgrounds/maps/UI boards directly to canonical target path
"""
import json
import shutil
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT / "assets" / "raw_sheets"
MANIFEST_PATH = ROOT / "tools" / "sheet_manifest.json"


def _process_sprite_sheet(src: Path, cfg: dict) -> tuple[int, int]:
    img = Image.open(src).convert("RGBA")
    if "row_cols" in cfg:
        row_cols = [int(x) for x in cfg["row_cols"]]
        rows = len(row_cols)
    else:
        rows, cols = int(cfg["grid"][0]), int(cfg["grid"][1])
        row_cols = [cols] * rows

    out_size = int(cfg.get("size", 512))
    anchor = cfg.get("anchor", "center")
    out_dir = ROOT / cfg["out_dir"]
    out_dir.mkdir(parents=True, exist_ok=True)
    names = cfg["names"]

    w, h = img.size
    cell_h = h // rows
    saved = 0
    warnings = 0
    idx = 0

    for r, cols_in_row in enumerate(row_cols):
        y0 = r * cell_h
        y1 = h if r == rows - 1 else (r + 1) * cell_h
        cell_w = w // cols_in_row
        for c in range(cols_in_row):
            if idx >= len(names):
                break
            x0 = c * cell_w
            x1 = w if c == cols_in_row - 1 else (c + 1) * cell_w
            cell = img.crop((x0, y0, x1, y1))
            bbox = cell.getbbox()
            if not bbox:
                print(f"[WARN] Tom celle i {src.name} -> {names[idx]}")
                warnings += 1
                idx += 1
                continue

            left, top, right, bottom = bbox
            if left <= 2 or top <= 2 or right >= (x1 - x0) - 2 or bottom >= (y1 - y0) - 2:
                print(f"[WARN] Nær cellekant i {src.name}:{names[idx]}")
                warnings += 1

            pad = 8
            cell = cell.crop((
                max(0, left - pad),
                max(0, top - pad),
                min(x1 - x0, right + pad),
                min(y1 - y0, bottom + pad),
            ))
            cell.thumbnail((out_size - 16, out_size - 16), Image.Resampling.LANCZOS)
            canvas = Image.new("RGBA", (out_size, out_size), (0, 0, 0, 0))
            paste_x = (out_size - cell.width) // 2
            if anchor == "bottom":
                paste_y = out_size - cell.height - 8
            else:
                paste_y = (out_size - cell.height) // 2
            canvas.paste(cell, (paste_x, paste_y), cell)
            canvas.save(out_dir / f"{names[idx]}.png")
            saved += 1
            idx += 1
    return saved, warnings


def _process_seamless_tiles(src: Path, cfg: dict) -> int:
    img = Image.open(src).convert("RGB")
    rows, cols = int(cfg["grid"][0]), int(cfg["grid"][1])
    out_size = int(cfg.get("size", 1024))
    out_dir = ROOT / cfg["out_dir"]
    out_dir.mkdir(parents=True, exist_ok=True)
    names = cfg["names"]
    extra_copy = cfg.get("extra_copy", {})

    w, h = img.size
    cell_w, cell_h = w // cols, h // rows
    saved = 0
    idx = 0
    for r in range(rows):
        for c in range(cols):
            if idx >= len(names):
                break
            tile = img.crop((c * cell_w, r * cell_h, (c + 1) * cell_w, (r + 1) * cell_h))
            tile = tile.resize((out_size, out_size), Image.Resampling.LANCZOS)
            out_file = out_dir / f"{names[idx]}.png"
            tile.save(out_file)
            if names[idx] in extra_copy:
                extra_dst = ROOT / extra_copy[names[idx]]
                extra_dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(out_file, extra_dst)
            saved += 1
            idx += 1
    return saved


def slice_all() -> None:
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    deprecated = {d["filename"] for d in manifest.get("_meta", {}).get("deprecated_files", [])}
    for dep in sorted(deprecated):
        if (RAW_DIR / dep).exists():
            print(f"[DEPRECATED] Ignorerer utdatert fil i raw_sheets/: {dep} (kan slettes)")

    total_files = 0
    total_outputs = 0
    total_warnings = 0
    missing = []

    for filename, cfg in manifest["sheets"].items():
        src = RAW_DIR / filename
        if not src.exists():
            missing.append(filename)
            continue
        mode = cfg["mode"]
        if mode == "sprite":
            s, w = _process_sprite_sheet(src, cfg)
            total_outputs += s
            total_warnings += w
            print(f"[OK] {filename} -> {s} sprites i {cfg['out_dir']}/")
        elif mode == "seamless_tile":
            s = _process_seamless_tiles(src, cfg)
            total_outputs += s
            print(f"[OK] {filename} -> {s} sømløse fliser i {cfg['out_dir']}/")
        elif mode == "copy_raw":
            dst = ROOT / cfg["out_path"]
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
            total_outputs += 1
            print(f"[OK] {filename} -> {cfg['out_path']}")
        total_files += 1

    print(f"\nOppsummering: {total_files} råfiler behandlet -> {total_outputs} assets opprettet ({total_warnings} kantadvarsler).")
    if missing:
        print(f"Mangler {len(missing)} filer i assets/raw_sheets/ (last ned fra Google Drive 'Mulle Mekk - Stilark'):")
        for m in missing[:10]:
            print(f"  - {m}")
        if len(missing) > 10:
            print(f"  ... og {len(missing) - 10} til.")


if __name__ == "__main__":
    slice_all()
