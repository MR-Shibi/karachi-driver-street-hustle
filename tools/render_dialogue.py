"""Render the original Roman Urdu script locally. See tools/VOICE.md."""
import argparse
import hashlib
import json
from pathlib import Path
import wave

import numpy as np
import onnxruntime as ort

RATE = 24000
ROOT = Path(__file__).resolve().parents[1]
# First style, second style, amount of second style, natural playback rate.
CAST = {
    "Shoaib": ("hm_omega", "hm_psi", .07, 1.018),
    "Mama": ("hf_beta", "hf_alpha", .24, .969),
    "Rashid": ("hm_psi", "hm_omega", .04, .944),
    "Imran": ("hm_omega", "hm_psi", .45, .964),
    "Hina": ("hf_alpha", "hf_beta", .04, 1.01),
    "shopkeeper": ("hm_psi", "hm_omega", .58, 1.034),
    "Ahsan": ("hm_psi", "hm_omega", .12, 1.067),
    "student": ("hf_alpha", "hf_beta", .45, 1.036),
    "resident": ("hf_beta", "hf_alpha", .52, 1.018),
    "rider": ("hm_omega", "hm_psi", .30, 1.045),
    "elder": ("hm_psi", "hm_omega", .20, .929),
    "driver": ("hm_psi", "hm_omega", .61, 1.004),
    "neighbour": ("hm_psi", "hm_omega", .08, .988),
}
REMOTE = {"answer", "milk", "demo", "wake"}
URGENT = {"help", "panic", "alarm", "hit", "ouch", "pain", "rider1", "rider2", "rider3"}
STREET = {"rider", "driver", "neighbour", "elder", "resident"}
FILES = {
    "hf_alpha.bin": "040be6a4425411cc01fda5fd06693c76bfa78572632852bc8cda9c99232ffb56",
    "hf_beta.bin": "cd83ae0bb9b2e4e4fb92b4973bd8d1822ca0036d3c498bf4fc89aa8e33917cc7",
    "hm_omega.bin": "b02d9222d9ed00ce26b302173a862c2c93f96cc40b5c422b8d14910b9ff34137",
    "hm_psi.bin": "644daf88ba8aeb7bd08950bbdcd4453bb280864e49dc4df93fabc6be32e03f37",
    "model_quantized.onnx": "fbae9257e1e05ffc727e951ef9b9c98418e6d79f1c9b6b13bd59f5c9028a1478",
    "tokenizer.json": "77a02c8e164413299b4b4c403b14f8e0e1c1b727db4d46a09d6327b861060a34",
}


def synthesizer(model_dir):
    for name, expected in FILES.items():
        with (model_dir / name).open("rb") as f:
            if hashlib.file_digest(f, "sha256").hexdigest() != expected:
                raise ValueError("Check the model file " + name)
    vocab = json.loads((model_dir / "tokenizer.json").read_text("utf8"))["model"]["vocab"]
    styles = {p.stem: np.fromfile(p, "<f4").reshape(-1, 256)
              for p in (model_dir / name for name in FILES if name.endswith(".bin"))}
    cfg = ort.SessionOptions()
    cfg.intra_op_num_threads = 3
    cfg.inter_op_num_threads = 1
    engine = ort.InferenceSession(str(model_dir / "model_quantized.onnx"), cfg,
                                  providers=["CPUExecutionProvider"])

    def take(role, speed, pronunciation):
        first, second, weight, _ = CAST[role]
        tokens = [vocab[ch] for ch in pronunciation]
        idx = len(tokens) - 1
        style = (1 - weight) * styles[first][idx] + weight * styles[second][idx]
        feed = {"input_ids": np.array([[0, *tokens, 0]], np.int64),
                "style": style[None, :], "speed": np.array([speed], np.float32)}
        return engine.run(None, feed)[0].reshape(-1)
    return take


