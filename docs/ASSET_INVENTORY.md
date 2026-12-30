# Asset-inventar (Google Drive: `Mulle Mekk - Stilark`)

Generert direkte fra `tools/sheet_manifest.json` og kryssjekket 1-til-1 mot alle filer i Google Drive per 29. desember 2026:
- **Totalt bildefiler i Google Drive:** 66
- **Kanoniske filer (håndteres automatisk av `slice_sheets.py`):** 64 (32 ark → **348 enkelt-sprites/fliser** + **32 rene bakgrunner/kart/UI-flater**)
- **Deprecated filer (IKKE importer):** 2

---

## A. Kanoniske ark med rutenett (`sprite` / `seamless_tile`)
| Google Drive-filnavn | Modus | Layout | Anker | Antall | Målmappe i Godot |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `stilark_hovedcast.png` | `sprite` | 1×4 | `bottom` | 4 | `assets/art/characters/cast/` |
| `stilark_mulle_varianter.png` | `sprite` | rader:[4, 3] | `bottom` | 7 | `assets/art/characters/cast/` |
| `stilark_buffa_varianter.png` | `sprite` | 1×4 | `bottom` | 4 | `assets/art/characters/cast/` |
| `stilark_portretter_4x4_v2.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/characters/portraits/` |
| `stilark_npc_butikk_fisker_post_dommer.png` | `sprite` | 1×4 | `bottom` | 4 | `assets/art/characters/npcs/` |
| `stilark_npc_baker_smed_bonde_fyr.png` | `sprite` | 1×4 | `bottom` | 4 | `assets/art/characters/npcs/` |
| `stilark_npc_vet_kafe_blomst_skog.png` | `sprite` | 1×4 | `bottom` | 4 | `assets/art/characters/npcs/` |
| `stilark_npc_laerer_rorlegger_urmaker_mekaniker.png` | `sprite` | 1×4 | `bottom` | 4 | `assets/art/characters/npcs/` |
| `stilark_npc_variert_grunnark.png` | `sprite` | 2×5 | `bottom` | 10 | `assets/art/characters/npcs/` |
| `deler_bil_3x3.png` | `sprite` | 3×3 | `center` | 9 | `assets/art/parts/car/` |
| `deler_bat_3x3.png` | `sprite` | 3×3 | `center` | 9 | `assets/art/parts/boat/` |
| `deler_fly_3x3.png` | `sprite` | 3×3 | `center` | 9 | `assets/art/parts/plane/` |
| `deler_hus_3x3.png` | `sprite` | 3×3 | `bottom` | 9 | `assets/art/parts/house/` |
| `bil_karosseri_4x4.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/parts/car/` |
| `bil_motor_hjul_4x4.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/parts/car/` |
| `bat_ekstra_4x4.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/parts/boat/` |
| `bat_havn_ekstra_4x4.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/parts/boat/` |
| `fly_ekstra_4x4.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/parts/plane/` |
| `fly_sno_biome_4x4.png` | `sprite` | 4×4 | `bottom` | 16 | `assets/art/parts/plane/` |
| `hus_hage_4x4.png` | `sprite` | 4×4 | `bottom` | 16 | `assets/art/parts/house/` |
| `ekstra_oppfinnelser_4x4.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/parts/extra/` |
| `kjoretoy_rival_npc_4x3.png` | `sprite` | 3×4 | `bottom` | 12 | `assets/art/world/vehicles/` |
| `verden_skrot_4x4.png` | `sprite` | 4×4 | `bottom` | 16 | `assets/art/world/props/` |
| `props_verden_10.png` | `sprite` | 2×5 | `bottom` | 10 | `assets/art/world/props/` |
| `lop_hindringer_vfx_4x4.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/world/obstacles/` |
| `interior_stue_verksted_4x4.png` | `sprite` | 4×4 | `bottom` | 16 | `assets/art/world/interior/` |
| `ui_dashbord_8.png` | `sprite` | 2×4 | `center` | 8 | `assets/art/ui/` |
| `ui_rammer_ikoner_4x4.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/ui/` |
| `minispill_verktoy_3x3.png` | `sprite` | 3×3 | `center` | 9 | `assets/art/minigames/` |
| `minispill_verktoy_4x4.png` | `sprite` | 4×4 | `center` | 16 | `assets/art/minigames/` |
| `terreng_atlas_1_2x2.jpg` | `seamless_tile` | 2×2 | `full-bleed` | 4 | `assets/art/world/tiles/` |
| `terreng_atlas_2_papir_2x2.jpg` | `seamless_tile` | 2×2 | `full-bleed` | 4 | `assets/art/world/tiles/` |

