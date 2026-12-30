# Masterplan: Mulle Mekk & Bygde-Grand Prix (Godot 4.3+)

Dette dokumentet er hovedkontrakten for prosjektet i **Antigravity** når det utvikles videre med **Gemini** og **Claude**.

---

## 1. Prosjektoversikt og spilldesign (GDD-kjerne)

### Konsept
Et koselig, taktilt 2.5D-bygge- og utforskningsspill i håndmalt skandinavisk akvarell- og tusjstrekstil. Spillet forener **Mulle Mekks** kreative kjøretøy- og husbygging med **Flåklypa Grand Prix**-spillets klikkbare diorama-sjarm, mekaniske minispill, arbeidstegninger og nervepirrende finaleløp.

### De fire hovedsøylene + Flåklypa-laget
* **Verkstedet (Bil):** Bygg biler av skrot og ekte deler på stålrammer, løs hindringer på landeveien og vinn *Bygde-Grand Prix*.
* **Båtbrygga (Båt):** Bygg båter på trebåt- eller skrotskrog, utnytt vind og motor, fisk på fjorden og vinn *Fjord-regattaen*.
* **Hangaren (Fly):** Bygg fly med vinger, haleror og propell/jet, ta av fra egen rullebane over høyfjellet og vinn *Luftens Baroner*.
* **Gårdstunet (Hus):** Bygg ut Mulles eget hus, verksted, brygge, drivhus og rullebane. Huset blir synlig i 2.5D-verdenen og låser opp nye verktøy, større rammer og pokalstue.
* **Flåklypa-laget (Rød tråd på tvers):**
  * **Mester-tegningen på veggen:** 4 legendariske arbeidstegninger som fylles ut bit for bit etter hvert som du vinner sjeldne nøkkeldeler.
  * **Taktile 2D-minispill:** Benk-reparasjon, skruesortering på samlebånd, postrute på tid og fjordfisking.
  * **Levende diorama:** Nesten alt i bakgrunnen (kråker, radio, elghode, kaffekanne, Buffa) reagerer med animasjon og lyd når du klikker.
  * **Rivaler og finaleløp:** En skråsikker bygderival driver progresjonen frem mot løp der dine egne monterte spesialdeler (rakett-booster, vinsj, tåkelur) avgjør seieren.
* **Fri Mekk & Kosemodus:** Valgfri bryter som lar deg mikse deler på tvers av bil/båt/fly, samt en barnevennlig kosemodus (uendelig drivstoff, ingen motoroveroppheting, full gamepad-støtte).

### Kjerne-loop
1. **Oppdrag & Mål:** Veggtelefonen ringer, Mester-tegningen viser hva som mangler, eller rivalen utfordrer deg.
2. **Skaffe & Reparere:** Rot på skraphaugen, spill et taktilt minispill, eller utforsk verden for å finne rustne deler som pusses opp på arbeidsbenken.
3. **Bygge i 2.5D:** Dra deler fra tre-skuffen til `SnapPoint`-punkter, tilpass vektbalanse og lakk, og få godkjenning av Mulle.
4. **Kjøre / Seile / Fly & Konkurrere:** Løs hindringer i 2.5D-verdenen med dynamiske dashbord-brytere, ta Polaroid-bilder, og still til start i finaleløpene.

---

## 2. Teknisk arkitektur (Godot 4.3+ — AI-optimalisert)

Prosjektet bygges etter prinsippet **«Kode- og data-først, minimale `.tscn`-filer»**.

### Grunnoppsett i Godot
* **Versjon:** Godot 4.3+ (Standard GDScript-versjon).
* **Renderer:** `gl_compatibility` (OpenGL/ANGLE) — lynrask for 2.5D `Sprite3D`, støtter skygger og shadere godt, og kjører knirkefritt på 1920×1080 på alt fra stasjonær gaming-PC til eldre maskiner og Linux/Raspberry Pi.
* **Oppløsning & Skalering:** `1920×1080`, Stretch Mode: `canvas_items`, Aspect: `expand`.
* **Språk:** Strengt typet **GDScript**. Engelsk i kode/filnavn/noder; naturlig norsk i all synlig spilltekst.