def cry(y, key):
    """Extend the opening vowel of four reactions with pitch-synchronous grains."""
    # Take lengths are seconds from the start of voiced audio to the first gap.
    ends = {"hit": .24, "pain": .26, "ouch": .18, "panic": .25}
    if key not in ends:
        return y
    end = int(RATE * ends[key])
    segment = y[:end]
    # Estimate the glottal period near the sustained vowel. Keep the original
    # formants by replaying local waveform cycles with a shorter spacing.
    mid = end // 2
    voiced = segment[mid - 1152:mid + 1152]
    corr = np.correlate(voiced, voiced, "full")[len(voiced)-1:]
    low, high = (68, 151) if key == "panic" else (104, 268)
    period = int(low + np.argmax(corr[low:high]))
    if corr[period] < .3 * corr[0]:
        return y
    start = period + int(np.argmax(abs(segment[period:2*period])))
    marks = [start]
    while marks[-1] + 2.25 * period < end:
        center = marks[-1] + period
        # Track consecutive local pulses of the same polarity.
        pad = period // 5
        delta = np.argmax(segment[center-pad:center+pad] * np.sign(segment[start]))
        marks.append(center - pad + int(delta))
    new_len = int(RATE * (.405 if key == "panic" else .348))
    buf = np.zeros(new_len)
    win = np.hanning(2 * period)
    pos = period
    while pos < new_len - period:
        t = pos / new_len
        mark = marks[round(t * (len(marks)-1))]
        rise = np.interp(t, [0, .18, .37, .70, 1], [1.01, 1.32, 1.37, 1.17, .99])
        buf[pos-period:pos+period] += segment[mark-period:mark+period] * win / rise
        pos += round(period / (rise + .022 * np.sin(40*t)))
    buf *= np.interp(np.linspace(0, 1, new_len), [0, .1, .28, .79, 1], [0, .97, 1.22, .8, 0])
    # Air left in the tail of the cry, shaped by the same envelope.
    breath = np.random.default_rng(341).normal(size=new_len + 1)
    buf += np.diff(breath) * .005 * np.sin(np.linspace(0, np.pi, new_len))
    tail = y[end:].copy()
    tail[:180] *= np.linspace(0, 1, 180)
    return np.r_[buf, tail]


# CC0 performed reactions. Time limits are in seconds of the mono 24 kHz sources.
YELLS = {
    "hit": (221544, .17, 1.87, .97), "pain": (442288, 6.69, 7.55, .94),
    "ouch": (221544, .2, 1.88, .81), "rider1": (442288, 1.78, 2.53, .92),
    "rider2": (221544, .2, 1.85, 1.09), "rider3": (442288, 6.69, 7.55, .82),
}


def impact(key, words):
    source, start, end, pitch = YELLS[key]
    with wave.open(str(ROOT / "tools" / "foley" / f"{source}.wav"), "rb") as take:
        assert take.getparams()[:3] == (1, 2, RATE)
        take.setpos(int(start * RATE))
        raw = np.frombuffer(take.readframes(int((end - start) * RATE)), "<i2").astype(float)
    active = np.flatnonzero(abs(raw) > abs(raw).max() * .08)
    raw = raw[max(0, active[0] - 550):active[-1] + 1100]
    yell = np.interp(np.arange(0, len(raw), pitch), np.arange(len(raw)), raw)
    yell = .89 * np.tanh(yell * .31 / np.std(yell))
    yell[:128] *= np.linspace(0, 1, 128)
    yell[-1152:] *= np.linspace(1, 0, 1152)
    return np.concatenate([yell, np.zeros(1700), words])


