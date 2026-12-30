# Lydplan og Fryst InputMap-spesifikasjon

## 1. Fryst `InputMap` (registrert i `project.godot`)
Alle spillskript SKAL bruke disse aksjonsnavnene — aldri hardkodede taster.

| Aksjonsnavn | Tastatur (Primær) | Tastatur (Alt) | Gamepad (Xbox/Standard) | Bruk |
| :--- | :---: | :---: | :---: | :--- |
| `drive_forward` | `W` | `Pil opp` | `RT` | Gass (bil/båt/fly) |
| `drive_backward` | `S` | `Pil ned` | `LT` | Brems / revers |
| `steer_left` | `A` | `Pil venstre` | Venstre stikke venstre | Sving venstre / ror |
| `steer_right` | `D` | `Pil høyre` | Venstre stikke høyre | Sving høyre / ror |
| `pitch_up` | `Q` | — | — | Fly: løft nese |
| `pitch_down` | `E` | — | — | Fly: senk nese |
| `interact` | `F` | — | `X` | Klikk/snakk/gå inn i POI |
| `open_map` | `M` | — | `Back / View` | Åpne/lukk verdenskart |
| `dashboard_action_1` | `1` | `H` | — | Første dynamiske dashbord-knapp (f.eks. Horn) |
| `dashboard_action_2` | `2` | `Space` | — | Andre dashbord-knapp (f.eks. Booster / Vinsj) |
| `dashboard_action_3` | `3` | `L` | — | Tredje dashbord-knapp (f.eks. Lykter) |
| `dashboard_action_4` | `4` | `R` | — | Fjerde dashbord-knapp (f.eks. Viskere / Fiskestang) |
| `photo_mode` | `P` | — | — | Ta Polaroid-bilde |
| `pause_menu` | `Esc` | — | `Start / Menu` | Pause / innstillinger |

## 2. Lydliste (`assets/audio/` — 24 startfiler inkludert i `mulle-mekk-audio-pack-v1.zip`)
### Motor-looper (`assets/audio/engines/` — sømløse `.wav` / `.ogg`)
- `engine_mower_loop.wav`, `engine_v8_loop.wav`, `engine_steam_loop.wav`, `engine_electric_loop.wav`, `engine_outboard_loop.wav`, `engine_prop_loop.wav`

### Lydeffekter (`assets/audio/sfx/` — korte `.wav`)
- **Verksted:** `wrench_ratchet.wav`, `part_attach_thud.wav`, `part_detach_pop.wav`, `paint_spray.wav`, `welding_spark.wav`
- **Dashbord:** `brass_horn.wav`, `winch_crank.wav`, `rocket_boost.wav`, `switch_click.wav`, `foghorn.wav`
- **Verden & Figur:** `buffa_bark.wav`, `buffa_happy.wav`, `cow_moo.wav`, `mud_squelch.wav`, `water_splash.wav`, `phone_ring.wav`, `camera_shutter.wav`, `trophy_fanfare.wav`

### Musikk & Radio (`assets/audio/music/` — `.ogg`)
- `radio_cozy_accordion.ogg`, `radio_fjord_waltz.ogg`, `race_grand_prix.ogg`
