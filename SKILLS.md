# SKILLS.md — Domene-ferdigheter for utvikling av Mulle Mekk & Bygde-Grand Prix

Bruk oppskriftene under når du løser oppgaver i dette prosjektet. Hver skill definerer nøyaktig struktur, mønster og sjekkliste for Godot 4.3+.

---

## Skill 1: `create-part-resource` (Legg til nye bil-, båt-, fly- eller husdeler)
**Når den brukes:** Når nye deler fra sprite-arkene skal inn i spillet.

**Steg:**
1. Kontroller at utklippet PNG ligger i riktig mappe: `res://assets/art/parts/<category>/<part_id>.png` (`512x512`, transparent bakgrunn, sentrert).
2. Legg delen inn i `data/parts/starter_parts_catalog.json` og kjør `python tools/generate_parts_tres.py` for å generere gyldig `.tres` i `res://data/parts/<category>/<part_id>.tres` (basert på `PartData`).
3. Bruk engelsk `snake_case` i `id` (f.eks. `car_engine_v8`, `boat_hull_bathtub`, `plane_wing_biplane`, `house_chimney_brick`) og varm, folkelig norsk i `display_name`, `description` og `mulle_comment`.
4. Gyldige `dashboard_action_id`-verdier: `horn`, `winch`, `booster`, `headlights`, `wipers`, `anchor`, `fishing_rod`, `magnet`, `snowplow`.
5. Gyldige `solves_obstacles`-verdier: `mud`, `cows`, `sheep`, `steep_hill`, `fog`, `snow`, `heavy_cargo`, `rain`, `dark_tunnel`, `low_bridge`.
6. Oppdater `docs/PARTS_CATALOG.md` og kjør `python tools/validate_project.py`.

---

## Skill 2: `build-25d-vehicle-controller` (Egendefinert 2.5D-fysikk uten VehicleBody3D)
**Når den brukes:** Ved arbeid på `CarController.gd`, `BoatController.gd` eller `PlaneController.gd`.

**Arkitekturregler:**
- **Bruk `CharacterBody3D`:** Aldri bruk `VehicleBody3D` eller `RigidBody3D` for spillerens byggbare kjøretøy (skjeve skrotkombinasjoner vil velte fysikkmotoren).
- **Kjøretøy-bygging i runtime:** Instansier chassis + alle monterte `Sprite3D`-lag sortert med liten Z-offset (`0.01` per lag) så det aldri blir Z-fighting. Alle deler bruker `pixel_size = 0.005`, `ALPHA_CUT_OPAQUE_PREPASS`, `SHADOW_CASTING_SETTING_ON`, `shaded = true`.
- **InputMap:** Bruk `drive_forward`, `drive_backward`, `steer_left`, `steer_right` (støtter både WASD, piltaster og gamepad).
- **Visuell tyngde (`VisualRoot`):**
  - Akselerasjon / oppoverbakke → pitch-rotasjon skalert med `stats.center_of_mass.z`.
  - Sving → lett roll-krenging + støv-/vannpartikler.
  - Båt → kontinuerlig sinuskurve på `VisualRoot.position.y` og roll, forsterket av `WeatherSystem.wind_strength`.
  - Fly → krever `speed * stats.lift > stats.weight * GRAVITY_FACTOR` for å forlate bakken (`Y > 0`).
- **Kosemodus:** Hvis `GameState.is_cozy_mode()` er `true`, deaktiveres drivstofftap og overoppheting helt.

---

## Skill 3: `create-minigame-overlay` (Taktile 2D-minispill i Flåklypa-stil)
**Når den brukes:** Ved implementering av `EngineRepair.tscn`, `ScrewSort.tscn`, `MailRun.tscn` eller `Fishing.tscn`.

**Standardkontrakt:**
1. Alle minispill arver fra `CanvasLayer` / `Control` i `res://scenes/minigames/` og åpnes via `SceneManager.open_minigame(scene_path, context_dict)`.
2. Minispillet kjører med `process_mode = Node.PROCESS_MODE_ALWAYS` mens hovedverdenen pauses, og rydder opp alle egne noder ved avslutning.
3. All interaksjon skal støtte både **mus (klikk/dra)** og **gamepad** der mulig, med tydelig taktil respons (`Tween` squash & stretch, gnist-/stjernepartikler og SFX via `AudioManager`).
4. Ved seier eller avbrudd sendes kun ett signal:
   `EventBus.minigame_finished.emit(minigame_id, won, reward_payload)` der `reward_payload` er en `Dictionary` (f.eks. `{"repaired_part_id": "car_engine_v8", "scrap_points": 50}`).
