# Mind The Van • asset register

First produced 17 December 2026 during Banao Express. No earlier custom assets, photographs, vehicle logos, music or paid asset libraries are included.

|Item|Creation and source|Use and attribution|
|---|---|---|
|Mark, title lettering, screens, map symbols|Codex-assisted original SVG geometry in assets/mark.svg and draw calls in scripts/hud.gd|Project originals. No external asset attribution.|
|Three vehicles, wheels, glass, dashboard, marquee, shops and street props|Codex-assisted original meshes, lighting and transforms in scripts/art.gd|Project originals, editable at source. Stylized representations with fictional plates.|
|Moving cars, rickshaws and rider clothing|Original cross-section profiles and batched trims in scripts/fleet.gd and scripts/bikes.gd. Original facial details, scarves and tunic variants in scripts/art.gd.|No third-party model or recording.|
|White starter hatch and custom mesh tools|Original Godot cross-section meshes, tyres, cabin and lights in scripts/hatch.gd and scripts/forms.gd. Shape inspired by a compact Pakistani hatchback.|Fictional body details. No manufacturer marks or real plate on the starter.|
|Four-way crossing|Procedural buildings, gates, light fixtures and street props in scripts/chowk.gd, 18 Dec 2026.|Fictional street layout and finishes.|
|Guests and passengers|Original shared tunic, trouser, head and sleeve meshes in scripts/art.gd|Simplified jointed figures. No likeness references.|
|Rickshaws and background cars|Original procedural meshes in scripts/traffic.gd|Simplified models for the prototype.|
|Motorcycles, riders and roadside walkers|Original articulated rigs, path design and procedural limb motion in scripts/bikes.gd, scripts/kerbside.gd and scripts/art.gd, 18 Dec 2026|No external models or motion capture.|
|Pavement and surface feedback|Original seeded road mesh, painted patches, cracks, depressions and synthesized rumble in scripts/pavement.gd, scripts/art.gd and scripts/sound.gd, 18 Dec 2026|Project originals.|
|Impact deformation, scrape marks, motorcycle fall and landing sound|Original Codex-assisted surface subdivision, rig motion and synthesized PCM in scripts/bodywork.gd, scripts/bike_fall.gd and scripts/sound.gd, 18 Dec 2026|No third-party crash footage, motion clips or recordings.|
|Traffic deformation, street gestures, exclamations and captions|Original Codex-assisted procedural deformation, joint movement, synthesized vowel sounds and Roman Urdu dialogue in scripts/traffic.gd, scripts/art.gd, scripts/reactions.gd and scripts/sound.gd, 18 Dec 2026|No external recordings. docs/exchange.jpg is a local game frame. The traffic impact and dent screenshots show the exported game in Chrome.|
|66 Urdu utterances in assets/voice and corresponding captions|Original project writing and phonetic prompts in tools/render_dialogue.py, synthesized locally on 18–19 Dec 2026 with [eSpeak NG](https://github.com/espeak-ng/espeak-ng) via [espeakng-loader 0.2.4](https://pypi.org/project/espeakng-loader/0.2.4/), Hindi formant voice variants|The generator is a separate GPL-3.0-or-later tool. Only synthesized output of project dialogue ships. No library, voice database, model, external recording or cloned voice is bundled.|
|Resident faces in assets/surfaces/residents.png|Original fictional faces on a single atlas from built-in OpenAI image generation on 19 December, mapped onto new procedural geometry in scripts/portraits.gd.|No personal photo or public figure reference.|
|Open shops, stall fittings and horns|Original Godot meshes in scripts/bazaar.gd and synthesized two-tone PCM in scripts/sound.gd.|No third-party recording or shop logo.|
|Garage, showroom, staff and uniforms|Original procedural shop bays, props, employee figures and gestures in scripts/services.gd|Created for the project, 18 Dec 2026.|
|Stone veneer, packed earth and blue floral cotton in assets/surfaces|Original text-to-image material tiles via built-in OpenAI image generation, 18 Dec 2026. Orthographic diffuse textures from written material descriptions.|For mapped 3D surfaces. No personal photos, external texture packs or branded content.|
|Shoaib, backpack, laptop, charpai, hallway, grille and staircase|Original procedural models and joint animation in scripts/student.gd and scripts/apartment.gd. The facial diffuse map in assets/surfaces/visage.png was generated from a written description with OpenAI image generation on 18 Dec 2026.|Fictional face, no scan, portrait photograph, personal data or third-party rig shipped.|
|Plaster and black marble|Original tiling surface images generated from text with OpenAI image generation on 19 Dec 2026.|Used for architecture and flooring. No source photographs included.|
|Engine and feedback sounds|Original waveforms generated in scripts/sound.gd|Synthesized effects. No recordings or samples acquired.|
|Godot 4.8 Standard and templates, default UI font and bundled libraries|[Godot contributors](https://godotengine.org/download/archive/4.8-stable/) • obtained 17 December 2026, unmodified|MIT engine permits commercial use and redistribution with notice. Bundled component terms and credits are included in NOTICES.txt generated from the engine at packaging.|
|Noto Nastaliq Urdu font|[The Noto Project Authors](https://github.com/google/fonts/tree/main/ofl/notonastaliqurdu), copyright 2022. Acquired 18 December 2026. Original variable font, filename simplified, no font modifications.|SIL Open Font License 1.1. Commercial use and bundling permitted with the copyright and license in assets/fonts/OFL.txt and distribution packages. No standalone sale.|

Original generated files accompany the owner's build. No separate public reuse license is granted for project originals by this register. Engine and third-party terms remain in effect.

The package builder calls tools/notices.gd to retain the complete engine copyright and component notices. See [Godot licensing](https://godotengine.org/license/).
