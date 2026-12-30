# Komplett start-delkatalog (40 deler)

Generert direkte fra `data/parts/starter_parts_catalog.json` slik at dokumentasjon og `.tres`-ressurser alltid er 100 % synkronisert.

| ID | Norsk navn | Kat. / Slot | Vekt | Kraft | Grep / Oppdr. / Løft | Tank | Kos | Dashbord / Hindringer |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `car_chassis_rusty` | Gammel stålramme | CAR / `CHASSIS` | 60 | 0 | G:0 O:0 L:0 | 0 | 5 | — |
| `car_wheel_barrow` | Trillebårhjul | CAR / `WHEEL` | 8 | 0 | G:18 O:0 L:0 | 0 | 5 | — |
| `car_wheel_tractor` | Traktorhjul | CAR / `WHEEL` | 24 | 0 | G:75 O:0 L:0 | 0 | 10 | løser:`mud` |
| `car_wheel_tracks` | Beltedrift | CAR / `WHEEL` | 38 | 0 | G:95 O:0 L:0 | 0 | 10 | løser:`mud`,`snow` 🔧Rep |
| `car_engine_mower` | Gressklippermotor | CAR / `ENGINE` | 18 | 45 | G:0 O:0 L:0 | 0 | 5 | — |
| `car_engine_v8` | Trimmet V8-motor | CAR / `ENGINE` | 55 | 145 | G:0 O:0 L:0 | 0 | 20 | løser:`steep_hill` ★Mester 🔧Rep |
| `car_engine_steam` | Dampkjele | CAR / `ENGINE` | 48 | 95 | G:0 O:0 L:0 | 25 | 35 | løser:`heavy_cargo` |
| `car_body_yellow_hood` | Gult panser | CAR / `BODY` | 22 | 0 | G:0 O:0 L:0 | 0 | 25 | — |
| `car_body_pickup_cab` | Gult førerhus | CAR / `BODY` | 34 | 0 | G:0 O:0 L:0 | 0 | 40 | løser:`rain` |
| `car_fuel_jerrycan` | Rusten bensinkanne | CAR / `FUEL` | 10 | 0 | G:0 O:0 L:0 | 65 | 5 | — |
| `car_fuel_barrel` | Vintønne-tank | CAR / `FUEL` | 22 | 0 | G:0 O:15 L:0 | 160 | 25 | — |
| `car_extra_horn` | Messinghorn | CAR / `EXTRA` | 4 | 0 | G:0 O:0 L:0 | 0 | 15 | knapp:`horn` løser:`cows`,`sheep` |
| `car_extra_rocket` | Rakett-booster | CAR / `EXTRA` | 28 | 85 | G:0 O:0 L:15 | 0 | 10 | knapp:`booster` løser:`steep_hill` ★Mester 🔧Rep |
| `car_extra_headlights` | Ekstralys | CAR / `EXTRA` | 5 | 0 | G:0 O:0 L:0 | 0 | 15 | knapp:`headlights` løser:`dark_tunnel` |
| `car_extra_snowplow` | Brøyteskjær | CAR / `EXTRA` | 26 | 0 | G:15 O:0 L:0 | 0 | 10 | knapp:`snowplow` løser:`snow` |
| `car_extra_woodstove` | Vedovn med pipe | CAR / `EXTRA` | 32 | 0 | G:0 O:0 L:0 | 0 | 65 | — |
| `boat_hull_rowboat` | Trebåt-skrog | BOAT / `HULL` | 45 | 0 | G:0 O:140 L:0 | 0 | 25 | — |
| `boat_hull_bathtub` | Badekar-skrog | BOAT / `HULL` | 32 | 0 | G:0 O:105 L:0 | 0 | 45 | — |
| `boat_hull_sardine` | Sardinboks-skrog | BOAT / `HULL` | 36 | 0 | G:0 O:135 L:0 | 0 | 20 | løser:`low_bridge` ★Mester 🔧Rep |
| `boat_engine_outboard` | Påhengsmotor | BOAT / `ENGINE` | 20 | 70 | G:0 O:0 L:0 | 50 | 5 | løser:`low_bridge` |
| `boat_sail_patchwork` | Lappeteppe-seil | BOAT / `SAIL` | 12 | 55 | G:0 O:0 L:0 | 999 | 35 | — |
| `boat_rudder_wood` | Treror | BOAT / `RUDDER` | 6 | 0 | G:45 O:5 L:0 | 0 | 5 | — |
| `boat_cabin_wheelhouse` | Styrehus i tre | BOAT / `BODY` | 28 | 0 | G:0 O:10 L:0 | 0 | 45 | løser:`rain` |
| `boat_extra_anchor` | Jernanker | BOAT / `EXTRA` | 14 | 0 | G:20 O:0 L:0 | 0 | 10 | knapp:`anchor` |
| `boat_extra_fishing_rod` | Fiskestang | BOAT / `EXTRA` | 3 | 0 | G:0 O:0 L:0 | 0 | 30 | knapp:`fishing_rod` |
| `plane_fuselage_wood` | Flykropp i tre | PLANE / `CHASSIS` | 48 | 0 | G:0 O:0 L:20 | 80 | 20 | — |
| `plane_wing_biplane` | Dobbeltdekker-vinge | PLANE / `WING` | 22 | 0 | G:0 O:0 L:125 | 0 | 15 | — |
| `plane_tail_rudder` | Haleror i lerret | PLANE / `TAIL` | 8 | 0 | G:35 O:0 L:15 | 0 | 5 | — |
| `plane_prop_wood` | Trepropell | PLANE / `PROPELLER` | 7 | 45 | G:0 O:0 L:10 | 0 | 10 | — |
| `plane_engine_radial` | Stjernemotor | PLANE / `ENGINE` | 42 | 150 | G:0 O:0 L:0 | 0 | 15 | løser:`steep_hill` ★Mester 🔧Rep |
| `plane_gear_wheels` | Landingshjul | PLANE / `WHEEL` | 12 | 0 | G:35 O:0 L:0 | 0 | 5 | — |
| `plane_gear_skis` | Snøski | PLANE / `WHEEL` | 14 | 0 | G:45 O:0 L:0 | 0 | 15 | løser:`snow` |
| `plane_extra_floats` | Sjøfly-pontonger | PLANE / `EXTRA` | 22 | 0 | G:20 O:130 L:0 | 0 | 20 | ★Mester |
| `house_foundation_stone` | Steingrunnmur | HOUSE / `FOUNDATION` | 0 | 0 | G:0 O:0 L:0 | 0 | 20 | — |
| `house_wall_red_timber` | Rød tømmervegg | HOUSE / `WALL` | 0 | 0 | G:0 O:0 L:0 | 0 | 35 | løser:`rain` |
| `house_roof_tiles` | Takstein-tak | HOUSE / `ROOF` | 0 | 0 | G:0 O:0 L:0 | 0 | 35 | løser:`rain`,`snow` |
| `house_chimney_brick` | Teglsteinspipe | HOUSE / `CHIMNEY` | 0 | 0 | G:0 O:0 L:0 | 0 | 25 | — |
| `house_window_muntins` | Sprossevindu | HOUSE / `EXTRA` | 0 | 0 | G:0 O:0 L:0 | 0 | 20 | — |
| `house_garden_greenhouse` | Drivhus med tomater | HOUSE / `GARDEN` | 0 | 0 | G:0 O:0 L:0 | 0 | 50 | ★Mester |
| `house_garden_doghouse` | Buffas hundehus | HOUSE / `GARDEN` | 0 | 0 | G:0 O:0 L:0 | 0 | 40 | — |