### Egendefinert `CharacterBody3D`-fysikk (IKKE `VehicleBody3D`)
* Bruk `CharacterBody3D` på XZ-planet (plus Y-akse for fly) med egendefinert arkade-fysikk styrt direkte av `VehicleStats`.
* Fjæring, steiling i oppoverbakke, krenging i svinger og bølge-vugging animeres visuelt på kjøretøyets `VisualRoot`-node basert på akselerasjon, svingutslag og beregnet `center_of_mass`.

### 2.5D-regler (Akvarell i 3D-rom)
* **Kamera:** `Camera3D` (perspektiv, FOV `38°`). I verkstedet nesten rett forfra (`-8°` pitch); i verden ca. `-35°` pitch med myk oppfølging (`lerp`).
* **Sprites i 3D:** Alle 2D-bilder plasseres som `Sprite3D` med:
  * `pixel_size = 0.005` (felles global skala)
  * `alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS`
  * `cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON`
  * `shaded = true`
  * `texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC`
* **Papir-shader:** Ett globalt `CanvasLayer` øverst (lag `100`) i `Main.tscn` med `ColorRect` (`mouse_filter = IGNORE`) som legger på sømløs akvarellpapir-tekstur (8–12 % multiply) og subtil varm vignett.

---

## 3. Datakontrakter og Autoloads (Source of Truth)

### Autoloads
| Autoload | Ansvar |
| :--- | :--- |
| **`EventBus`** | Globale signaler (`part_attached`, `part_removed`, `vehicle_stats_updated`, `dashboard_action_triggered`, `obstacle_encountered`, `minigame_finished`, `prop_clicked`, `mission_updated`, `weather_changed`, `photo_captured`). |
| **`GameState`** | Aktivt spillminne: opplåste `part_ids`, ødelagte deler, aktive bygg (bil/båt/fly/hus), skrotpoeng, oppdrag, pokaler, Mester-tegning, `free_mekk_mode` og `cozy_mode`. |
| **`SaveManager`** | Versjonert JSON (`schema_version = 1`) til `user://save_slot_1.json` + eksport/import av delbare blåkopi-koder (Base64 JSON). |
| **`AudioManager`** | SFX-pool, dynamisk motorlyd (`pitch_scale` koblet til fart/belastning), radio og ambient. |
| **`SceneManager`** | Myke overganger mellom hub-scener og åpning/lukking av 2D-minispill som isolerte overlays. |

---

## 4. Komplett utviklingsplan i 7 faser (Ticket-liste T0.1–T6.3)

### Fase 0: Fundament & Verktøykjede *(KLARGJORT I V2-PAKKEN)*
| ID | Oppgave | Modell | Status / DoD |
| :--- | :--- | :--- | :--- |
| **T0.1** | Prosjektstruktur, `.gitignore`, `.gitattributes`, `AGENTS.md`, `CLAUDE.md`, `SKILLS.md`, `project.godot`. | Antigravity | **Klar i v2** — kjør `setup_github` + installer GUT i `addons/gut/`. |
| **T0.2** | Implementer `EventBus.gd`, `GameState.gd`, `SaveManager.gd`, `AudioManager.gd`, `SceneManager.gd`. | Claude | **Klar i v2** — verifiser med GUT-tester (`tests/test_save_manager.gd`). |
| **T0.3** | Lag `watercolor_paper.gdshader`, `paint_tint.gdshader`, `fjord_water.gdshader` og `Main.tscn`. | Gemini | **Klar i v2** — verifiser visuelt i Godot-editoren. |
| **T0.4** | Importer 64 kanoniske assets fra Google Drive via `tools/slice_sheets.py` og generer 40 `.tres`-deler. | Gemini | **Manifest + skript + 40 `.tres` klare** — last ned Drive-bilder til `assets/raw_sheets/` og kjør `slice_sheets.py` + `generate_parts_tres.py`. |

