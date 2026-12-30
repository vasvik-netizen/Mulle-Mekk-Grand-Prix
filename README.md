# Mulle Mekk & Bygde-Grand Prix (Godot 4.3+)

Koselig 2.5D kjøretøy-, båt-, fly- og husbygger i håndmalt nordisk akvarell- og tusjstrekstil, inspirert av *Mulle Mekk* og *Flåklypa Grand Prix*.

## Hurtigstart når du kommer hjem til PC-en

### 1. Pakk ut prosjektet og lydpakken
1. Pakk ut `mulle-mekk-grand-prix-complete-v2.zip` til ønsket prosjektmappe (f.eks. `mulle-mekk-grand-prix/`).
2. Pakk ut `mulle-mekk-audio-pack-v1.zip` rett i samme rotmappe (da lander alle 24 `.wav`-lydfilene i `assets/audio/` + lydverktøyene i `tools/`).
3. Kjør oppsettskriptet for Git + GitHub:
   - **Windows PowerShell:** `./setup_github.ps1`
   - **Bash / Linux / macOS:** `chmod +x setup_github.sh && ./setup_github.sh`

### 2. Importer alle 64 kanoniske assets fra Google Drive
1. Last ned bildene fra Google Drive-mappen **Mulle Mekk - Stilark** til `assets/raw_sheets/`.
   - *Merk:* Ikke legg inn de 2 utdaterte arkene (`stilark_cast_og_varianter.png` og `portrettark_uttrykk_4x4.png` — se `docs/AUDIT_REPORT.md`).
2. Installer Pillow én gang (`pip install pillow`) og kjør:
   ```bash
   python tools/slice_sheets.py
   python tools/generate_parts_tres.py
   ```
   Skriptene kutter alle 32 ark (348 enkelt-sprites/fliser), kopierer alle 32 rene bakgrunner/kart/UI-flater med kanoniske engelske navn, og kobler de 40 `.tres`-delene direkte mot utklippede PNG-teksturer.

### 3. Verifiser prosjektet og åpne i Godot 4.3+
1. Kjør den innebygde kvalitetssjekken:
   ```bash
   python tools/validate_project.py
   ```
2. Åpne `project.godot` i **Godot 4.3+** (`Compatibility`-renderer).
3. Marker de 6 motor-loopene i `assets/audio/engines/` → Import-fanen → sett `Loop Mode = Forward` → `Reimport`.
4. Installer **GUT (Godot Unit Test)** via AssetLib i Godot til `addons/gut/` for å kjøre enhetstestene i `tests/`.
5. Åpne prosjektet i **Antigravity** med **Claude** og **Gemini** — bruk ferdige oppstartsprompter i `docs/ANTIGRAVITY_PROMPTS.md`.

## Dokumentasjonskart (`docs/`)
- `docs/MASTER_PLAN.md` — Komplett spilldesign, 2.5D-arkitektur, dataskjemaer og 7-fase ticket-plan (`T0.1`–`T6.3`).
- `docs/AUDIT_REPORT.md` — Komplett revisjon av tidligere feil, rettelser og verifiserte kontrakter.
- `docs/ASSET_INVENTORY.md` — 1-til-1 kart over alle 66 bildefiler i Google Drive (64 kanoniske + 2 deprecated).
- `docs/ART_STYLE_GUIDE.md` — Låst akvarellstil, Mulle uten bart, ankerregler og bilde-prompter.
- `docs/PARTS_CATALOG.md` — Komplett balanse-tabell for de 40 startdelene (bil, båt, fly, hus).
- `docs/MISSIONS_AND_DIALOGUE.md` — De 8 første oppdragene, hinder-matrise og norske Mulle-kombinasjoner.
- `docs/AUDIO_AND_INPUT_SPEC.md` — Lydliste og fryst `InputMap` for tastatur + gamepad.
- `docs/CC0_AUDIO_SOURCES.md` — Oversikt over 24 startlyder + verifiserte CC0-lydkilder og klippeskript.
- `docs/ANTIGRAVITY_PROMPTS.md` — Klipp-og-lim-prompter for Antigravity, Claude og Gemini.
