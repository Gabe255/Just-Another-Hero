"""Two street loops, synthesized from scratch: busker.wav (plucked guitar) and boombox.wav (dance beat).
Run: python3 tools/street_music.py. Borrows the helpers of music.py without rewriting its songs."""
import os
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "music.py")).read()
exec(src[: src.index("# D minor family")])


def pluck(freq, length, rng):  # Karplus-Strong string
    n = int(RATE / freq)
    line = rng.uniform(-1, 1, n)
    line = lowpass(line, 3800)
    out = np.zeros(int(length * RATE))
    for i in range(len(out)):
        out[i] = line[i % n]
        line[i % n] = .4985 * (line[i % n] + line[(i + 1) % n])
    return out * np.minimum(1, np.arange(len(out))[::-1] / 400)


def fold(mix, length):
    n = int(length * RATE)
    mix[: len(mix) - n] += mix[n:]
    mix = mix[:n]
    return mix / np.abs(mix).max() * .8


rng = np.random.default_rng(5)
beat = 60 / 92
mix = np.zeros(int(16 * beat * RATE) + 2 * RATE)
# G  D  Em  C, fingerpicked: thumb on the beat, melody on top
for bar, notes in enumerate([(43, 55, 59, 62), (38, 57, 62, 66), (40, 55, 59, 64), (36, 55, 60, 64)]):
    for step, k in enumerate([0, 2, 3, 1, 0, 2, 3, 2]):
        place(mix, pluck(note(notes[k] + 12 * (k > 0) * 0), 1.6, rng) * (.9 if k == 0 else .6), (bar * 4 + step * .5 + .012 * (step % 2)) * beat)
for pos, n in [(0, 74), (1.5, 71), (2, 69), (3, 67), (4, 69), (5.5, 74), (6, 78), (8, 76), (9.5, 74), (10, 71), (11, 67), (12, 72), (13, 71), (14, 69), (15, 71)]:
    place(mix, pluck(note(n), 1.5, rng) * .8, pos * beat)
save("busker.wav", fold(mix, 16 * beat))

beat = 60 / 108
mix = np.zeros(int(16 * beat * RATE) + RATE)
k, s = kick(), snare(rng)
for bar in range(4):
    root = [45, 45, 41, 43][bar]
    for step, sym in enumerate(["k", "h", "h", "k", "s", "h", "k", "h", "h", "h", "k", "h", "s", "h", "h", "o"]):
        at = (bar * 4 + (step + (.18 if step % 2 else 0)) * .25) * beat
        if "k" in sym: place(mix, k, at)
        if "s" in sym: place(mix, s * .6, at)
        if "h" in sym: place(mix, hat(rng) * .2, at)
        if "o" in sym: place(mix, hat(rng, True) * .2, at)
    for step, iv in [(0, 0), (3, 0), (6, 12), (8, 0), (11, 10), (14, 7)]:
        place(mix, lowpass(osc(note(root - 12 + iv), beat * .7, "saw") * env(beat * .7, .004, .2), 520) * .7, (bar * 4 + step * .25) * beat)
    for step in (2, 5, 10, 13):
        for iv in (12, 15, 19):
            place(mix, lowpass(osc(note(root + iv), beat * .3, "square") * env(beat * .3, .004, .09), 2200) * .14, (bar * 4 + step * .25) * beat)
save("boombox.wav", fold(mix, 16 * beat))
