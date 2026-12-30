# AGENTS.md — Prosjektkontrakt for Antigravity, Claude & Gemini

## 1. Prosjektidentitet
- **Navn:** Mulle Mekk & Bygde-Grand Prix
- **Motor:** Godot 4.3+ (`gl_compatibility` / Compatibility-renderer, oppløsning `1920x1080`, Stretch: `canvas_items` / `expand`)
- **Sjanger:** 2.5D kjøretøy- og husbygger + utforskning, minispill og løp i håndmalt nordisk akvarell- og tusjstrekstil.
- **Kilde til sannhet:** `docs/MASTER_PLAN.md`, `SKILLS.md`, `docs/ASSET_INVENTORY.md` og `docs/AUDIT_REPORT.md`.

## 2. Rollefordeling mellom modeller
- **Claude (Kjerne-kode, fysikk & review):** Skriver og refaktorerer GDScript-systemer (`DragDrop3D`, `SnapPoint`, `CarController`, `BoatController`, `PlaneController`, `RaceManager`, `SaveManager`), feilsøker tilstandsmaskiner, skriver GUT-enhetstester og kjører kritisk kodegjennomgang før merge.
- **Gemini (Arkitektur, innhold, shadere & assets):** Holder oversikt over stor kontekst på tvers av `docs/` og `data/`, genererer delkataloger (`.tres`/JSON), skriver norske dialoger og kombinasjonsregler, lager GLSL-shadere (`watercolor_paper`, `fjord_water`, `paint_tint`) og produserer bilde-assets.
- **Adversarial verifisering:** Vær en kritisk medutvikler, ikke en ja-person. Påpek arkitekturfeil, stram kobling, Godot-fallgruver og manglende edge-cases før implementering.

## 3. Ufravikelige koderegler (Godot 4.3+)
1. **Streng typing i GDScript:** Alle variabler, parametere og returtyper SKAL ha eksplisitt type (f.eks. `func calculate_drag(speed: float) -> float:`).
2. **Språkdeling:** All kode, filnavn, klassenavn, signaler, noder og kodekommentarer skal være på **engelsk**. All tekst synlig for spilleren (UI, pratebobler, oppdrag, delnavn) skal være på **norsk (bokmål med lun, folkelig tone)**.
3. **Løs kobling:** Ingen scene eller system skal nå direkte inn i en annen scenes interne nodetre (`get_node("../../...")` er forbudt). Bruk `EventBus`-signaler og `GameState`.
4. **Minimale `.tscn`-filer:** Ikke håndrediger komplekse `.tscn`-filer som råtekst. Bygg dynamiske elementer (deler, dashbord-knapper, rivaler, snap-visuals) i GDScript eller via små, isolerte sub-scener.
5. **Data-først:** Alle bildeler, båtdeler, flydeler, husdeler, oppdrag og blåkopier skal defineres som `Resource` (`.tres`) eller JSON — aldri hardkodes i lange `if/elif`-kjeder.
6. **Filstørrelse:** Hold hvert skript under ca. 250–300 linjer. Splitt fysikk, visuell animasjon og lyd i egne komponenter hvis et skript vokser.
7. **2.5D-standard:** Alle 2D-objekter i 3D-rom bruker `Sprite3D` med fast felles `pixel_size = 0.005`, `alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS`, `cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON`, `shaded = true` og `texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC`.
8. **Kun Godot 4-syntaks:** Bruk `@export`, `@onready`, `create_tween()`, `Callable`, `CharacterBody3D`, `signal.emit()`. Ingen Godot 3-syntaks (`yield`, `KinematicBody`, `export var`, `connect("sig", self, ...)`).
9. **InputMap-kontrakt:** Bruk alltid de registrerte gameplay-aksjonene i `project.godot` (`drive_forward`, `drive_backward`, `steer_left`, `steer_right`, `interact`, `open_map`, `dashboard_action_1`..`4`, `pause_menu`) — aldri hardkodede `KEY_*` eller rå `ui_up`/`ui_down` til kjøring.
10. **Kanonisk karakterstil:** Mulle har **IKKE bart**, har forenklet bildebok-ansikt, sort bowlerhatt, rød skjorte og blå snekkerbukse. Aldri bruk deprecated ark (`stilark_cast_og_varianter.png`, `portrettark_uttrykk_4x4.png`). Se `docs/ASSET_INVENTORY.md`.

## 4. Autoloads (Registrerte singletons i `project.godot`)
- `EventBus` (`res://scripts/autoload/EventBus.gd`)
- `GameState` (`res://scripts/autoload/GameState.gd`)
- `SaveManager` (`res://scripts/autoload/SaveManager.gd`)
- `AudioManager` (`res://scripts/autoload/AudioManager.gd`)
- `SceneManager` (`res://scripts/autoload/SceneManager.gd`)

## 5. Kanoniske `EventBus`-signaler (Source of Truth)
- `part_attached(slot_id: String, part: Resource)`
- `part_removed(slot_id: String, part: Resource)`
- `vehicle_stats_updated(stats: Dictionary)`
- `dashboard_action_triggered(action_id: String)`
- `obstacle_encountered(obstacle_id: String, world_position: Vector3)`
- `minigame_finished(minigame_id: String, won: bool, reward_payload: Dictionary)`
- `prop_clicked(prop_id: String, comment: String)`
- `mission_updated(mission_id: String, status: String)`
- `weather_changed(weather_state: Dictionary)`
- `photo_captured(photo_path: String)`

## 6. Standard arbeidsflyt per ticket
1. Jobb alltid med én avgrenset ticket fra `docs/MASTER_PLAN.md` (f.eks. `T1.2`) på egen branch (`feat/t1-2-snap-system`).
2. Les kun relevante filer + tilhørende seksjon i `SKILLS.md`.
3. Skriv en kort teknisk plan (maks 5 punkter) før du oppretter eller endrer kode.
4. Implementer minste rene løsning som oppfyller *Definisjon av ferdig (DoD)*.
5. Skriv eller oppdater GUT-test i `tests/` for all domenelogikk (`VehicleStats`, `SnapPoint`, `SaveManager`, `GameState`, `DialogueMatcher`).
6. Verifiser før du avslutter:
   - Prosjektvalidering: `python tools/validate_project.py`
   - Godot syntakssjekk: `godot --headless --path . --quit`
   - GUT-tester: `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
7. Rapporter endrede filer, testresultat og eksakt hva brukeren bør sjekke visuelt i Godot-editoren.