## B. Kanoniske bakgrunner, kart og UI-flater (`copy_raw`)
| Google Drive-filnavn | Kanonisk målfil i Godot |
| :--- | :--- |
| `bakgrunn_verksted_dag.jpg` | `assets/art/backgrounds/workshop_day_bg.jpg` |
| `bakgrunn_verksted_kveld.jpg` | `assets/art/backgrounds/workshop_night_bg.jpg` |
| `bakgrunn_brygge_dag.jpg` | `assets/art/backgrounds/dock_day_bg.jpg` |
| `bakgrunn_brygge_skumring.jpg` | `assets/art/backgrounds/dock_evening_bg.jpg` |
| `bakgrunn_hangar_dag.jpg` | `assets/art/backgrounds/hangar_day_bg.jpg` |
| `bakgrunn_hangar_solnedgang.jpg` | `assets/art/backgrounds/hangar_evening_bg.jpg` |
| `bakgrunn_gardstun_tom_dag.jpg` | `assets/art/backgrounds/farmstead_empty_day_bg.jpg` |
| `bakgrunn_gardstun_regn.jpg` | `assets/art/backgrounds/farmstead_rain_bg.jpg` |
| `bakgrunn_stue_pokal.jpg` | `assets/art/backgrounds/living_room_bg.jpg` |
| `bakgrunn_skraphaug_dag.jpg` | `assets/art/backgrounds/scrapyard_day_bg.jpg` |
| `bakgrunn_skraphaug_kveld.jpg` | `assets/art/backgrounds/scrapyard_evening_bg.jpg` |
| `bakgrunn_bensinstasjon_dag.jpg` | `assets/art/backgrounds/gas_station_day_bg.jpg` |
| `bakgrunn_bensinstasjon_regn.jpg` | `assets/art/backgrounds/gas_station_rain_bg.jpg` |
| `bakgrunn_utstillingsplass.jpg` | `assets/art/backgrounds/exhibition_ground_bg.jpg` |
| `bakgrunn_fyrtarn_oy.jpg` | `assets/art/backgrounds/lighthouse_island_bg.jpg` |
| `bakgrunn_hoyfjell_dag.jpg` | `assets/art/backgrounds/mountain_summit_day_bg.jpg` |
| `bakgrunn_hoyfjell_storm.jpg` | `assets/art/backgrounds/mountain_storm_bg.jpg` |
| `bakgrunn_vrakstrand.jpg` | `assets/art/backgrounds/coastal_beach_bg.jpg` |
| `bakgrunn_bygdetorg_dag.jpg` | `assets/art/backgrounds/village_square_day_bg.jpg` |
| `bakgrunn_bygdetorg_kveld.jpg` | `assets/art/backgrounds/village_square_evening_bg.jpg` |
| `bakgrunn_skog_trebro.jpg` | `assets/art/backgrounds/forest_bridge_bg.jpg` |
| `bakgrunn_gjormehull.jpg` | `assets/art/backgrounds/mud_crossing_bg.jpg` |
| `bakgrunn_fjelltunnel.jpg` | `assets/art/backgrounds/mountain_tunnel_bg.jpg` |
| `bakgrunn_grand_prix_start.jpg` | `assets/art/backgrounds/grand_prix_start_bg.jpg` |
| `bakgrunn_regatta_start.jpg` | `assets/art/backgrounds/regatta_start_bg.jpg` |
| `bakgrunn_tittelskjerm.jpg` | `assets/art/backgrounds/title_screen_bg.jpg` |
| `minispill_arbeidsbenk_bg.jpg` | `assets/art/minigames/repair_bench_bg.jpg` |
| `minispill_samleband_bg.jpg` | `assets/art/minigames/conveyor_bg.jpg` |
| `minispill_fiske_bg.jpg` | `assets/art/minigames/fishing_bg.jpg` |
| `kart_verdenskart.jpg` | `assets/art/ui/world_map_bg.jpg` |
| `ui_mestertegning_tavle.jpg` | `assets/art/ui/master_blueprint_bg.jpg` |
| `ui_mekkebok_album.jpg` | `assets/art/ui/mechanic_book_bg.jpg` |

## C. DEPRECATED filer i Google Drive (IKKE IMPORTER!)
| Google Drive-filnavn | Grunn | Erstattet av |
| :--- | :--- | :--- |
| `stilark_cast_og_varianter.png` | Eldre, mer realistisk menneskestil før stil-låsen. | `stilark_hovedcast.png`, `stilark_mulle_varianter.png`, `stilark_buffa_varianter.png` |
| `portrettark_uttrykk_4x4.png` | Eldre, mer realistisk portrettstil før stil-låsen. | `stilark_portretter_4x4_v2.png` |
