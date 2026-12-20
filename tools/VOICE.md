# Recording the dialogue

The game plays 98 mono WAVs and the offline name bank in assets/voice. Launching the game, running the tests and exporting in Godot require no speech service or separate voice download.

Ustad asks for outstanding repair credit on a return visit. Player replies use the voice chosen on the licence, including the female takes prefixed with `f_`.

## Cast and editing

The dialogue uses original Roman Urdu writing. The two fields after role and pace in [dialogue.json](dialogue.json) contain the caption and the phonetic performance. The latter began with Hindi phonemes from eSpeak NG and was edited by ear. For example, Shoaib’s greeting uses a joined salaam and MAMA asks him to pick up milk on his way back. The internal player voice preset keeps its original production name. Runtime captions substitute the local driver name. Nine lines also speak the chosen name. Spoken words use two local stock voice banks with pitch variations. The actor, bank, rate and insertion point are set in scripts/spoken_name.gd. A single composed stream keeps phrases and pauses together through playback and phone interruptions. All characters are fictional.

[The renderer](render_dialogue.py) mixes four stock Hindi styles from [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M) into recurring roles. Ahsan’s note and MAMA’s end of the call have a narrower bandwidth. Shoaib’s nearby voice retains its high frequencies. MAMA and Shoaib use revised conversational Urdu. Ustad Saleem shares the elder voice. The panic warning sustains a vowel with overlapping waveform grains. Six pedestrian and motorcycle impact lines mix a performed cry with a synthetic response. The two CC0 originals in tools/foley are mono 24 kHz WAV conversions of the Freesound HQ previews from [joseppujol](https://freesound.org/people/joseppujol/sounds/221544/) and [rockittt](https://freesound.org/people/rockittt/sounds/442288/). The YELLS table sets the cuts and pitch per line. Godot excludes the source effects via .gdignore. No recordings were used for voice training. The final pass matches active speech levels, fades sample edges and reserves headroom. Urgent reactions and regional pronunciation still benefit from human listening.

## Reproduce the takes

Use a separate work folder outside the Godot project. The tested renderer used Python 3.12, NumPy 2.3.5 and ONNX Runtime CPU 1.22.1. No GPU or API token is needed.

From the [pinned Apache-2.0 conversion](https://huggingface.co/onnx-community/Kokoro-82M-v1.0-ONNX/tree/1939ad2a8e416c0acfeecc08a694d14ef25f2231), put tokenizer.json, onnx/model_quantized.onnx and voices/{hf_alpha,hf_beta,hm_omega,hm_psi}.bin directly in a single MODEL folder. The Python tool checks all six SHA-256 values before rendering. Choose another WORK folder for the raw and processed takes.

```powershell
python tools/render_dialogue.py MODEL WORK --only salaam answer fine milk sure
python tools/render_dialogue.py MODEL WORK
python tools/render_dialogue.py MODEL WORK --remix --publish
python tools/render_names.py MODEL WORK/name-cache
godot --headless --import
godot --headless -s tests/dialogue.gd
godot --headless -s tests/upgrades.gd
```

Keep the nine addressable WAV imports in uncompressed mono 24 kHz PCM. Keep assets/voice/names.bin in both export filters. The bank starts with a 32-bit little-endian JSON length. Entries give offsets relative to the end of the JSON and lengths in 12 kHz logarithmically quantised bytes. Each voice includes whole names and shorter sounds for unfamiliar names. Both are rendered from the stock lexicon, independent of player data. The Roman pronunciation field overrides spelling for audio only.

Review the takes before the third command. The publish flag writes only to the local project and pairs the WAVs with scripts/voices.gd. The remix flag reads cached dry audio for the selected role, speed and phonemes. Regenerate after a model change. Check the gap in a replacement cry before adjusting the first-vowel boundaries. Final listening should include the call, bakery, horns and a muted playthrough.