5. Minispillet har aldri lov til å endre `GameState` direkte — `GameState` / `MissionManager` lytter på signalet og deler ut belønningen.

---

## Skill 4: `slice-sprite-sheets` (Automatisk utklipping og import av genererte ark)
**Når den brukes:** Når rå-arkene fra Google Drive (`Mulle Mekk - Stilark`) skal klargjøres for Godot.

**Prosedyre:**
- Legg de 64 kanoniske filene fra Google Drive inn i `assets/raw_sheets/` (hopp over de 2 deprecated arkene listet i `docs/ASSET_INVENTORY.md`).
- Kjør `python tools/slice_sheets.py` (krever `Pillow`: `pip install pillow`).
- Kjør deretter `python tools/generate_parts_tres.py` så alle 40 `.tres`-delene automatisk kobles mot de utklippede PNG-teksturene.
- Skriptet støtter 3 moduser i `tools/sheet_manifest.json`:
  1. `sprite`: Deler rutenett (`grid: [rows, cols]` eller ujevne rader med `row_cols: [4, 3]`), trimmer alpha med `getbbox()` + 8 px luft, advarer hvis motiv berører kanten (`<= 2 px`), og sentrerer (`anchor: "center"`) eller bunnjusterer (`anchor: "bottom"` for karakterer/trær) i `512x512` PNG.
  2. `seamless_tile`: Kutter eksakte `2x2`-kvadranter UTEN gjennomsiktig marg og skalerer til `1024x1024` for sømløs tiling (`repeat_enable`).
  3. `copy_raw`: Kopierer rene bakgrunner, kart og UI-flater direkte til riktig `assets/art/`-mappe med kanonisk engelsk filnavn.

---

## Skill 5: `author-watercolor-shaders` (Visuell stilkonsistens i Godot 4)
**Når den brukes:** Ved arbeid på shadere i `res://shaders/`.

**Regler:**
- `watercolor_paper.gdshader`: Kjøres i `Main.tscn` på `CanvasLayer` lag `100` (`mouse_filter = MOUSE_FILTER_IGNORE`). Multiply-blanding på `8%–12%` styrke + svak varm vignett.
- `paint_tint.gdshader`: Fargetoner kun piksler der luminans `dot(tex.rgb, vec3(0.299, 0.587, 0.114)) > 0.22`, slik at sorte håndtegnede tusjstreker aldri blir farget eller grøtete ved lakkering.
- `fjord_water.gdshader`: Lett UV-bølgeforvrengning på vannflisen. Må være 100 % kompatibel med Godot 4 `gl_compatibility` (OpenGL ES 3 / ANGLE) — ingen Vulkan-spesifikke funksjoner.

---

## Skill 6: `write-gut-tests` (Enhetstester og feilsikring)
**Når den brukes:** På alle endringer i `VehicleStats`, `SnapPoint`, `SaveManager`, `GameState`, `DialogueMatcher` og `RaceManager`.

**Sjekkliste:**
- Opprett testfil i `res://tests/test_<system_name>.gd` som arver fra `GutTest`.
- Test alltid både **happy path** og **edge cases**:
  - Bil uten hjul / uten motor / uten tank → `can_launch == false` + riktig norsk Mulle-replikk.
  - Båt uten skrog/fremdrift, fly med for lite løft, hus uten grunnmur → riktige vurderinger.
  - Fri Mekk på vs. av → båtmotor på bilchassis avvises normalt, godtas i Fri Mekk.
  - `SaveManager` round-trip (lagre → laste → identiske slots, lakkfarger, oppdrag og `schema_version`).
  - Blåkopi-eksport/import med korrupt streng → feiler trygt uten krasj.
- Kjør alltid `python tools/validate_project.py`, `godot --headless --path . --quit` og GUT før en ticket meldes ferdig.

---

## Skill 7: `review-pr-checklist` (Kodegjennomgang for Claude før merge)
Gå alltid gjennom disse 7 punktene før du godkjenner en branch:
1. Finnes det utypede variabler, funksjoner uten returtype eller Godot 3-syntaks?
2. Finnes det direkte node-koblinger (`../`) som burde vært et `EventBus`-signal?
3. Er all synlig brukertekst skrevet på naturlig, koselig norsk?
4. Blir `Sprite3D`-innstillinger (`pixel_size = 0.005`, `alpha_cut`, `cast_shadow`, `shaded`) satt konsistent?
5. Brukes `InputMap`-aksjoner fremfor hardkodede taster eller `ui_*`?
6. Ligger nye teksturer/ressurser på riktige stier i henhold til `docs/ASSET_INVENTORY.md`?
7. Passer `validate_project.py`, GUT-tester og headless syntakssjekk uten advarsler?
