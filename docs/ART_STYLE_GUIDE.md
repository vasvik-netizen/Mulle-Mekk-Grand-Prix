# Art Style Guide — Mulle Mekk & Bygde-Grand Prix

## 1. Visuell kjerneidentitet
- **Stil:** Håndmalt nordisk barnebok-akvarell med myk, litt ujevn sort tusjkontur (*wobbly black ink outlines*) og varm, jordnær fargepalett inspirert av *Mulle Mekk* (90-talls PC-spill) og *Flåklypa Grand Prix*.
- **Oppløsning:** Maks `1920×1080` (16:9). Alle sprites skjæres til `512×512` (deler, karakterer, portretter, UI) eller `1024×1024` (sømløse terrengfliser).

## 2. Kanoniske karakterregler (Ufravikelige)
1. **Forenklede bildebok-proporsjoner:** Karakterer skal IKKE se fotorealistiske eller «AI-menneskelige» ut. De skal ha enkle runde former, prikk-/knappøyne, markante neser og tydelig variasjon i høyde, bredde og hår.
2. **Mulle (Hovedkarakter):**
   - **IKKE BART!** Alltid glattbarbert overleppe.
   - Sort rund bowlerhatt, rød arbeidsskjorte, blå snekkerbukse med messingknapper og brune arbeidsstøvler.
   - **Tillatte antrekksvarianter:** Flygerlue + briller (Hangar/Fly), oransje redningsvest (Brygge/Båt), gul regnfrakk og sydvest (Regnvær).
   - **Kanoniske referanseark:** `stilark_hovedcast.png`, `stilark_mulle_varianter.png`, `stilark_portretter_4x4_v2.png`.
3. **Buffa (Hunden):**
   - Rufsete brun blanding med myke hengeører, mørk snute og grønt halsbånd med rund gullbrikke.
   - Oransje redningsvest ved båtkjøring/fisking.
   - **Kanoniske referanseark:** `stilark_hovedcast.png`, `stilark_buffa_varianter.png`, `stilark_portretter_4x4_v2.png`.
4. **Figge Ferrum (Skraphandler):** Hvit bustete bart/skjegg, runde briller, brun sixpence/caps og grønn lappet frakk.
5. **Bygderivalen:** Skinn-flygerlue med oppbrettede briller, rødt flagrende skjerf, grønn jakke, smalt og skråsikkert uttrykk.
6. **Stil-anker for nye NPC-er:** Bruk `stilark_npc_variert_grunnark.png` + `stilark_hovedcast.png` som referanse for alle fremtidige figurer.

## 3. Fast bildegenererings-prompt (for fremtidige utvidelser)
> `Scandinavian children's book watercolor and black ink illustration, simplified storybook character proportions (NOT realistic), warm earthy palette, hand-painted watercolor wash, slightly wobbly dark ink outlines, cozy 1990s Nordic PC game art style, soft natural lighting, isolated on clean transparent background. Do not render any text.`

## 4. Godot 4 2.5D-importregler & Ankere
| Type | Output-størrelse | Anker i PNG | `Sprite3D` innstillinger |
| :--- | :---: | :---: | :--- |
| Bil-/Båt-/Fly-/Husdeler | `512×512` | `center` | `pixel_size = 0.005`, `alpha_cut = OPAQUE_PREPASS`, `cast_shadow = ON`, `shaded = true` |
| Karakterer & NPC-er | `512×512` | `bottom` (føtter ved bunn) | Samme `pixel_size = 0.005`, bunnpivot så de står på bakken |
| Trær, bygninger, props | `512×512` | `bottom` | Samme `pixel_size = 0.005`, `cast_shadow = ON` |
| Dialog-portretter | `512×512` | `center` | Brukes i 2D `TextureRect` (`DialogueBox.tscn`) |
| Terrengfliser (2×2 atlas) | `1024×1024` | Full-bleed uten marg | `repeat_enable` i shader / `StandardMaterial3D` |
| Bakgrunner (16:9) | Original 16:9 | Full-bleed | Bakgrunnsplan i 3D eller `TextureRect` i minispill |
