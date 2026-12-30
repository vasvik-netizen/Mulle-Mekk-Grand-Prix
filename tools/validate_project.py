"""Zero-dependency QA validator for Mulle Mekk & Bygde-Grand Prix.

Run before every commit / PR in Antigravity:
    python tools/validate_project.py
"""
import json
import py_compile
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ERRORS: list[str] = []


def err(msg: str) -> None:
    ERRORS.append(msg)
    print(f"[FAIL] {msg}")


def check_python_tools() -> None:
    for pyf in sorted((ROOT / "tools").glob("*.py")):
        try:
            py_compile.compile(str(pyf), doraise=True)
        except Exception as exc:
            err(f"Python-syntaksfeil i {pyf.relative_to(ROOT)}: {exc}")


def check_json_files() -> None:
    for p in sorted(ROOT.rglob("*.json")):
        try:
            json.loads(p.read_text(encoding="utf-8"))
        except Exception as exc:
            err(f"Ugyldig JSON i {p.relative_to(ROOT)}: {exc}")


def check_manifest_integrity() -> None:
    manifest = json.loads((ROOT / "tools/sheet_manifest.json").read_text(encoding="utf-8"))
    sheets = manifest.get("sheets", {})
    if len(sheets) < 64:
        err(f"Forventet minst 64 kanoniske oppføringer i sheet_manifest.json, fant {len(sheets)}")
    seen_outputs: set[str] = set()
    for fname, cfg in sheets.items():
        mode = cfg.get("mode")
        if mode in ("sprite", "seamless_tile"):
            if "row_cols" in cfg:
                capacity = sum(int(x) for x in cfg["row_cols"])
            else:
                capacity = int(cfg["grid"][0]) * int(cfg["grid"][1])
            names = cfg["names"]
            if len(names) > capacity:
                err(f"{fname}: flere navn ({len(names)}) enn ruter ({capacity})")
            for n in names:
                target = f"{cfg['out_dir']}/{n}.png"
                if target in seen_outputs:
                    err(f"Duplikat output-sti i manifest: {target}")
                seen_outputs.add(target)
        elif mode == "copy_raw":
            target = cfg["out_path"]
            if target in seen_outputs:
                err(f"Duplikat copy_raw-sti: {target}")
            seen_outputs.add(target)
        else:
            err(f"Ukjent mode '{mode}' for {fname}")

    catalog = json.loads((ROOT / "data/parts/starter_parts_catalog.json").read_text(encoding="utf-8"))
    for item in catalog:
        tex_rel = item["texture"].replace("res://", "")
        if tex_rel not in seen_outputs:
            err(f"Del '{item['id']}' refererer til tekstur '{tex_rel}' som IKKE produseres av sheet_manifest.json!")


def check_gdscript_and_eventbus() -> None:
    eb_text = (ROOT / "scripts/autoload/EventBus.gd").read_text(encoding="utf-8")
    declared_signals = set(re.findall(r"^signal\s+([a-zA-Z0-9_]+)", eb_text, flags=re.MULTILINE))

    godot3_patterns = [
        (r"\byield\s*\(", "Godot 3 'yield()' funnet"),
        (r"\bKinematicBody", "Godot 3 'KinematicBody' funnet"),
        (r"^export\s+var\b", "Godot 3 'export var' funnet (bruk @export)"),
        (r'\.connect\s*\(\s*"[^"]+"\s*,\s*self\b', "Godot 3 string-connect funnet"),
    ]

    for gd in sorted(ROOT.rglob("*.gd")):
        rel = gd.relative_to(ROOT)
        if "addons" in rel.parts:
            continue
        text = gd.read_text(encoding="utf-8")
        for pat, desc in godot3_patterns:
            if re.search(pat, text, flags=re.MULTILINE):
                err(f"{rel}: {desc}")
        for used_sig in re.findall(r"EventBus\.([a-zA-Z0-9_]+)\.(?:emit|connect)\(", text):
            if used_sig not in declared_signals:
                err(f"{rel}: Bruker udeklarert EventBus-signal '{used_sig}'")


def check_project_godot() -> None:
    pg = (ROOT / "project.godot").read_text(encoding="utf-8")
    for autoload in ("EventBus", "GameState", "SaveManager", "AudioManager", "SceneManager"):
        if f"{autoload}=" not in pg:
            err(f"project.godot mangler Autoload '{autoload}'")
    for action in ("drive_forward", "drive_backward", "steer_left", "steer_right", "interact", "open_map", "pause_menu"):
        if f"{action}={{" not in pg:
            err(f"project.godot mangler InputMap-aksjon '{action}'")
    if not (ROOT / "scenes/main/Main.tscn").exists():
        err("scenes/main/Main.tscn mangler!")


def check_tres_resources() -> None:
    tres_files = list((ROOT / "data/parts").rglob("*.tres"))
    if len(tres_files) < 40:
        err(f"Forventet minst 40 genererte .tres-deler i data/parts/, fant {len(tres_files)}")


def main() -> int:
    check_python_tools()
    check_json_files()
    check_manifest_integrity()
    check_gdscript_and_eventbus()
    check_project_godot()
    check_tres_resources()
    if ERRORS:
        print(f"\n[RESULT] Validering FEILET med {len(ERRORS)} feil.")
        return 1
    print("[RESULT] Alle kvalitetssjekker BESTÅTT (0 feil)!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
