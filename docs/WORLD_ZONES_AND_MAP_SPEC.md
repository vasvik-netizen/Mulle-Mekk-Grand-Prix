# Verdenskart, Soneinndeling & Reisebarrierer (v3 — Utvidet Region)

Dette dokumentet beskriver det utvidede regionkartet (`kart_verdenskart_v3_utvidet.jpg`) og reglene for hvordan **bil, båt, fly og sjøfly** fungerer som naturlige nøkler til ulike deler av verden i **Mulle Mekk & Bygde-Grand Prix**.

---

## 1. Hovedprinsipp: Fremkomstmiddel som progresjonsnøkkel

Spillverdenen er delt inn i **fire store kvadranter** med naturlige barrierer (stupbratte fjellvegger, mørke tunneler, åpent hav uten broer og veiløs villmark). Ingen soner sperres med kunstige usynlige vegger uten grunn — det skal alltid være visuelt innlysende hvorfor et bestemt kjøretøy trengs.

| Sone / Kvadrant | Dominerende fremkomstmiddel | Naturlige barrierer & krav |
| :--- | :--- | :--- |
| **Sørvest: Dalen & Mulles Gård** | **Bil** (start) | Grusveier, gjørmehull (`mud`), drivstoffrekkevidde. |
| **Sørøst: Bygda, Havna & Grand Prix** | **Bil** (tilkomst) + **Båt** (ut fra havna) | Tettbygde gater, elvebro, grusbane (`booster` anbefalt i finalen). |
| **Nordvest (dal): Gruvedalen** | **Kun Bil** | Nåes kun via **Fjelltunnelen** (`dark_tunnel` — krever frontlykter/lyskaster; for trangt for fly, intet vann). |
| **Nordvest (platå): Høyfjellet & Villmarka** | **Kun Fly** | Stupbratte fjellvegger uten veier eller havn. Krever tilstrekkelig løft (`lift > weight`) og **snøski** (`snow`) for trygg landing på Værstasjonen. |
| **Nordøst: Ytterhavet & Skjærgården** | **Kun Båt** *(+ Sjøfly med pontonger som sen snarvei)* | Bredt åpent fjordhav uten broer, trange skjær og ingen landingsstripe. Tåke/skjær i ytterkanten (`fog` / tåkelur). |

---

## 2. Komplett POI-tabell (21 steder på `kart_verdenskart_v3_utvidet.jpg`)

Koordinatene er normalisert `(0.0 – 1.0)` fra øvre venstre hjørne av `kart_verdenskart_v3_utvidet.jpg`, slik at `WorldMap.tscn` kan plassere nåler, markører og tåkeskyer uavhengig av zoom og skjermoppløsning.

| ID | Navn | Kvadrant | Tillatte typer | Krav / Hinder | Kartposisjon `(x, y)` | Bakgrunnsfil |
| :--- | :--- | :--- | :--- | :--- | :---: | :--- |
| `mulle_farm` | Mulles gård & verksted | SV | `CAR`, `HOUSE` | Ingen (start) | `(0.15, 0.52)` | `bakgrunn_verksted_dag.jpg` |
| `mulle_dock` | Mulles båtbrygge | SV | `BOAT` | Båtbygging | `(0.07, 0.57)` | `bakgrunn_brygge_dag.jpg` |
| `mulle_airstrip` | Mulles rullebane & hangar | SV | `PLANE` | Flybygging | `(0.18, 0.64)` | `bakgrunn_hangar_dag.jpg` |
| `mud_bog` | Gjørmehullet | SV | `CAR` | `mud` (traktorhjul/belter/vinsj) | `(0.30, 0.75)` | `bakgrunn_gjormehull.jpg` |
| `figge_scrapyard` | Figge Ferrums skraphaug | SV | `CAR` | Ingen | `(0.32, 0.50)` | `bakgrunn_skraphaug_dag.jpg` |
| `gas_station` | Bensinstasjonen | SV | `CAR` | Ingen | `(0.39, 0.53)` | `bakgrunn_bensinstasjon_dag.jpg` |
| `sawmill` | Sagbruket ved elva | SØ | `CAR` | Ingen | `(0.52, 0.45)` | `bakgrunn_hostskog_sagbruk.jpg` |
| `village_square` | Bygdetorget & kirka | SØ | `CAR` | Ingen | `(0.62, 0.59)` | `bakgrunn_bygdetorg_dag.jpg` |
| `harbor_quay` | Havnegata & brygga | SØ | `CAR`, `BOAT` | Ingen | `(0.70, 0.65)` | `bakgrunn_havnegate_dag.jpg` |
| `fairground` | Utstillingsplassen | SØ | `CAR` | Ingen | `(0.67, 0.72)` | `bakgrunn_utstillingsplass.jpg` |
| `grand_prix_track` | Bygde-Grand Prix-banen | SØ | `CAR` | Finaleløp (`booster` fordel) | `(0.65, 0.84)` | `bakgrunn_grand_prix_start.jpg` |
| `mountain_tunnel` | Fjelltunnelen | NV (lav) | `CAR` | `dark_tunnel` (lykter) | `(0.19, 0.43)` | `bakgrunn_fjelltunnel.jpg` |
| `mining_valley` | Gruvedalen | NV (lav) | `CAR` | Via Fjelltunnelen | `(0.27, 0.39)` | `bakgrunn_gruvedalen.jpg` |
| `weather_station` | Værstasjonen (Snøplatået) | NV (høy) | `PLANE` | `snow` (snøski) + høyt løft | `(0.07, 0.30)` | `bakgrunn_hoyfjell_dag.jpg` |
| `wilderness_cabin` | Villmarkshytta | NV (høy) | `PLANE`, `SEAPLANE` | Veiløs (postslipp / sjøfly på vannet) | `(0.13, 0.23)` | `bakgrunn_skog_trebro.jpg` |
| `eagle_peak_airstrip` | Ørnetoppen flystripe | NV (høy) | `PLANE` | Kort grusstripe + sidevind | `(0.36, 0.22)` | `bakgrunn_ornetoppen_flystripe.jpg` |
| `smugglers_cove` | Smuglervika | NØ | `BOAT` | Trangt sund (kun båt) | `(0.72, 0.32)` | `bakgrunn_smuglervika.jpg` |
| `shipwreck_beach` | Vrakstranda | NØ | `BOAT`, `SEAPLANE` | Skjær / grunne | `(0.75, 0.44)` | `bakgrunn_vrakstrand.jpg` |
| `lighthouse_island` | Fyrtårnøya | NØ | `BOAT`, `SEAPLANE` | `fog` (tåkelur ved uvær) | `(0.85, 0.40)` | `bakgrunn_fyrtarn_oy.jpg` |
| `regatta_buoys` | Regatta-sunden | NØ | `BOAT` | Båtrace-løype | `(0.80, 0.52)` | `bakgrunn_regatta_start.jpg` |
| `crab_islet` | Krabbeholmen | SØ/NØ | `BOAT` | Kun båt (ingen bro) | `(0.94, 0.83)` | `bakgrunn_brygge_skumring.jpg` |

