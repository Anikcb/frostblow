"""Creates every sound effect of the game from noise and tones.

Run from the project folder:  python3 tools/make_sounds.py
"""
import math
import random
import struct
import wave
from concurrent.futures import ProcessPoolExecutor

RATE = 44100
TAU = math.tau


def samples(seconds):
    return int(seconds * RATE)


def filtered_noise(seconds, low_or_band, freq, damping, seed):
    """Noise through a filter whose frequency is given by freq(t from 0 to 1)."""
    rng = random.Random(seed)
    count = samples(seconds)
    low = band = soft = 0.0
    out = []
    for i in range(count):
        f = 2 * math.sin(math.pi * min(freq(i / count), RATE / 7) / RATE)
        low += f * band
        high = rng.uniform(-1, 1) - low - damping * band
        band += f * high
        soft += min(1.0, f) * (band - soft)  # takes the harsh hiss out
        out.append(low if low_or_band == "low" else soft)
    return out


def shape(sound, envelope):
    n = len(sound)
    return [s * envelope(i / n) for i, s in enumerate(sound)]


def tone(seconds, freq, fade, harmonics=((1, 1.0),)):
    """A bell-like tone; a bigger fade makes it die away faster."""
    out = []
    for i in range(samples(seconds)):
        t = i / RATE
        attack = min(1.0, t / 0.004)
        out.append(attack * sum(a * math.exp(-fade * t * (1 + 0.4 * (h - 1))) * math.sin(TAU * freq * h * t) for h, a in harmonics))
    return out


def crackle(seconds, count, seed, low=1500, high=5000, crowd=1.0):
    """Many tiny clicks, like ice cracking or snow being pressed."""
    rng = random.Random(seed)
    out = [0.0] * samples(seconds)
    for _ in range(count):
        start = int(len(out) * rng.random() ** crowd * 0.92)
        freq = rng.uniform(low, high)
        loud = rng.uniform(0.2, 1.0)
        for i in range(min(samples(0.018), len(out) - start)):
            t = i / RATE
            out[start + i] += loud * math.exp(-t * 330) * math.sin(TAU * freq * t)
    return out


def mix(*layers):
    """Each layer is (sound, loudness, start in seconds)."""
    out = [0.0] * max(len(s) + samples(at) for s, _, at in layers)
    for sound, loud, at in layers:
        start = samples(at)
        top = max(map(abs, sound)) or 1.0
        for i, s in enumerate(sound):
            out[start + i] += s / top * loud
    return out


def swell(peak, power=1.0):
    """Rises until `peak`, then falls to silence."""
    return lambda t: (t / peak if t < peak else ((1 - t) / (1 - peak)) ** 2) ** power


BELL = ((1, 1.0), (2, 0.35), (3, 0.15), (4.2, 0.08))


def sweep(seconds, start, end, drop, fade):
    """A deep punch: a pure tone that falls quickly from `start` to `end` Hz."""
    out, turn = [], 0.0
    for i in range(samples(seconds)):
        t = i / RATE
        turn += TAU * (end + (start - end) * math.exp(-t * drop)) / RATE
        out.append(math.sin(turn) * math.exp(-t * fade) * min(1, t / 0.003))
    return out


def room(sound, wet, seconds):
    """Adds the soft echo of a hall, which makes a short sound feel rich."""
    dry = sound + [0.0] * samples(seconds)
    total = [0.0] * len(dry)
    for delay, keep in ((1557, 0.80), (1617, 0.79), (1491, 0.81), (1422, 0.82)):
        line, soft = [0.0] * delay, 0.0
        for i, s in enumerate(dry):
            back = line[i % delay]
            soft += 0.35 * (back - soft)  # the echo gets darker as it fades
            line[i % delay] = s + soft * keep
            total[i] += back / 4
    for delay in (225, 556):
        line = [0.0] * delay
        for i, s in enumerate(total):
            back = line[i % delay]
            line[i % delay] = s + back * 0.5
            total[i] = back - s * 0.5
    end = len(dry)
    return [(d + wet * t) * min(1, (end - i) / samples(0.15)) for i, (d, t) in enumerate(zip(dry, total))]


def chord(seconds, notes, fade, harmonics):
    """Several notes at once, each doubled slightly out of tune for warmth."""
    return mix(*[(tone(seconds, f * d, fade, harmonics), 0.5, 0.004 * i) for i, f in enumerate(notes) for d in (0.998, 1.002)])


WARM = ((1, 1.0), (2, 0.22), (3, 0.06))
GLASS = ((1, 1.0), (2.76, 0.3), (5.4, 0.1))
BRASS = ((1, 1.0), (2, 0.7), (3, 0.5), (4, 0.3), (5, 0.16), (6, 0.08))


def blow_classic():
    """A velvet thump with a warm chord."""
    puff = shape(filtered_noise(0.16, "low", lambda t: 900 - 500 * t, 0.8, 21), swell(0.1))
    return room(mix((sweep(0.3, 210, 62, 26, 13), 1.0, 0), (chord(0.6, (220, 330, 440), 9, WARM), 0.55, 0.008), (tone(0.6, 1320, 11, GLASS), 0.09, 0.02), (puff, 0.16, 0)), 0.5, 0.45)


