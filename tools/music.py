"""Original background music for Just Another Hero, synthesized from scratch (no samples).

Writes two seamless loops to game/assets/audio/:
  patrol.wav  calm, hopeful city cruise (D minor -> F major feel), 100 BPM
  action.wav  driving combat loop, 140 BPM, same key so crossfades sit together
Run: python3 tools/music.py
"""
import os, wave
import numpy as np

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "audio")


def note(n):  # MIDI note -> Hz
    return 440.0 * 2 ** ((n - 69) / 12)


def env(length, attack=.005, release=.08):
    t = np.arange(int(length * RATE)) / RATE
    e = np.minimum(1, t / attack) * np.exp(-t / max(release, 1e-4))
    return e


def osc(freq, length, kind="saw"):
    t = np.arange(int(length * RATE)) / RATE
    ph = (freq * t) % 1.0
    if kind == "saw":
        return 2 * ph - 1
    if kind == "square":
        return np.where(ph < .5, 1.0, -1.0)
    if kind == "tri":
        return 4 * np.abs(ph - .5) - 1
    return np.sin(2 * np.pi * ph)


def lowpass(x, cut):
    a = np.exp(-2 * np.pi * cut / RATE)
    y = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1 - a) * v + a * acc
        y[i] = acc
    return y


def place(buf, clip, start):
    s = int(start * RATE)
    e = min(len(buf), s + len(clip))
    buf[s:e] += clip[: e - s]


def kick():
    t = np.arange(int(.35 * RATE)) / RATE
    f = 45 + 110 * np.exp(-t * 30)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t * 9)


def snare(rng):
    t = np.arange(int(.22 * RATE)) / RATE
    return (rng.uniform(-1, 1, len(t)) * .7 + np.sin(2 * np.pi * 190 * t) * .4) * np.exp(-t * 18)


def hat(rng, open_=False):
    t = np.arange(int((.18 if open_ else .05) * RATE)) / RATE
    n = rng.uniform(-1, 1, len(t))
    n = n - lowpass(n, 6000)  # crude highpass
    return n * np.exp(-t * (12 if open_ else 60))


def song(bpm, bars, chords, bass_pattern, lead, drums, lead_kind, pad_level, seed):
    rng = np.random.default_rng(seed)
    beat = 60 / bpm
    length = bars * 4 * beat
    mix = np.zeros(int(length * RATE) + RATE)  # tail space, folded back for a seamless loop
    k, s = kick(), snare(rng)
    for bar in range(bars):
        root = chords[bar % len(chords)]
        t0 = bar * 4 * beat
        # Pad: soft detuned triad per bar.
        for iv in (0, 3 if root[1] == "m" else 4, 7):
            for det in (-0.08, 0.08):
                c = osc(note(root[0] + 48 + iv + det), 4 * beat, "saw") * env(4 * beat, .4, 3.0)
                place(mix, lowpass(c, 1400) * pad_level, t0)
        # Bass.
        for step, on in enumerate(bass_pattern):
            if on:
                n = root[0] + 36 + (12 if on == 2 else 0)
                c = osc(note(n), beat / 2, "square") * env(beat / 2, .003, .12)
                place(mix, lowpass(c, 700) * .32, t0 + step * beat / 2)
        # Drums.
        for step, sym in enumerate(drums):
            at = t0 + step * beat / 4
            if "k" in sym: place(mix, k * .9, at)
            if "s" in sym: place(mix, s * .45, at)
            if "h" in sym: place(mix, hat(rng) * .16, at)
            if "o" in sym: place(mix, hat(rng, True) * .14, at)
    # Lead melody: list of (beat_position, midi, beats).
    for pos, n, dur in lead:
        c = osc(note(n), dur * beat, lead_kind) * env(dur * beat, .01, dur * beat * .6)
        vib = 1 + .0  # kept dry; the synth is the character
        place(mix, lowpass(c, 2600) * .2 * vib, pos * beat)
    # Fold the tail onto the start so the loop is seamless.
    n = int(length * RATE)
    mix[: len(mix) - n] += mix[n:]
    mix = mix[:n]
    mix /= max(1e-6, np.abs(mix).max()) / .8
    return mix


def save(name, data):
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes((data * 32767).astype("<i2").tobytes())


# D minor family: Dm, Bb, F, C  (roots as MIDI offsets from C: D=2, Bb=10, F=5, C=0)
CHORDS = [(2, "m"), (10, ""), (5, ""), (0, "")]

patrol_lead = []
motif = [(0, 74, 1), (1, 77, 1), (2, 81, 1.5), (3.5, 79, .5), (4, 77, 2), (6, 74, 2),
         (8, 72, 1), (9, 74, 1), (10, 77, 1.5), (11.5, 76, .5), (12, 72, 4)]
for rep in range(2):
    for pos, n, d in motif:
        patrol_lead.append((pos + rep * 16, n + (0 if rep == 0 else 2 if n == 72 else 0), d))

patrol = song(100, 8, CHORDS, [1, 0, 0, 1, 0, 1, 0, 0], patrol_lead,
              ["k", "", "h", "", "s", "", "h", "", "k", "", "h", "k", "s", "", "h", "o"],
              "tri", .05, 11)

action_lead = []
riff = [(0, 74, .5), (.5, 74, .5), (1, 81, .5), (1.5, 79, .5), (2, 77, .5), (2.5, 76, .5), (3, 74, 1),
        (4, 72, .5), (4.5, 72, .5), (5, 79, .5), (5.5, 77, .5), (6, 76, 1), (7, 72, 1)]
for rep in range(4):
    for pos, n, d in riff:
        action_lead.append((pos + rep * 8, n + (12 if rep == 3 and d < 1 else 0), d))

action = song(140, 8, CHORDS, [2, 1, 2, 1, 2, 1, 2, 1], action_lead,
              ["kh", "h", "h", "h", "sh", "h", "kh", "h", "kh", "h", "kh", "h", "sh", "h", "h", "o"],
              "square", .035, 23)

save("patrol.wav", patrol)
save("action.wav", action)
print("patrol", round(len(patrol) / RATE, 2), "s  action", round(len(action) / RATE, 2), "s")
