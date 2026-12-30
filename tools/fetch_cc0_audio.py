"""CC0 Audio Pack Helper for Mulle Mekk & Bygde-Grand Prix.

Helps you fetch verified CC0 (public domain) sound packs on your PC and unpack
them into assets/raw_audio/cc0_packs/, so you can upgrade any procedural placeholder
in assets/audio/ with real studio foley & recordings.

Usage:
    python tools/fetch_cc0_audio.py --list
    python tools/fetch_cc0_audio.py --open-pages
    python tools/fetch_cc0_audio.py --download-github
    python tools/fetch_cc0_audio.py --unpack-dir ~/Downloads
"""
import argparse
import shutil
import urllib.request
import webbrowser
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CC0_DIR = ROOT / "assets" / "raw_audio" / "cc0_packs"

VERIFIED_CC0_PACKS = [
    {
        "id": "kenney_impact_sounds",
        "name": "Kenney Impact Sounds (130 CC0 foley/metall/tre-slag)",
        "license": "CC0 1.0",
        "page_url": "https://kenney.nl/assets/impact-sounds",
        "direct_zip": "",
        "good_for": ["part_attach_thud", "wrench_ratchet", "winch_crank", "mud_squelch"],
    },
    {
        "id": "kenney_interface_sounds",
        "name": "Kenney Interface Sounds (100 CC0 klikk, brytere & UI)",
        "license": "CC0 1.0",
        "page_url": "https://kenney.nl/assets/interface-sounds",
        "direct_zip": "https://github.com/Calinou/kenney-interface-sounds/archive/refs/heads/master.zip",
        "good_for": ["switch_click", "part_detach_pop", "camera_shutter"],
    },
    {
        "id": "kenney_rpg_audio",
        "name": "Kenney RPG Audio (CC0 fottrinn, dører, metall & klikk)",
        "license": "CC0 1.0",
        "page_url": "https://kenney.nl/assets/rpg-audio",
        "direct_zip": "",
        "good_for": ["part_attach_thud", "wrench_ratchet", "winch_crank"],
    },
    {
        "id": "oga_car_engine_loops",
        "name": "OpenGameArt — Racing Car Engine Sound Loops (CC0)",
        "license": "CC0 1.0",
        "page_url": "https://opengameart.org/content/racing-car-engine-sound-loops",
        "direct_zip": "",
        "good_for": ["engine_v8_loop", "engine_mower_loop"],
    },
    {
        "id": "oga_water_splashes",
        "name": "OpenGameArt — 40 CC0 Water / Splash / Slime SFX",
        "license": "CC0 1.0",
        "page_url": "https://opengameart.org/content/40-cc0-water-splash-slime-sfx",
        "direct_zip": "",
        "good_for": ["water_splash", "mud_squelch"],
    },
    {
        "id": "oga_short_water_splashes",
        "name": "OpenGameArt — 6 Short Water Splashes (CC0)",
        "license": "CC0 1.0",
        "page_url": "https://opengameart.org/content/6-short-water-splashes",
        "direct_zip": "",
        "good_for": ["water_splash"],
    },
    {
        "id": "oga_100_cc0_sfx",
        "name": "OpenGameArt — 100 CC0 SFX & 100 CC0 SFX #2 (rubberduck)",
        "license": "CC0 1.0",
        "page_url": "https://opengameart.org/content/100-cc0-sfx",
        "direct_zip": "",
        "good_for": ["brass_horn", "phone_ring", "welding_spark", "paint_spray", "rocket_boost"],
    },
    {
        "id": "pixelfx_vehicle_cc0",
        "name": "Pixelfx — Vehicle & Engine Sound Effects (7 CC0 WAV)",
        "license": "CC0 1.0",
        "page_url": "https://pixelfx.io/sfx/category/vehicle/",
        "direct_zip": "",
        "good_for": ["engine_mower_loop", "engine_v8_loop", "engine_outboard_loop"],
    },
    {
        "id": "freesound_cc0_animals",
        "name": "Freesound.org — Søk med filter 'Creative Commons 0' (hund, ku, horn, trekkspill)",
        "license": "CC0 1.0 (husk å filtrere på CC0!)",
        "page_url": "https://freesound.org/search/?q=dog+bark&f=license%3A%22Creative+Commons+0%22",
        "direct_zip": "",
        "good_for": ["buffa_bark", "buffa_happy", "cow_moo", "foghorn", "radio_cozy_accordion"],
    },
]


