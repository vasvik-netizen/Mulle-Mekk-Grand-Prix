# POI-katalog: Aktiviteter, Oppdrag, Skjulte deler & Hemmeligheter (21 steder)

Ingen lokasjoner på det utvidede verdenskartet (`kart_verdenskart_v3_utvidet.jpg`) er kun pynt. **Samtlige 21 POI-er** har en konkret spillaktivitet, en oppdragsgiver/quest, opplåsbare deler og en hemmelighet/Polaroid-oppdagelse.

Datakilde i Godot: `data/world/poi_catalog.json` (lastes av `scripts/data/WorldMapData.gd` og verifiseres av `tests/test_world_map_data.gd`).

## Sørvest — Dalen & Mulles Gård (Start / Hub)
| POI | Fremkomstmiddel | Aktivitet / Minispill | Oppdrag (Quest) | Belønning / Funn | Hemmelighet |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Mulles gård & verksted** (`mulle_farm`) | CAR, HOUSE | Bilbygging, husbygging, arbeidsbenk-reparasjon & pokalstue | **Første prøvetur** (`mission_first_drive`) | `car_extra_horn`, `house_foundation_stone` | Klikk på elghodet, radioen, kaffekjelen og veggtelefonen for skjulte skrotpoeng og replikker. |
| **Mulles båtbrygge** (`mulle_dock`) | BOAT | Båtbygging, sjøsetting & krabbeteine-sjekk | **Sjøsetting på fjorden** (`mission_first_boat`) | `boat_hull_rowboat`, `boat_rudder_wood` | Dra opp den gamle krabbeteina ved bryggekanten for skjult skrot og et gammelt jernanker. |
| **Mulles rullebane & hangar** (`mulle_airstrip`) | PLANE | Flybygging, vindpølse-sjekk & prøveflyvning | **Vinger over bygda** (`mission_first_flight`) | `plane_fuselage_wood`, `plane_wing_biplane`, `plane_prop_wood` | Snurr på den gamle trepropellen på hangarveggen for å finne en skjult lakkfarge. |
| **Gjørmehullet** (`mud_bog`) | CAR (krav: mud) | Trekk løs fastkjørt traktor med vinsj eller traktorhjul | **Sitter fast i myra!** (`mission_mud_rescue`) | `car_winch_front`, `car_wheel_tractor` | Bruk vinsj eller magnet ved trestubben i myra for å hale opp piggdekk. |
| **Figge Ferrums skraphaug** (`figge_scrapyard`) | CAR | Minispill: Skruesortering på samlebånd & skrot-byttehandel | **Skrotjakt hos Figge** (`mission_figge_visit`) | `car_engine_v8`, `car_supercharger_chrome` | Bruk Figges hesteskomagnet på bilvraket bakerst for å finne en ødelagt rakett-del. |
| **Bensinstasjonen** (`gas_station`) | CAR | Gratis tanking, lakkfarger, rykter & dekktrykk-test | **Tomt på pumpa** (`mission_fuel_delivery`) | `car_fuel_barrel`, `car_extra_headlights` | Ring tre ganger i servicebjella for å få en hemmelig retro-lakk av gamlemekanikeren. |

## Sørøst — Bygda, Havna & Grand Prix (Bil + Båt-overgang)
| POI | Fremkomstmiddel | Aktivitet / Minispill | Oppdrag (Quest) | Belønning / Funn | Hemmelighet |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Sagbruket ved elva** (`sawmill`) | CAR | Reparer vannhjulet & hent spesialskåret treverk | **Vannhjulet står stille** (`mission_sawmill_wheel`) | `house_wall_red_timber`, `car_spoiler_wood`, `house_porch_veranda` | Ta et Polaroid-bilde ved steinbroa i høstskogen og finn et gammelt trehjul ved tømmerstabelen. |
| **Bygdetorget** (`village_square`) | CAR | Minispill: Postrute på tid, oppslagstavle & landhandel | **Ekspresspost i bygda** (`mission_mail_run`) | `house_garden_greenhouse`, `house_window_muntins`, `car_extra_woodstove` | Les alle lappene på bygdas oppslagstavle for karttips til Smuglervika og Gruvedalen. |
| **Havnegata & brygga** (`harbor_quay`) | CAR, BOAT | Bytt fanget fisk mot båtdeler & veksle mellom bil og båt | **Varm kaffe til fyret** (`mission_harbor_coffee`) | `boat_cabin_wheelhouse`, `boat_awning_striped` | Rist på fiskekassene på kaia for å finne et gammelt messingkompass. |
| **Utstillingsplassen** (`fairground`) | CAR | Kjøretøyutstilling i 3 klasser: Raskest, Koseligst & Sprøest bygg | **Bygdas koseligste doning** (`mission_cozy_car_show`) | `car_extra_woodstove`, `boat_hull_bathtub`, `house_garden_doghouse` | Still ut et bygg med både vedovn og fluktstol (Fri Mekk) for hemmelig dommerpokal. |
| **Bygde-Grand Prix-banen** (`grand_prix_track`) | CAR | Finaleløp: Bygde-Grand Prix (3 runder mot 3 rivaler) + tidskjøring | **Bygde-Grand Prix** (`mission_grand_prix`) | `car_extra_rocket`, `boat_engine_outboard` | Finn snarveien bak høyballene i sving 2 på treningsrunden for ekstra skrotpoeng. |

