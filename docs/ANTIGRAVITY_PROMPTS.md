# Ferdige oppstartsprompter for Antigravity (Claude & Gemini)

Kopier én prompt om gangen inn i **Antigravity** når repoet er klonet og `slice_sheets.py` + `generate_parts_tres.py` er kjørt.

---

## Prompt 1 — Verifisering etter oppsett (Claude)
> Les `AGENTS.md`, `SKILLS.md`, `docs/AUDIT_REPORT.md` og `docs/MASTER_PLAN.md`.
> Kjør `python tools/validate_project.py` og `godot --headless --path . --quit`.
> Installer eller verifiser GUT i `addons/gut/` og kjør alle eksisterende tester i `tests/`.
> Rapporter eventuelle advarsler eller manglende ressursstier før vi starter på `T1.2`.

## Prompt 2 — Ticket T1.2: `Workshop.tscn` + `VehicleBuilder.gd` (Claude)
> Jobb på branch `feat/t1-2-workshop-builder`. Les `AGENTS.md`, `SKILLS.md` og `docs/MASTER_PLAN.md` (T1.2).
> Implementer `scripts/systems/VehicleBuilder.gd` og bygg en ren, minimal `scenes/hub/Workshop.tscn` med:
> - `Camera3D` (FOV 38°, -8° pitch) og `DirectionalLight3D` med varme skygger.
> - Bakgrunn fra `assets/art/backgrounds/workshop_day_bg.jpg`.
> - Spawner start-chassis (`car_chassis_rusty`) med 6 `SnapPoint`-noder (2 hjul, motor, karosseri, tank, ekstra) som automatisk oppdaterer `VehicleStats.evaluate(...)` og emitterer `EventBus.vehicle_stats_updated`.
> - Plasser Mulle (`mulle_idle.png`) og Buffa (`buffa_idle.png`) som `Sprite3D` (`pixel_size = 0.005`) på gulvet.
> Verifiser med `validate_project.py`, `godot --headless --path . --quit` og GUT-tester.

## Prompt 3 — Ticket T1.3: `PartsTray.tscn` + `DragDrop3D` (Claude)
> Jobb på branch `feat/t1-3-parts-tray`. Koble `DragDrop3D.gd` i `Workshop.tscn` til en ny `scenes/ui/PartsTray.tscn` (tre-skuff nederst med faner: `RAMME`, `HJUL`, `MOTOR`, `KAROSSERI`, `EKSTRA`).
> Last alle opplåste deler for aktiv kategori fra `GameState.unlocked_parts` og `res://data/parts/`.
> Støtt dra-og-slipp til grønne `SnapPoint`-punkter og høyreklikk på montert del for å kalle `SnapPoint.detach_part()`.
> Vis `VehicleStats`-tall (vekt, kraft, grep, drivstoff) + Mulle-replikk fra `DialogueMatcher.gd` i en enkel prateboble.

## Prompt 4 — Ticket T2.1 & T2.2: `OpenWorld` + `CarController` + `Dashboard` (Claude + Gemini)
> Jobb på branch `feat/t2-1-car-driving`.
> 1. Implementer `scripts/vehicles/VehicleAssembler.gd` som leser `GameState.active_builds.car` og bygger alle `Sprite3D`-lagene i `CarController`'s `VisualRoot` med `0.01` Z-offset og lakk-shader (`paint_tint.gdshader`).
> 2. Bygg `scenes/ui/Dashboard.tscn` som lytter på `EventBus.vehicle_stats_updated` og oppretter fysiske knapper kun for delene i `stats.dashboard_actions` (`horn`, `winch`, `booster`, `headlights`, `wipers`).
> 3. Lag en første kjørbar test-sone i `scenes/world/OpenWorld.tscn` med grusvei, gjørmehull (`Area3D` som setter `car.in_mud = true`) og ku-hindring som reagerer på `EventBus.dashboard_action_triggered("horn")`.
