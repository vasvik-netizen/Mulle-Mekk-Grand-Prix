# Oppdragsplan, Hinder-matrise og Mulle-dialoger

## 1. De 8 første oppdragene (Progresjonsløype Fase 1–5)

| ID | Tittel | Oppdragsgiver | Krav / Mål | Belønning |
| :--- | :--- | :--- | :--- | :--- |
| `mission_first_drive` | **Første prøvetur** | Mulle | Bygg en kjørbar bil i verkstedet (ramme + minst 2 hjul + motor + tank) og kjør ut på tunet. | 50 skrotpoeng + låser opp `car_extra_horn` |
| `mission_cow_jam` | **Kuer på grusveien** | Bondekona | Monter messinghorn (`horn`), kjør til bygdeveien og tut kuene vekk fra veien. | `car_wheel_tractor` + 75 skrotpoeng |
| `mission_figge_visit` | **Skrotjakt hos Figge** | Figge Ferrum | Kom deg forbi gjørmehullet (traktorhjul eller vinsj) til skraphaugen og fullfør **Skruesortering**. | Ødelagt `car_engine_v8` (må repareres) + 100 skrotpoeng |
| `mission_v8_repair` | **Liv i åtteren!** | Mulle | Ta den rustne V8-motoren til arbeidsbenken og fullfør **Benk-reparasjon**. | Reparerbar `car_engine_v8` (Mester-tegning #1) |
| `mission_mail_run` | **Ekspresspost i bygda** | Postbudet | Fullfør **Postrute på tid** fra bygdetorget med minst 6 leverte pakker. | `car_extra_headlights` + ny lakkfarge (Kongeblå) |
| `mission_tunnel_delivery` | **Gjennom mørke kløfta** | Fyrvokteren | Monter billykter (`headlights`) og frakt fyrlykt-pæra gjennom fjelltunnelen til brygga. | `car_extra_rocket` (Mester-tegning #2) + låser opp **Båtbrygga** |
| `mission_grand_prix` | **Bygde-Grand Prix** | Bygderivalen | Still til start med egen bil og slå rivalen over 3 runder på grusbanen. | Gullpokal (`grand_prix_gold`) + `boat_hull_rowboat` |
| `mission_fjord_fish` | **Fangst til Buffa** | Fiskeren | Bygg din første båt med fiskestang (`fishing_rod`) og fang 3 fjordfisk til Buffa. | `boat_sail_patchwork` + låser opp **Fjord-regatta** |

---

## 2. Hinder- og løsningsmatrise (Source of Truth)

| Hindring (`obstacle_id`) | Hvor i verden | Løses av `solves_obstacles` / `dashboard_action_id` | Konsekvens uten løsning |
| :--- | :--- | :--- | :--- |
| `mud` | Skogsvei / gjørmehull | `car_wheel_tractor`, `car_wheel_tracks`, `car_extra_winch` (`winch`) | Farten reduseres til 32 % + gjørmesprut + Mulle-tips. |
| `cows` | Grusvei ved gården | `car_extra_horn` (`horn`), `car_extra_gramophone` (`horn`) | Veien er blokkert til du tuter. |
| `sheep` | Høyfjellsvei | `car_extra_horn` (`horn`) | Sauene flytter seg sakte eller blokkerer. |
| `steep_hill` | Bakken mot høyfjellet | Høy `power / weight` (>= 1.1) eller `car_extra_rocket` (`booster`) | Bilen mister fart og ruller bakover. |
| `dark_tunnel` | Fjellkløfta | `car_extra_headlights` (`headlights`) | Mulle stopper ved åpningen: *"Her er det bekmørkt, du! Vi trenger lykter."* |
| `rain` | Regnbyger i bygda | `car_extra_wipers` (`wipers`) + `car_body_pickup_cab` | Dårligere sikt og mer glatt føre. |
| `snow` | Snøtoppen på høyfjellet | `car_wheel_tracks`, `car_extra_snowplow` (`snowplow`), `plane_gear_skis` | Kraftig redusert grep i snøen. |
| `fog` | Fjorden ved fyret | `boat_extra_foghorn` (`horn`) + tent fyrtårn | Tett tåke skjuler skjær og snarveier. |
| `low_bridge` | Sundet i skjærgården | Motorbåt uten høyt seil (`boat_sail_tall` er for høyt) | Seilmasta må legges ned eller byttes ut. |
| `heavy_cargo` | Tømmerhogst / trebro | Sterkt chassis + riktig vektbalanse | Trebroa knirker og advarer hvis bilen er for tung. |