### Fase 1: Verksted-kjerne & Byggesystem (MVP)
| ID | Oppgave | Modell | Definisjon av ferdig (DoD) |
| :--- | :--- | :--- | :--- |
| **T1.1** | Verifiser `PartData.gd`, `ChassisData.gd` og de 40 genererte `.tres`-delene med utklippede teksturer. | Gemini | Alle deler laster med tekstur i Godot uten feilmeldinger. |
| **T1.2** | Bygg `Workshop.tscn` + `VehicleBuilder.gd` som spawner chassis, `SnapPoint`-noder og kobler mot `VehicleStats`. | Claude | Snap-punkter vises i editoren; `VehicleStats` evaluerer vekt, kraft, grep, `center_of_mass`, `solved_obstacles`, `dashboard_actions` og kjørbarhet. |
| **T1.3** | Koble `DragDrop3D.gd` med tre-skuff UI (`PartsTray.tscn`, faner: `RAMME`, `HJUL`, `MOTOR`, `KAROSSERI`, `EKSTRA`). | Claude | Spilleren drar deler fra skuffen til grønne snap-punkter med fjærende `Tween` og fjerner deler med høyreklikk. |
| **T1.4** | Lakk-stasjon (`paint_tint.gdshader`), registreringsskilt, garasje-blåkopier og Mulle-prateboble (`DialogueMatcher.gd`). | Claude + Gemini | Bygg + lakkfarger lagres i `SaveManager` og gjenopprettes identisk etter omstart. |

### Fase 2: 2.5D-kjøring, Tre-dashbord & Første kartsone
| ID | Oppgave | Modell | Definisjon av ferdig (DoD) |
| :--- | :--- | :--- | :--- |
| **T2.1** | Utvid `CarController.gd` + `VehicleAssembler.gd` som bygger `Sprite3D`-lag fra `GameState.active_builds.car`. | Claude | Bilen kjører, svinger, fjærer etter tyngdepunkt, bruker drivstoff, respekterer `cozy_mode` og kjører med booster. |
| **T2.2** | Bygg dynamisk tre-dashbord (`Dashboard.tscn`) med roterende ratt, analogt speedometer, tankmåler, radio og dynamiske ekstra-knapper. | Claude | Monterte deler genererer riktige dashbord-knapper som sender `EventBus.dashboard_action_triggered`. |
| **T2.3** | Sett opp `OpenWorld.tscn` (Sone 1: Gårdstun, grusvei, gjørmehull, ku-hindring, bensinstasjon og Figges skraphaug). | Gemini + Claude | `Sprite3D`-verden med skygger; trillebårhjul bremser i gjørma mens traktorhjul/vinsj passerer; horn jager kuer. |
| **T2.4** | Koble dynamisk motorlyd i `AudioManager`, eksos-/støvpartikler (`GPUParticles3D`) og verdenskart (`WorldMap.tscn`, `M`). | Claude | Motorlyd endrer tonehøyde med fart; kartet viser live spillerposisjon og oppdagede POI-er. |