> **Merk om Sjøfly (`SEAPLANE`):** En `PLANE` som har montert pontonger (`plane_floats`) får automatisk egenskapen `can_land_on_water = true`, og kan lande ved `lighthouse_island`, `shipwreck_beach` og fjellvannet ved `wilderness_cabin`. Trange viker som `smugglers_cove` og `crab_islet` forblir **kun båt**.

---

## 3. Karttåke (*Fog of War*) og gradvis åpning

Bruk sky-spritene i rad 1 av `ui_kart_overlays_fog_4x4.png` (`fog_cloud_1` – `fog_cloud_4`) som myke lag over låste regioner på verdenskartet:

1. **Start (Kapittel 1 — Bil):** Sørvest og Sørøst er synlige. Nordvest-platået (Høyfjellet) og Nordøst (Ytterhavet) dekkes av håndmalte akvarellskyer og hengelås/spørsmålstegn-ikoner.
2. **Tunnelåpning:** Så snart spilleren monterer frontlykter på bilen og kjører inn i `mountain_tunnel`, åpnes `mining_valley`.
3. **Båt bygget (`BOAT` sjøsatt):** Tåken over indre fjord og `lighthouse_island` / `shipwreck_beach` / `smugglers_cove` løftes med myk fade-animasjon (1.2 sek).
4. **Fly bygget (`PLANE` tar av):** Skydekket over `eagle_peak_airstrip`, `weather_station` og `wilderness_cabin` sprekker opp.

---

## 4. Teknisk skalering i Godot 4 (`WorldMap.tscn` & 2.5D-verden)

### A. Panorérbart og zoombart verdenskart (`WorldMap.tscn`)
* Kartteksturen `kart_verdenskart_v3_utvidet.jpg` lastes inn i en `Control`/`TextureRect` inne i et kamerastyrt `SubViewport` eller med en `Camera2D`-node med `zoom` mellom `1.0` (full oversikt) og `2.4` (nærbilde av bygda).
* Ved start fokuserer kartet på spillerens nåværende kvadrant (zoom `1.6`), og zoomer automatisk ut til `1.0` når spilleren sitter i fly eller klikker på forstørrelsesglass-ikonet (`icon_magnifier`).
* Spillerens aktive fremkomstmiddel vises med riktig markør fra rad 3 i `ui_kart_overlays_fog_4x4.png` (`map_marker_car`, `map_marker_boat`, `map_marker_plane`).

### B. 3D-skala og høydekamera for fly (`PlaneController.gd`)
For at avstandene skal føles store i lufta uten å overbelaste ytelsen (`Compatibility`-renderer):
* **Bakkemodus (`CAR` / `BOAT`):** Standard kamera-høyde (`Y = 12–16`), normal 2.5D-hastighet.
* **Flymodus (`PLANE`, `altitude > 10`):**
  * Kameraet glir mykt opp og ut (`FOV` / orto-størrelse økes med 1.8×–2.2×).
  * Oververdens-skalering gjør at reisetiden fra Mulles rullebane til Ørnetoppen føles som 20–35 sekunder med aktiv styring, vindkast og skyer som passerer under vingene.
  * Detaljerte bakkeprops (trær, gjerder, bygninger) lastes kun inn for aktiv sone-chunk (enkel radius-basert `Node3D`-streaming rundt POI-ene).

---

## 5. Kodeintegrasjon
Se `WorldMapData.gd` (lastet opp i samme Drive-mappe — legges inn i `scripts/data/WorldMapData.gd`) for ferdig GDScript-definisjon av alle 21 POI-er, koordinater, krav og Fog-of-War-grupper.