def edit(y, role, key):
    """Cut padding without touching soft attacks. Keep natural breaths inside a line."""
    if not np.isfinite(y).all() or abs(y).max() < .05:
        raise ValueError(key + ": invalid take")
    nz = np.flatnonzero(abs(y) > abs(y).max() * .006)
    y = y[max(0, nz[0] - 700):nz[-1] + 1100].astype(np.float64)
    if key == "panic":
        y = cry(y, key)
    # Intonation is rendered once. Keep repeat performances at the same pitch.
    curve = [1, 1, 1, 1, 1]
    if key in URGENT:
        curve = [1.105, 1.13, 1.025, 1.075, 1.01]
    elif key.startswith("hurry") or key in {"warn", "brake", "watch", "outside", "road"}:
        curve = [1.025, 1.07, 1., 1.04, .97]
    elif key in {"wake", "again"}:
        curve = [1.01, 1.035, .995, 1., .99]
    elif key == "reply":
        curve = [.975, .973, .999, 1., .98]
    t = np.arange(len(y))
    rate = CAST[role][3] * np.interp(t, np.linspace(0, len(y), len(curve)), curve)
    x = np.cumsum(1 / rate)
    y = np.interp(np.arange(x[-1]), x, y)

    # High-pass rumble. For the remote end only, gently roll off the telephone
    # bandwidth. Padded FFT avoids folding the tail back onto the first word.
    remote = key in REMOTE
    street = role in STREET
    lo, hi = (205, 4650) if remote else ((105, 8200) if street else (68, 10200))
    nfft = 1 << (len(y) + 4095).bit_length()
    f = np.fft.rfftfreq(nfft, 1 / RATE)
    eq = 1 / np.sqrt((1 + (lo / np.maximum(f, 1))**6) * (1 + (f / hi)**12))
    if remote or street:
        eq *= 1 + (.32 if remote else .2) * np.exp(-((f - 2150) / 1200)**2)
    y = np.fft.irfft(np.fft.rfft(y, nfft) * eq, nfft)[:len(y)]
    if not remote:
        # Very quiet early reflections, with a longer return along the street.
        room = [(17, .053), (42, -.031), (78, .022)] if street else [(11, .04), (22, -.025)]
        direct = y.copy()
        for ms, gain in room:
            lag = ms * RATE // 1000
            y[lag:] += gain * direct[:-lag]

    # Match active speech, leaving space above the voice for engine and horns.
    blocks = y[:len(y) // 480 * 480].reshape(-1, 480)
    rms = np.sqrt(np.mean(blocks**2, axis=1))
    reference = np.sqrt(np.mean(rms[rms > .08 * rms.max()]**2))
    target = .203 if key in URGENT else .172
    y = .875 * np.tanh(y * target / (.875 * reference))
    fade = 264
    y[:fade] *= np.linspace(0, 1, fade)
    y[-fade:] *= np.linspace(1, 0, fade)
    if key in YELLS:
        y = impact(key, y)
    return np.rint(y * 32767).astype("<i2")


def write_clip(dest, pcm):
    with wave.open(str(dest), "wb") as w:
        w.setparams((1, 2, RATE, 0, "NONE", "NONE"))
        w.writeframes(pcm.tobytes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model", type=Path)
    parser.add_argument("work", type=Path)
    parser.add_argument("--only", nargs="+")
    parser.add_argument("--publish", action="store_true", help="Update the local Godot assets")
    parser.add_argument("--remix", action="store_true", help="Reuse cached dry speech")
    args = parser.parse_args()
    args.work.mkdir(exist_ok=True, parents=True)
    folder = args.work / "takes"
    folder.mkdir(exist_ok=True)
    lines = ["extends RefCounted", "## Generated by tools/render_dialogue.py", "const LINES={"]
    clips = {}
    if args.publish and args.only:
        parser.error("Publish a complete set so that captions and sound always match")
    data = json.loads(Path(__file__).with_name("dialogue.json").read_text("utf8"))
    take = None if args.remix else synthesizer(args.model)
    for key, (role, pace, caption, phonemes) in data.items():
        if args.only and key not in args.only:
            continue
        identity = json.dumps([role, CAST[role], pace, phonemes])
        stem = key + "-" + hashlib.sha256(identity.encode()).hexdigest()[:12]
        dry = args.work / (stem + ".npy")
        if take:
            np.save(dry, take(role, pace, phonemes))
        y = np.load(dry, allow_pickle=False)
        pcm = edit(y, role, key)
        length = len(pcm) / RATE
        print(key, role, round(length, 3), round(pcm.std() / 32768, 3), flush=True)
        if not .30 < length < 5 or pcm.std() < 1900 or not caption:
            raise ValueError("Check duration, audio level and caption for " + key)
        clips[key] = pcm
        write_clip(folder / (key + ".wav"), pcm)
        text = json.dumps(caption, ensure_ascii=False)
        lines.append(f'\t"{key}":[{text},preload("res://assets/voice/{key}.wav")],')
    if args.publish:
        asset_dir = ROOT / "assets" / "voice"
        if set(clips) != data.keys() or any(p.stem not in clips for p in asset_dir.glob("*.wav")):
            raise ValueError("Unexpected cue list")
        for key, pcm in clips.items():
            write_clip(asset_dir / (key + ".wav"), pcm)
        lines.append("}")
        (ROOT / "scripts" / "voices.gd").write_text("\n".join(lines) + "\n", "utf8", newline="\n")


if __name__ == "__main__":
    main()