## Nordvest (Dal) — Kun Bil (via mørk fjelltunnel)
| POI | Fremkomstmiddel | Aktivitet / Minispill | Oppdrag (Quest) | Belønning / Funn | Hemmelighet |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Fjelltunnelen** (`mountain_tunnel`) | CAR (krav: dark_tunnel) | Mørk tunnelkjøring med frontlykter & steinrydding | **Gjennom mørke kløfta** (`mission_tunnel_delivery`) | `car_extra_snowplow` | Tut med hornet midt inne i tunnelen for å avsløre en skjult skrotkasse i fjellnisjen. |
| **Gruvedalen** (`mining_valley`) | CAR (krav: dark_tunnel) | Benk-reparasjon på gammel gruvedampkjele & malmvogn-skattejakt | **Damp og belter i Gruvedalen** (`mission_mining_steam`) | `car_engine_steam`, `car_wheel_tracks`, `plane_cowling_copper` | Dytt den rustne malmvogna til enden av sporet for å finne en skjult Mester-tegning-bit. |

## Nordvest (Høyfjell) — Kun Fly / Sjøfly
| POI | Fremkomstmiddel | Aktivitet / Minispill | Oppdrag (Quest) | Belønning / Funn | Hemmelighet |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Værstasjonen (Snøplatået)** (`weather_station`) | PLANE (krav: snow) | Snøskilanding, reparer vindmåler & lås opp værvarsel på radioen | **Stormvarsel på Snøplatået** (`mission_highland_weather`) | `plane_engine_radial`, `plane_gear_skis` | Still inn radiomasta på riktig frekvens for å få live værmelding i hele spillet. |
| **Villmarkshytta** (`wilderness_cabin`) | PLANE, SEAPLANE | Fallskjerm-postslipp over hytta (eller sjøfly-landing på fjellvannet) | **Post fra oven til Skogvokteren** (`mission_wilderness_airdrop`) | `house_roof_turf_grass`, `house_wall_log_timber`, `plane_mail_drop_chute` | Ta et Polaroid-bilde av elgen ved fjellvannet for ekstra utmerkelse i Mekke-boka. |
| **Ørnetoppen flystripe** (`eagle_peak_airstrip`) | PLANE | Finaleløp: Luftens Baroner (luftring-løype over fjellkjeden) | **Luftens Baroner** (`mission_sky_barons`) | `plane_extra_floats`, `plane_wing_triplane` | Fly gjennom den høye gullringen over nordtoppen for hemmelig fly-lakk. |

## Nordøst — Ytterhavet & Skjærgården (Kun Båt / Sjøfly)
| POI | Fremkomstmiddel | Aktivitet / Minispill | Oppdrag (Quest) | Belønning / Funn | Hemmelighet |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Smuglervika** (`smugglers_cove`) | BOAT | Skjult vik (kun båt): Skattejakt etter sjeldne urverk- og båtdeler | **Urmakerens tapte skatt** (`mission_smugglers_gear`) | `boat_hull_sardine`, `boat_figurehead_dragon` | Åpne den gamle trekassen bak naustet for å finne et messing-periskop. |
| **Vrakstranda** (`shipwreck_beach`) | BOAT, SEAPLANE | Berging av gamle skipsdeler i sanda & drivved-sanking | **Skatten i skipsvraket** (`mission_shipwreck_boiler`) | `boat_boiler_steam`, `boat_sail_patchwork` | Plukk opp flaskeposten i vannkanten for et hint til Krabbeholmen. |
| **Fyrtårnøya** (`lighthouse_island`) | BOAT, SEAPLANE (krav: fog) | Tenn fyrlykta (fjerner tåke i skjærgården) & utsikts-Polaroid | **Lys over fjorden** (`mission_light_the_beacon`) | `boat_foghorn_brass`, `boat_lantern_bow` | Se i fyrvokterens kikkert etter at lykta er tent for å markere alle skjulte skjær på kartet. |
| **Regatta-sunden** (`regatta_buoys`) | BOAT | Finaleløp: Fjord-regatta mellom bøyer i vind og bølger | **Fjord-regattaen** (`mission_fjord_regatta`) | `plane_fuselage_wood`, `boat_pontoons_pair` | Bruk lappeteppe-seilet i den østre strømmen for gratis fartsbonus. |
| **Krabbeholmen** (`crab_islet`) | BOAT | Minispill: Fjordfisking (kun båt) & tømme krabbeteiner | **Fangst til Buffa** (`mission_fjord_fish`) | `boat_extra_fishing_rod`, `boat_crab_trap` | Fisk i skumringen med jernankeret ute for å fange den sjeldne gulltorsk-trofeet til Buffa. |

## UI-status på verdenskartet (`WorldMap.tscn`)
- **Rød/Blå nål (`pin_red` / `pin_anchor`):** Oppdaget POI med aktivt oppdrag eller aktivitet.
- **Gullstjerne (`pin_star`):** Hovedmål / finaleløp / nøkkel-landemerke, eller fullført POI (både quest og hemmelighet funnet).
- **Hengelås / Spørsmålstegn (`map_padlock` / `map_question_mark`) + Karttåke:** Låst bak reisebarriere inntil riktig farkost eller utstyr er bygget.