def blow_long_pipe():
    """A quick, crisp shot with a glassy ring."""
    snap = shape(filtered_noise(0.05, "band", lambda t: 2600, 0.8, 22), lambda t: (1 - t) ** 3)
    return room(mix((sweep(0.16, 1250, 170, 42, 20), 1.0, 0), (chord(0.7, (880, 1319), 8, GLASS), 0.34, 0.012), (sweep(0.18, 150, 75, 25, 20), 0.6, 0), (snap, 0.2, 0)), 0.45, 0.5)


def blow_wide_horn():
    """A deep, proud horn."""
    horn = shape(chord(0.6, (110, 165, 220), 2.0, BRASS), lambda t: min(1, t / 0.05) * (1 - t) ** 1.6)
    puff = shape(filtered_noise(0.25, "low", lambda t: 600 - 300 * t, 0.8, 23), swell(0.15))
    return room(mix((horn, 1.0, 0), (sweep(0.45, 130, 48, 16, 8), 0.95, 0), (puff, 0.18, 0)), 0.5, 0.5)


def recharged():
    return mix((tone(0.25, 880, 16, BELL), 0.7, 0), (tone(0.35, 1318, 13, BELL), 1.0, 0.07))


def snowman_rise():
    rumble = filtered_noise(1.3, "low", lambda t: 160 + 260 * t, 0.6, 2)
    return mix((shape(rumble, swell(0.45)), 1.0, 0), (shape(crackle(1.3, 170, 3, 500, 2200), swell(0.5)), 0.5, 0))


def snowman_burst():
    poof = filtered_noise(0.5, "low", lambda t: 2600 * (1 - t) ** 2 + 180, 0.7, 4)
    return mix((shape(poof, lambda t: (1 - t) ** 3), 1.0, 0), (crackle(0.6, 80, 5, 700, 2800, 2.2), 0.45, 0.02), (tone(0.2, 85, 20), 0.6, 0))


def snow_step():
    press = filtered_noise(0.17, "band", lambda t: 1500 - 700 * t, 0.9, 6)
    return mix((shape(press, swell(0.25)), 1.0, 0), (crackle(0.17, 28, 7, 900, 3200), 0.6, 0))


def freeze():
    ice = crackle(1.5, 210, 8, 2200, 7500, 1.7)
    chill = filtered_noise(1.6, "band", lambda t: 5200 - 4200 * t, 0.35, 9)
    notes = [(tone(1.1, f, 4, BELL), 0.42, 0.1 * i) for i, f in enumerate((1760, 1480, 1245, 988, 740))]
    return mix((ice, 0.8, 0), (shape(chill, swell(0.1)), 0.5, 0), *notes)


def ultimate_ready():
    return mix(*[(tone(0.9, f, 5, BELL), 0.8, 0.1 * i) for i, f in enumerate((523, 659, 784, 1047, 1319))])


def ultimate_blow():
    storm = filtered_noise(2.3, "band", lambda t: 180 + 2300 * math.sin(math.pi * t) ** 2, 0.6, 10)
    boom = []
    turn = 0.0
    for i in range(samples(1.2)):
        t = i / RATE
        turn += TAU * (38 + 90 * math.exp(-t * 7)) / RATE
        boom.append(math.sin(turn) * math.exp(-t * 3.2) * min(1, t / 0.005))
    return mix((shape(storm, swell(0.3)), 1.0, 0), (boom, 1.0, 0))


def level_cleared():
    tune = ((523, 0), (659, 0.14), (784, 0.28), (1047, 0.46))
    chord = [(tone(1.5, f, 3, BELL), 0.5, 0.46) for f in (523, 659, 784)]
    return mix(*[(tone(0.9, f, 5, BELL), 0.8, at) for f, at in tune], *chord)


def wind():
    """Ambient wind. The end is blended into the start, so it loops without a gap."""
    length, blend = 10.0, 1.5
    air = filtered_noise(length + blend, "band", lambda t: 420 + 170 * math.sin(TAU * 2 * t) + 90 * math.sin(TAU * 5 * t + 1), 0.45, 11)
    air = [s * (0.7 + 0.3 * math.sin(TAU * 0.2 * i / RATE)) for i, s in enumerate(air)]
    n, b = samples(length), samples(blend)
    for i in range(b):
        part = i / b
        air[i] = air[i] * math.sqrt(part) + air[n + i] * math.sqrt(1 - part)
    return air[:n]


SOUNDS = [blow_classic, blow_long_pipe, blow_wide_horn, recharged, snowman_rise, snowman_burst, snow_step, freeze, ultimate_ready, ultimate_blow, level_cleared, wind]


def save(index):
    make = SOUNDS[index]
    sound = make()
    top = max(map(abs, sound))
    fade = samples(0.01)
    if make is not wind:
        for i in range(fade):
            sound[-1 - i] *= i / fade
    data = b"".join(struct.pack("<h", int(s / top * 0.85 * 32767)) for s in sound)
    with wave.open(f"sounds/{make.__name__}.wav", "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(data)
    return f"{make.__name__}: {len(sound) / RATE:.2f} s"


if __name__ == "__main__":
    with ProcessPoolExecutor(4) as pool:
        print("\n".join(pool.map(save, range(len(SOUNDS)))))
