"""Cuts the recordings in sounds/raw/ into table sounds, as listed in sounds/clips.toml. Run by "vc.py sounds"."""
import json, tomllib
import numpy as np
import soundfile as sf

LOUDNESS = -14      # dB, loudest 50 ms of every clip
PEAK = -1           # dB, no clip goes above this


def lowpass(x, rate, hz):
    f = np.fft.rfftfreq(len(x), 1 / rate)
    return np.fft.irfft(np.fft.rfft(x, axis=0) / np.sqrt(1 + (f / hz) ** 4)[:, None], len(x), axis=0)

def cave(file, rate, tail=None):
    """The echo of the cave, left and right: a recording of one click through a reverb, at the clip's sample rate.
    tail: seconds after which it has died away, if that is sooner than in the recording."""
    x, was = sf.read(file, always_2d=True)
    if was != rate:
        f, n = np.fft.rfft(x, axis=0), round(len(x) * rate / was)
        new = np.zeros((n // 2 + 1, x.shape[1]), complex)
        k = min(len(f), len(new))
        new[:k] = f[:k]
        x = np.fft.irfft(new, n, axis=0)
    if tail:
        x = x * np.exp(-6.9 * np.arange(len(x)) / rate / tail)[:, None]
    return x / np.sqrt((x ** 2).sum(0))

def pitched(x, semitones):
    """Higher (and shorter) or lower (and longer), like a tape that runs faster or slower."""
    f = np.fft.rfft(x, axis=0)
    n = round(len(x) / 2 ** (semitones / 12))
    new = np.zeros((n // 2 + 1, x.shape[1]), complex)
    k = min(len(f), len(new))
    new[:k] = f[:k]
    return np.fft.irfft(new, n, axis=0) * n / len(x)

def convolve(x, ir):
    n = len(x) + len(ir) - 1
    return np.fft.irfft(np.fft.rfft(x, n, axis=0) * np.fft.rfft(ir, n, axis=0), n, axis=0)

def db(v):
    return 10 ** (v / 20)

def loudest(x, rate):
    w = int(rate * .05)
    power = np.convolve((x ** 2).mean(1), np.ones(w) / w)
    return np.sqrt(power.max())

def same(a, b):
    """True if two sound files hold the same audio: ogg files differ a little every time they are written."""
    if not b.exists():
        return False
    (x, rx), (y, ry) = sf.read(a, always_2d=True), sf.read(b, always_2d=True)
    return rx == ry and x.shape == y.shape and np.abs(x - y).max() < 1e-4

def make(raw, recipe, out):
    """Writes the clips to the folder out and returns {name: seconds}."""
    plan = tomllib.loads(recipe.read_text(encoding="utf-8"))
    made, count = {}, {}
    for c in plan["clips"]:
        audio, rate = sf.read(raw / c["raw"], always_2d=True)
        for (start, end), semitones in zip(c["cuts"], c.get("pitch", [0] * len(c["cuts"])), strict=True):
            x = audio[int(start * rate):int(end * rate)]
            if semitones:
                x = pitched(x, semitones)
            level = np.abs(x).max(1)
            x = x[max(0, int(np.argmax(level > level.max() * db(-30))) - int(.004 * rate)):].copy()
            for n, shape in (int(.002 * rate), slice(None)), (int(c.get("fade", .05) * rate), slice(None, None, -1)):
                n = min(n, len(x))
                ramp = (.5 - .5 * np.cos(np.linspace(0, np.pi, n)))[:, None]
                x[shape][:n] *= ramp
            if c.get("even"):
                w = int(.03 * rate)
                env = np.sqrt(np.convolve((x ** 2).mean(1), np.hanning(w) / np.hanning(w).sum(), "same")) + 1e-4
                x = x / (env ** c["even"])[:, None]
            if c.get("lowpass"):
                x = lowpass(np.vstack([x, np.zeros((rate // 10, x.shape[1]))]), rate, c["lowpass"])
            if c.get("reverb"):
                wet = convolve(np.repeat(x.mean(1, keepdims=True), 2, 1), cave(recipe.parent / plan["cave"], rate, c.get("tail")))
                wet *= c["reverb"] * np.sqrt((x ** 2).sum() / x.shape[1] / ((wet ** 2).sum() / 2))
                wet[:len(x)] += x * c.get("dry", 1)
                tail = np.abs(wet).max(1)
                x = wet[:len(tail) - int(np.argmax(tail[::-1] > tail.max() * db(-55)))]
                n = min(rate // 5, len(x))
                x[-n:] *= np.linspace(1, 0, n)[:, None]
            x = x * min(db(LOUDNESS) / loudest(x, rate), db(PEAK) / np.abs(x).max()) * db(c.get("gain", 0))
            if x.shape[1] == 2 and np.allclose(x[:, 0], x[:, 1], atol=1e-4):
                x = x[:, :1]
            count[c["name"]] = k = count.get(c["name"], 0) + 1
            name = f"{c['name']}{k}"
            sf.write(out / f"{name}.ogg", x, rate, format="OGG", subtype="VORBIS")
            info = {"$type": "sound", "import_path": f"{name}.ogg", "output_target": "backglass",
                    "volume_offset": 0, "left_right_offset": 0, "rear_front_offset": 0}
            (out / f"{name}.json").write_text(json.dumps(info, indent=2), encoding="utf-8", newline="\n")
            made[name] = len(x) / rate
    return made