def list_packs() -> None:
    print("=== Verifiserte CC0-lydpakker for Mulle Mekk & Bygde-Grand Prix ===\n")
    for p in VERIFIED_CC0_PACKS:
        dl = " [direkte ZIP]" if p["direct_zip"] else ""
        print(f"- {p['name']}{dl}")
        print(f"  Lisens : {p['license']}")
        print(f"  URL    : {p['page_url']}")
        print(f"  Passer : {', '.join(p['good_for'])}\n")


def open_pages() -> None:
    for p in VERIFIED_CC0_PACKS:
        print(f"[OPEN] {p['page_url']}")
        webbrowser.open_new_tab(p["page_url"])


def download_direct_zips() -> None:
    CC0_DIR.mkdir(parents=True, exist_ok=True)
    for p in VERIFIED_CC0_PACKS:
        url = p["direct_zip"]
        if not url:
            continue
        zip_dst = CC0_DIR / f"{p['id']}.zip"
        extract_dst = CC0_DIR / p["id"]
        print(f"[DOWNLOAD] {p['name']} -> {zip_dst.name}")
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "MulleMekkAudioFetcher/1.0"})
            with urllib.request.urlopen(req, timeout=30) as resp, open(zip_dst, "wb") as out:
                shutil.copyfileobj(resp, out)
            with zipfile.ZipFile(zip_dst, "r") as zf:
                zf.extractall(extract_dst)
            print(f"  [OK] Pakket ut til {extract_dst.relative_to(ROOT)}")
        except Exception as exc:
            print(f"  [WARN] Kunne ikke laste ned automatisk ({exc}). Åpne i nettleser: {p['page_url']}")


def unpack_downloaded_zips(search_dir: Path) -> None:
    CC0_DIR.mkdir(parents=True, exist_ok=True)
    keywords = ("kenney", "impact", "interface", "rpg", "water", "splash", "engine", "100-cc0", "cc0", "sfx")
    count = 0
    for zpath in sorted(search_dir.glob("*.zip")):
        low = zpath.name.lower()
        if any(k in low for k in keywords):
            dst = CC0_DIR / zpath.stem
            dst.mkdir(parents=True, exist_ok=True)
            with zipfile.ZipFile(zpath, "r") as zf:
                zf.extractall(dst)
            print(f"[UNPACK] {zpath.name} -> {dst.relative_to(ROOT)}")
            count += 1
    if count == 0:
        print(f"Fant ingen matchende lyd-ZIP-er i {search_dir}.")


def main() -> None:
    parser = argparse.ArgumentParser(description="Hent og pakk ut verifiserte CC0-lydpakker for Godot.")
    parser.add_argument("--list", action="store_true", help="Vis alle verifiserte CC0-kilder.")
    parser.add_argument("--open-pages", action="store_true", help="Åpne nedlastingssidene i nettleseren.")
    parser.add_argument("--download-github", action="store_true", help="Last ned pakker med direkte ZIP-lenke.")
    parser.add_argument("--unpack-dir", type=Path, help="Pakk ut nedlastede CC0-ZIP-er fra f.eks. ~/Downloads.")
    args = parser.parse_args()

    if not any([args.list, args.open_pages, args.download_github, args.unpack_dir]):
        list_packs()
        print("Tips: Kjør '--download-github' for direkte nedlasting, eller '--open-pages' for 1-klikk i nettleser.")
        return
    if args.list:
        list_packs()
    if args.download_github:
        download_direct_zips()
    if args.open_pages:
        open_pages()
    if args.unpack_dir:
        unpack_downloaded_zips(args.unpack_dir.expanduser())


if __name__ == "__main__":
    main()