### Fase 3: Flåklypa-laget — Minispill, Diorama & Liv
| ID | Oppgave | Modell | Definisjon av ferdig (DoD) |
| :--- | :--- | :--- | :--- |
| **T3.1** | Plasser 10+ `ClickableProp`-detaljer i verksted/tun + Polaroid-kamera (`user://photos/`). | Claude | Alle klikk gir animasjon/lyd/replikk; Polaroid-bilder lagres som PNG og vises i Mekke-boka. |
| **T3.2** | Minispill 1: **Benk-reparasjon (`EngineRepair.tscn`)** (bolter, ledninger, tennplugg, rustpuss på tid). | Claude | Reparerer `damaged_parts` og emitterer `EventBus.minigame_finished`. |
| **T3.3** | Minispill 2: **Skruesortering (`ScrewSort.tscn`)** + `MissionManager.gd` og veggtelefon-dialog (`DialogueBox.tscn`). | Claude + Gemini | Minst 6 sammenhengende oppdrag fra `data/missions/starter_missions.json` fungerer ende-til-ende. |
| **T3.4** | `WeatherSystem.gd` (regn, vindvektor, dag/kveld-overganger med bakgrunns-fade) + `SpotLight3D`-billykter og vindusviskere. | Gemini | Regn øker gjørmemotstand; mørke tunneler/kveld krever eller belønner billykter. |

### Fase 4: Bygde-Grand Prix & Mester-tegningen (Første komplette spill)
| ID | Oppgave | Modell | Definisjon av ferdig (DoD) |
| :--- | :--- | :--- | :--- |
| **T4.1** | `MasterBlueprintUI.tscn` på verkstedveggen (silhuetter som fylles med farge + hint til manglende nøkkeldeler). | Gemini + Claude | Klikk viser fremdrift mot *Il Tempo Bygde-Spesial*. |
| **T4.2** | `AIRival.gd` (`Path3D` + `PathFollow3D`) og `RaceManager.gd` (3 runder, sjekkpunkter, plassering, oljesøl). | Claude | Spilleren kjører med sin egen bil mot 3 rivaler, bruker booster og vinner pokal. |
| **T4.3** | Minispill 3 (**Postrute på tid**) + Tema-utstillingsplass (dommerpanel vurderer fart, koselighet eller sprøeste bygg). | Gemini + Claude | Pokaler lagres i `GameState` og stilles ut i pokalstua. |

### Fase 5: Båt, Fjord, Fisking & Fjord-regatta
| ID | Oppgave | Modell | Definisjon av ferdig (DoD) |
| :--- | :--- | :--- | :--- |
| **T5.1** | `Dock.tscn` (båtbrygga) som gjenbruker `VehicleBuilder` og `PartsTray` med båtdeler + `fjord_water.gdshader`. | Gemini + Claude | Båt bygges med samme snap-system og vugger i vannet ved brygga. |
| **T5.2** | `BoatController.gd` (vannmotstand, vind mot seil, kjølvann, bro-høydegrense) + skjærgård, vrakstrand og fyrtårn. | Claude | Seil utnytter medvind; tåke belønner fyrtårn/tåkelur; øyer har skjulte deler. |
| **T5.3** | Minispill 4 (**Fjordfisking**) + **Fjord-regatta** (gjenbruker `RaceManager.gd` på sjøløype). | Claude | Komplett båt-kampanje med egen Mester-tegning og pokal. |

### Fase 6: Fly, Høyfjell, Hus & Gårdstunet + Polering
| ID | Oppgave | Modell | Definisjon av ferdig (DoD) |
| :--- | :--- | :--- | :--- |
| **T6.1** | `Hangar.tscn` + `PlaneController.gd` (rullebane, `lift` vs `weight`, Y-akse høyde, kamerazoom) + Høyfjell-biome + **Luftens Baroner**. | Claude | Fly letter når `speed * lift > weight * GRAVITY_FACTOR`; overflyvning og luftring-løype fungerer. |
| **T6.2** | `Farmstead.tscn` (husbygging med `SnapPoint` for grunnmur, vegger, tak, pipe, drivhus, hundehus) + pokalstue inne i huset. | Claude + Gemini | Bygget hus vises på verdenskartet; oppgraderinger låser opp dreiebenk, bryggekran og rullebane. |
| **T6.3** | Polering: «Fri Mekk», Kosemodus, full Xbox/gamepad-navigasjon, chunk-profilering og Windows/Linux-eksport. | Claude + Gemini | Stabil 60 FPS på 1920×1080, null konsollfeil, ferdig eksportert build. |
