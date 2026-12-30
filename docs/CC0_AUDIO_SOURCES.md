# Lydpakke: Prosedural startpakke + Verifiserte CC0-kilder

Denne pakken kombinerer **umiddelbart spillbare lydfiler** (klare til Godot dag 1) med et **automatisert CC0-oppsett** slik at du enkelt kan oppgradere utvalgte lyder (spesielt dyr, vann og musikk) til ekte CC0-opptak på PC-en.

---

## 1. Hva som allerede følger med ferdig i ZIP-en (24 `.wav`-filer)
Pakk ut `mulle-mekk-audio-pack-v1.zip` rett i rotmappen til Godot-prosjektet ditt, så havner alle 24 lydfilene på eksakt riktige stier i `assets/audio/`:

### Motor-looper (`assets/audio/engines/` — 6 sømløse 44.1 kHz `.wav`-looper)
* `engine_mower_loop.wav` — Lett putrende totakter
* `engine_v8_loop.wav` — Dyp, varm V8-rumling
* `engine_steam_loop.wav` — Rytmisk dampkjele
* `engine_electric_loop.wav` — Stillegående elektrisk summing
* `engine_outboard_loop.wav` — Påhengsmotor over vann
* `engine_prop_loop.wav` — Klassisk flypropell

*(Tips i Godot: Marker disse 6 filene i FileSystem-panelet → Import-fanen → sett `Loop Mode = Forward` → klikk `Reimport` så looper de helt sømløst med `AudioManager.update_engine_pitch()`.)*

### Lydeffekter (`assets/audio/sfx/` — 18 `.wav`-filer)
* **Klare som de er (mekanisk / UI / dashbord):**
  `wrench_ratchet.wav`, `part_attach_thud.wav`, `part_detach_pop.wav`, `paint_spray.wav`, `welding_spark.wav`, `brass_horn.wav`, `winch_crank.wav`, `rocket_boost.wav`, `switch_click.wav`, `foghorn.wav`, `phone_ring.wav`, `camera_shutter.wav`, `trophy_fanfare.wav`
* **Syntetiserte plassholdere (anbefales å bytte til ekte CC0-opptak under):**
  `buffa_bark.wav`, `buffa_happy.wav`, `cow_moo.wav`, `mud_squelch.wav`, `water_splash.wav`

---

## 2. Verifiserte CC0-lydkilder (100 % fri bruk, ingen kreditering påkrevd)

| Lydkategori | Anbefalt CC0-pakke | Verifisert lenke | Erstatter / forbedrer |
| :--- | :--- | :--- | :--- |
| **Verksted & slag** | Kenney Impact Sounds (130 CC0) | `https://kenney.nl/assets/impact-sounds` | `part_attach_thud`, `wrench_ratchet`, `winch_crank` |
| **UI & brytere** | Kenney Interface Sounds (100 CC0) | `https://kenney.nl/assets/interface-sounds` | `switch_click`, `part_detach_pop`, `camera_shutter` |
| **Tre & metall** | Kenney RPG Audio (CC0) | `https://kenney.nl/assets/rpg-audio` | Dører, trekasser, metallklikk |
| **Motor-looper** | OpenGameArt: Racing Car Engine Sound Loops (CC0) | `https://opengameart.org/content/racing-car-engine-sound-loops` | `engine_v8_loop`, `engine_mower_loop` |
| **Kjøretøy & motor** | Pixelfx: Vehicle & Engine CC0 WAVs | `https://pixelfx.io/sfx/category/vehicle/` | Motorstart, tomgang, billyd |
| **Vann & gjørme** | OpenGameArt: 40 CC0 Water / Splash / Slime SFX | `https://opengameart.org/content/40-cc0-water-splash-slime-sfx` | `water_splash`, `mud_squelch` |
| **Korte plask** | OpenGameArt: 6 Short Water Splashes (CC0) | `https://opengameart.org/content/6-short-water-splashes` | `water_splash` |
| **Blandet SFX** | OpenGameArt: 100 CC0 SFX (rubberduck) | `https://opengameart.org/content/100-cc0-sfx` | `brass_horn`, `phone_ring`, `rocket_boost`, `welding_spark` |
| **Dyr & musikk** | Freesound.org (filtrert på `Creative Commons 0`) | `https://freesound.org` | `buffa_bark`, `buffa_happy`, `cow_moo`, trekkspill/vals |

---

## 3. Slik bruker du skriptene på PC-en

### A. Hente og pakke ut CC0-pakker (`tools/fetch_cc0_audio.py`)
```bash
# 1. Vis oversikten over alle verifiserte CC0-pakker
python tools/fetch_cc0_audio.py --list

# 2. Last ned pakker med direkte ZIP-lenke (f.eks. Kenney Interface Sounds)
python tools/fetch_cc0_audio.py --download-github

# 3. Åpne alle CC0-sidene i nettleseren for rask nedlasting
python tools/fetch_cc0_audio.py --open-pages

# 4. Pakk ut alle nedlastede lyd-ZIP-er fra Nedlastinger rett inn i assets/raw_audio/cc0_packs/
python tools/fetch_cc0_audio.py --unpack-dir ~/Downloads
```

### B. Klippe samlede lydklipp automatisk (`tools/slice_audio.py`)
Hvis du laster ned eller genererer én lang lydfil med flere SFX-er etter hverandre (med minst ca. 0,2 sekunder stillhet mellom hver lyd):
1. Legg filen i `assets/raw_audio/` (f.eks. `animals_and_nature_strip.wav`) og sjekk navnene i `tools/audio_slice_manifest.json`.
2. Kjør:
   ```bash
   python tools/slice_audio.py
   ```
   Eller klipp en vilkårlig fil direkte uten manifest:
   ```bash
   python tools/slice_audio.py --input min_lydstripe.wav --out-dir assets/audio/sfx --prefix buffa
   ```
Skriptet detekterer stillhet automatisk, trimmer luft, legger på myk 5 ms fade-in / 12 ms fade-out (ingen klikkelyd) og normaliserer til `-1.5 dBFS`.
