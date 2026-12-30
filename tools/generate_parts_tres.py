"""Generates valid Godot 4 .tres PartData resources from data/parts/starter_parts_catalog.json."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATALOG_PATH = ROOT / "data" / "parts" / "starter_parts_catalog.json"

CATEGORY_ENUM = {"CAR": 0, "BOAT": 1, "PLANE": 2, "HOUSE": 3}
SLOT_ENUM = {
    "CHASSIS": 0, "WHEEL": 1, "ENGINE": 2, "BODY": 3, "FUEL": 4, "STEERING": 5,
    "HULL": 6, "SAIL": 7, "RUDDER": 8, "WING": 9, "TAIL": 10, "PROPELLER": 11,
    "FOUNDATION": 12, "WALL": 13, "ROOF": 14, "CHIMNEY": 15, "GARDEN": 16, "EXTRA": 17,
}
FUEL_ENUM = {"NONE": 0, "PETROL": 1, "ELECTRIC": 2, "STEAM": 3, "WIND": 4}


def _gd_str(val: str) -> str:
    return json.dumps(val, ensure_ascii=False)


def generate_all() -> int:
    catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    count = 0
    for item in catalog:
        cat_name = item["category"].lower()
        out_dir = ROOT / "data" / "parts" / cat_name
        out_dir.mkdir(parents=True, exist_ok=True)
        out_path = out_dir / f"{item['id']}.tres"

        obs_list = ", ".join(_gd_str(x) for x in item.get("solves_obstacles", []))
        tex_path = item.get("texture", "")
        has_tex_file = tex_path.startswith("res://") and (ROOT / tex_path.replace("res://", "")).exists()

        ext_lines = ['[ext_resource type="Script" path="res://scripts/resources/PartData.gd" id="1_script"]']
        if has_tex_file:
            ext_lines.append(f'[ext_resource type="Texture2D" path="{tex_path}" id="2_tex"]')

        load_steps = len(ext_lines) + 1
        lines = [
            f'[gd_resource type="Resource" script_class="PartData" load_steps={load_steps} format=3]',
            "",
            *ext_lines,
            "",
            "[resource]",
            'script = ExtResource("1_script")',
            f'id = {_gd_str(item["id"])}',
            f'display_name = {_gd_str(item["display_name"])}',
            f'description = {_gd_str(item.get("description", ""))}',
            f'category = {CATEGORY_ENUM[item["category"]]}',
            f'slot_type = {SLOT_ENUM[item["slot_type"]]}',
        ]
        if has_tex_file:
            lines.append('texture = ExtResource("2_tex")')
        lines += [
            f'paintable = {str(bool(item.get("paintable", False))).lower()}',
            f'requires_repair = {str(bool(item.get("requires_repair", False))).lower()}',
            f'blueprint_key_part = {str(bool(item.get("blueprint_key_part", False))).lower()}',
            f'weight = {float(item.get("weight", 10.0))}',
            f'power = {float(item.get("power", 0.0))}',
            f'grip = {float(item.get("grip", 0.0))}',
            f'aerodynamics = {float(item.get("aerodynamics", 0.0))}',
            f'buoyancy = {float(item.get("buoyancy", 0.0))}',
            f'lift = {float(item.get("lift", 0.0))}',
            f'fuel_type = {FUEL_ENUM[item.get("fuel_type", "NONE")]}',
            f'fuel_capacity = {float(item.get("fuel_capacity", 0.0))}',
            f'fuel_burn_rate = {float(item.get("fuel_burn_rate", 0.0))}',
            f'cooling = {float(item.get("cooling", 0.0))}',
            f'coziness = {float(item.get("coziness", 0.0))}',
            f'dashboard_action_id = {_gd_str(item.get("dashboard_action_id", ""))}',
            f'solves_obstacles = Array[String]([{obs_list}])',
            f'mulle_comment = {_gd_str(item.get("mulle_comment", ""))}',
            "",
        ]
        out_path.write_text("\n".join(lines), encoding="utf-8", newline="\n")
        count += 1
    print(f"[OK] Genererte {count} .tres PartData-ressurser i data/parts/")
    return count


if __name__ == "__main__":
    generate_all()
