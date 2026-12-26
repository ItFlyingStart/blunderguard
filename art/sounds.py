"""Makes every sound of the app: effects, the sound of each place, and music.

Nothing is recorded or taken from elsewhere; it is all calculated here. Needs
numpy, which comes with Blender, and ffmpeg:

    blender -b --factory-startup -P art/sounds.py -- effects|places|music [name ...]
"""

import math
import os
import subprocess
import sys

import numpy as np

RATE = 44100
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "sounds")


def seconds(length):
    return np.arange(int(length * RATE)) / RATE


def shaped(noise, gain):
    """Noise whose spectrum follows gain(frequency). It repeats without a seam."""
    spectrum = np.fft.rfft(noise)
    return np.fft.irfft(spectrum * gain(np.fft.rfftfreq(len(noise), 1 / RATE)), len(noise))


def band(low, high, soft=.35):
    """Lets the frequencies between low and high through, with soft edges."""
    def gain(f):
        f = np.log2(np.maximum(f, 1))
        a = 1 / (1 + np.exp(-(f - math.log2(low)) / soft * 4))
        return a / (1 + np.exp((f - math.log2(high)) / soft * 4))
    return gain


def level(sound, peak):
    return sound * peak / max(1e-9, np.abs(sound).max())


# --- Instruments. Each gives one note of a pitch in Hz and a length in seconds. ---

def _partials(t, pitch, parts):
    """Adds up overtones, each a (multiple, strength, decay)."""
    out = np.zeros_like(t)
    for multiple, strength, decay in parts:
        if pitch * multiple < 15000:
            out += strength * np.exp(-t * decay) * np.sin(2 * np.pi * pitch * multiple * t)
    return out


def _swell(t, length, rise, fall):
    return np.clip(t / rise, 0, 1) ** 1.5 * np.clip((length + fall - t) / fall, 0, 1) ** 1.5


def piano(pitch, length):
    t = seconds(length + 1.6)
    lower = (pitch / 260) ** .5
    parts = [(n * math.sqrt(1 + .0004 * n * n), 1 / n ** 1.7, (.9 + .45 * n) * lower) for n in range(1, 11)]
    return _partials(t, pitch, parts) * np.clip(t / .006, 0, 1) * np.clip((length + 1.6 - t) / 1.4, 0, 1)


def pluck(pitch, length):
    """A plucked string, brighter than a piano and quicker to fade."""
    t = seconds(max(length, .5) + 1.0)
    bend = pitch * (1 + .006 * np.exp(-t * 18))
    phase = 2 * np.pi * np.cumsum(bend) / RATE
    out = np.zeros_like(t)
    for n in range(1, 14):
        if pitch * n < 14000:
            out += abs(math.sin(n * .7)) / n ** .9 * np.exp(-t * (1.6 + .9 * n)) * np.sin(n * phase)
    return out * np.clip(t / .003, 0, 1) * np.clip((t[-1] - t) / .4, 0, 1)


def marimba(pitch, length):
    t = seconds(1.1)
    return _partials(t, pitch, [(1, 1, 5), (3.93, .3, 14), (9.2, .1, 30)]) * np.clip(t / .003, 0, 1) * np.clip((1.1 - t) / .3, 0, 1)


def bell(pitch, length):
    t = seconds(3)
    return _partials(t, pitch, [(1, 1, 1.4), (2.0, .5, 2), (2.76, .35, 2.8), (5.4, .15, 5)]) * np.clip(t / .004, 0, 1) * np.clip((3 - t) / .5, 0, 1)


def flute(pitch, length):
    t = seconds(length + .35)
    wave = 1 + .005 * np.sin(2 * np.pi * 4.8 * t) * np.clip((t - .25) / .5, 0, 1) - .03 * np.exp(-t * 16)
    phase = 2 * np.pi * np.cumsum(pitch * wave) / RATE
    out = np.sin(phase) + .28 * np.sin(2 * phase) + .1 * np.sin(3 * phase)
    breath = shaped(_random.standard_normal(len(t)), band(pitch * .9, pitch * 3))
    return (out + level(breath, .1)) * _swell(t, length, .09, .35)


def reed(pitch, length):
    """A clarinet-like tone, with the odd overtones."""
    t = seconds(length + .2)
    phase = 2 * np.pi * pitch * t + .02 * np.sin(2 * np.pi * 5 * t)
    return sum(np.sin(n * phase) / n ** 1.5 for n in (1, 3, 5, 7)) * _swell(t, length, .06, .2)


def _saws(t, pitch, detune, brightness):
    out = np.zeros_like(t)
    for k, d in enumerate(detune):
        for n in range(1, 24):
            f = pitch * d * n
            if f < 9000:
                out += np.sin(2 * np.pi * f * t + k * 1.7 + n) / n / (1 + (f / brightness) ** 2)
    return out / len(detune)


def strings(pitch, length):
    t = seconds(length + .9)
    return _saws(t, pitch, (.9965, 1, 1.004), 1500) * _swell(t, length, .45, .9)


def brass(pitch, length):
    t = seconds(length + .4)
    return _saws(t, pitch, (.999, 1.001), 1100 + 300 * math.sin(pitch)) * _swell(t, length, .12, .4)


def pad(pitch, length):
    t = seconds(length + 1.6)
    out = sum(np.sin(2 * np.pi * pitch * d * t + k) for k, d in enumerate((.997, 1, 1.0035, 2.001))) / 4
    return out * _swell(t, length, 1.1, 1.6)


def synth(pitch, length):
    t = seconds(length + .5)
    out = _saws(t, pitch, (.997, 1.003), 700)
    return out * np.clip(t / .01, 0, 1) * np.exp(-t * 2.2) * np.clip((length + .5 - t) / .4, 0, 1)


def bass(pitch, length):
    t = seconds(length + .2)
    return (np.sin(2 * np.pi * pitch * t) + .35 * np.sin(4 * np.pi * pitch * t)) * np.exp(-t * .8) * np.clip(t / .015, 0, 1) * np.clip((length + .2 - t) / .2, 0, 1)


def drum(pitch=70, length=.6):
    t = seconds(length)
    phase = 2 * np.pi * np.cumsum(pitch * (1 + .9 * np.exp(-t * 32))) / RATE
    skin = shaped(_random.standard_normal(len(t)), band(200, 1200)) * np.exp(-t * 60)
    return (np.sin(phase) * np.exp(-t * 7) + level(skin, .25)) * np.clip((length - t) / .05, 0, 1)


def shaker(length=.09, low=4500, high=11000):
    t = seconds(length)
    return level(shaped(_random.standard_normal(len(t)), band(low, high)), 1) * np.sin(np.pi * t / length) ** 2


# --- Effects ---

def knock(pitch, length, body, click=.4):
    """Wood on wood."""
    t = seconds(length)
    out = _partials(t, pitch, [(1, 1, body), (2.7, .45, body * 1.7), (5.1, .2, body * 2.6)])
    tap = shaped(_random.standard_normal(len(t)), band(1200, 7000)) * np.exp(-t * 170)
    return (out + level(tap, click)) * np.clip(t / .0015, 0, 1) * np.clip((length - t) / .03, 0, 1)


def mix(length, *parts):
    """Each part is (start, volume, sound)."""
    out = np.zeros(int(length * RATE))
    for start, volume, sound in parts:
        i = int(start * RATE)
        piece = sound[:max(0, len(out) - i)]
        out[i:i + len(piece)] += piece * volume
    return out


def whoosh(length, low, high):
    t = seconds(length)
    air = shaped(_random.standard_normal(len(t)), band(low, high))
    return level(air, 1) * np.sin(np.pi * t / length) ** 2


def note(name):
    """The pitch of a note number, where 60 is middle C."""
    return 440 * 2 ** ((name - 69) / 12)


def tune(sound, notes, step, tail):
    return mix(step * len(notes) + tail, *((i * step, .7, sound(note(n), step)) for i, n in enumerate(notes)))


EFFECTS = {
    "select": lambda: level(knock(1250, .09, 60, .2), .3),
    "move": lambda: level(knock(420, .2, 34), .6),
    "heavy": lambda: level(mix(.35, (0, 1, knock(230, .32, 20)), (0, .5, drum(80, .3))), .7),
    "capture": lambda: level(mix(.45, (0, .3, whoosh(.16, 700, 4000)), (.1, 1, knock(300, .3, 24, .7)), (.15, .6, knock(520, .2, 34)), (.1, .5, drum(90, .3))), .8),
    "check": lambda: level(mix(.9, (0, 1, knock(420, .2, 34)), (.05, .6, bell(note(81), .3) * np.exp(-seconds(3) * 4)), (.17, .6, bell(note(84), .3) * np.exp(-seconds(3) * 4))), .65),
    "castle": lambda: level(mix(.5, (0, 1, knock(420, .2, 34)), (.17, 1, knock(290, .3, 24))), .65),
    "promote": lambda: level(tune(bell, (72, 76, 79, 84), .09, .9) * np.clip(5 - seconds(1.26) * 4, 0, 1), .6),
    "mate": lambda: level(mix(2.2, (0, .9, drum(62, .9)), *((.05 + i * .13, .5, brass(note(n), .5 if i < 3 else 1.1)) for i, n in enumerate((60, 64, 67, 72))), (.44, .35, brass(note(64), 1.1)), (.44, .35, brass(note(67), 1.1))), .7),
    "draw": lambda: level(mix(1.6, *((i * .22, .6, piano(note(n), .5)) for i, n in enumerate((67, 65, 64)))) * np.clip(4 - seconds(1.6) * 2.5, 0, 1), .55),
    "wrong": lambda: level(mix(.4, (0, 1, marimba(note(52), .1)), (.11, 1, marimba(note(48), .1))), .55),
}


# --- The sound of each place: a loop without a seam ---

LOOP = 20


def loop_noise(low, high, soft=.35):
    return level(shaped(_random.standard_normal(LOOP * RATE), band(low, high, soft)), 1)


def slow(*waves):
    """A value from 0 to 1 that changes slowly and ends where it starts."""
    t = seconds(LOOP)
    out = sum(size * np.sin(2 * np.pi * (turns * t / LOOP + shift)) for turns, size, shift in waves)
    return .5 + .5 * out / sum(size for _, size, _ in waves)


def around(out, start, sound, volume):
    """Adds a sound that may run past the end, into the start of the loop."""
    at = (int(start * RATE) + np.arange(len(sound))) % len(out)
    np.add.at(out, at, sound * volume)


def chirp(start, end, length, wobble=0, speed=30):
    t = seconds(length)
    pitch = start + (end - start) * t / length + wobble * np.sin(2 * np.pi * speed * t)
    return np.sin(2 * np.pi * np.cumsum(pitch) / RATE) * np.sin(np.pi * t / length) ** 1.5


def bird(kind):
    if kind == 0:
        return np.concatenate([chirp(3200, 4300, .07), np.zeros(1800), chirp(4400, 3500, .09), np.zeros(1500), chirp(3300, 4600, .06)])
    if kind == 1:
        return np.concatenate([np.concatenate([chirp(2600, 2350, .12, 60), np.zeros(3000)]) for _ in range(3)])
    if kind == 2:
        return chirp(3800, 3000, .35, 350, 24)
    return np.concatenate([chirp(1900, 2100, .18), np.zeros(4000), chirp(1650, 1500, .3)])


def drop(pitch):
    return chirp(pitch, pitch * 1.8, .06) * np.exp(-seconds(.06) * 20)


def scattered(count):
    """Times spread over the loop, but never at regular distances."""
    return (np.arange(count) + _random.uniform(.1, .9, count)) * LOOP / count


def birds(out, count, kinds, volume):
    for start in scattered(count):
        around(out, start, bird(int(_random.choice(kinds))), volume * _random.uniform(.3, 1))


def spring():
    out = loop_noise(180, 900) * (.15 + .15 * slow((1, 1, 0), (3, .5, .3)))
    birds(out, 13, (0, 1, 2), .16)
    return out


def summer():
    out = loop_noise(150, 700) * (.12 + .12 * slow((1, 1, .2), (2, .5, .6)))
    t = seconds(LOOP)
    out += .035 * np.sin(2 * np.pi * 4300 * t) * np.clip(np.sin(2 * np.pi * 14 * t), 0, 1) ** 2 * np.clip(np.sin(2 * np.pi * .5 * t) * 4, 0, 1)
    birds(out, 6, (0, 3), .13)
    return out


def autumn():
    out = loop_noise(140, 1100) * (.12 + .4 * slow((1, 1, 0), (2, .7, .4), (5, .3, .1)) ** 2)
    out += loop_noise(2500, 7500) * .12 * slow((3, 1, .7), (7, .6, .2)) ** 3
    birds(out, 3, (3,), .1)
    return out


def winter():
    gusts = slow((1, 1, .1), (2, .8, .5), (5, .3, .8))
    return loop_noise(120, 480) * (.12 + .35 * gusts ** 2) + loop_noise(700, 1000, .12) * .25 * gusts ** 3


def desert():
    out = loop_noise(80, 380) * (.18 + .25 * slow((1, 1, .3), (3, .5, 0)) ** 2)
    return out + loop_noise(3500, 9000) * .05 * slow((2, 1, .4), (5, .8, .9)) ** 3


def jungle():
    t = seconds(LOOP)
    out = loop_noise(300, 1500) * .07
    out += loop_noise(4800, 6500, .15) * .11 * (.5 + .5 * np.sin(2 * np.pi * 22 * t)) * (.4 + .6 * slow((3, 1, 0), (4, 1, .3)))
    birds(out, 11, (1, 2, 3), .16)
    for start in scattered(9):
        around(out, start, drop(_random.uniform(600, 1100)), .16)
    return out


def volcano():
    out = loop_noise(28, 130) * (.5 + .4 * slow((1, 1, 0), (3, .6, .2)))
    for start in scattered(70):
        length = _random.uniform(.01, .04)
        around(out, start, shaker(length, 700, 5000), _random.uniform(.02, .12))
    for start in scattered(6):
        around(out, start, chirp(70, 130, .25), .3)
    return out


def sky():
    out = loop_noise(250, 1400) * (.09 + .2 * slow((1, 1, .4), (2, .6, .1)) ** 1.5)
    for start in scattered(7):
        around(out, start, bell(note(int(_random.choice((81, 84, 86, 88, 91)))), 1), .035)
    return out


def ocean():
    waves = slow((3, 1, 0), (1, .25, .3)) ** 2.2
    later = slow((3, 1, -.09), (1, .25, .24)) ** 3
    return loop_noise(70, 500) * (.12 + .5 * waves) + loop_noise(900, 6000) * .28 * later


def zen():
    out = loop_noise(500, 2600) * (.09 + .04 * slow((5, 1, 0), (11, .6, .3)))
    for start in scattered(60):
        around(out, start, drop(_random.uniform(450, 1300)), _random.uniform(.01, .05))
    around(out, 6.5, knock(330, .5, 16, .15), .22)
    birds(out, 3, (1,), .06)
    return out


PLACES = {f.__name__: f for f in (spring, summer, autumn, winter, desert, jungle, volcano, sky, ocean, zen)}


# --- Music ---

MAJOR, MINOR = (0, 2, 4, 5, 7, 9, 11), (0, 2, 3, 5, 7, 8, 10)
DORIAN, LYDIAN = (0, 2, 3, 5, 7, 9, 10), (0, 2, 4, 6, 7, 9, 11)
FIVE, FIVE_MINOR, HIJAZ = (0, 2, 4, 7, 9), (0, 3, 5, 7, 10), (0, 1, 4, 5, 7, 8, 10)

# Each track: seed, key, scale, the scale of the tune, beats per minute, beats
# in a bar, the chord of each bar, and what plays the tune, the chords, the
# figure under it and the beat.
MUSIC = {
    "quiet1": (3, 60, MAJOR, FIVE, 66, 4, "1645", piano, pad, piano, None),
    "quiet2": (11, 57, MINOR, FIVE_MINOR, 60, 3, "1637", piano, pad, piano, None),
    "zen1": (5, 62, MAJOR, FIVE, 56, 4, "1516", pluck, pad, None, None),
    "zen2": (8, 55, MAJOR, FIVE, 52, 4, "1415", flute, pad, pluck, None),
    "nordic1": (13, 50, MINOR, MINOR, 64, 4, "1674", strings, strings, None, "low"),
    "nordic2": (21, 52, DORIAN, DORIAN, 72, 3, "1743", flute, strings, pluck, "low"),
    "olympus1": (4, 60, MAJOR, MAJOR, 84, 4, "1564", brass, strings, strings, "march"),
    "olympus2": (17, 58, LYDIAN, MAJOR, 76, 4, "1261", brass, strings, pluck, "march"),
    "desert1": (6, 50, HIJAZ, HIJAZ, 80, 4, "1121", pluck, pad, pluck, "hand"),
    "desert2": (19, 52, HIJAZ, HIJAZ, 72, 4, "1171", reed, pad, pluck, "hand"),
    "jungle1": (7, 57, DORIAN, FIVE_MINOR, 88, 4, "1414", marimba, pad, marimba, "shake"),
    "jungle2": (23, 60, MAJOR, FIVE, 80, 4, "1451", marimba, pad, marimba, "shake"),
    "future1": (9, 57, MINOR, FIVE_MINOR, 88, 4, "1637", synth, pad, synth, "pulse"),
    "future2": (15, 53, DORIAN, FIVE_MINOR, 80, 4, "1743", bell, pad, synth, "pulse"),
    "animals1": (10, 60, MAJOR, MAJOR, 92, 3, "1451", reed, strings, pluck, "shake"),
    "animals2": (27, 55, LYDIAN, FIVE, 84, 4, "1215", flute, strings, marimba, "shake"),
}


def degree(scale, step):
    """How many semitones a step of a scale is above its key."""
    octave, step = divmod(step, len(scale))
    return 12 * octave + scale[step]


def tune_for(chords, scale, melodic, beats):
    """A tune in two-bar phrases, A A' B A, that ends at home.

    Gives (beat, length, semitones above the key).
    """
    def rhythm():
        out = []
        left = beats * 2
        while left > 0:
            choices = [c for c in (1, 1, 1.5, 2, .5) if c <= left] or [left]
            length = float(_random.choice(choices))
            if length in (1.5, .5) and left - length >= 2 - length % 1 * 2:
                out += [length, 2 - length]
                left -= 2
            else:
                out.append(length)
                left -= length
        return out

    def nearest(target, chord):
        """The step of the tune's scale closest to a note of the chord."""
        tones = {degree(scale, chord + k) % 12 for k in (0, 2, 4)}
        fits = [s for s in range(-2, len(melodic) * 2 + 1) if degree(melodic, s) % 12 in tones]
        return min(fits or [target], key=lambda s: (abs(s - target), s))

    phrases = {}
    for name in "AB":
        lengths = rhythm()
        moves = [int(_random.choice((-2, -1, -1, 1, 1, 2, 0))) for _ in lengths]
        phrases[name] = lengths, moves, len(melodic) // 2 + (2 if name == "B" else 0)
    notes = []
    form = "AABA"
    for part in range(len(chords) // 2):
        lengths, moves, step = phrases[form[part % 4]]
        beat = part * beats * 2
        for i, (length, change) in enumerate(zip(lengths, moves)):
            chord = chords[int(beat // beats)]
            step = max(-1, min(len(melodic) * 2 - 2, step + change))
            if beat % beats == 0 or length >= 2:
                step = nearest(step, chord)
            if part % 4 == 3 and i == len(lengths) - 1:
                step = 0 if step < len(melodic) * .6 else len(melodic)
            notes.append((beat, length, degree(melodic, step)))
            beat += length
    return notes


def room(sound, wet, length=2.2):
    """A little echo, different on the left and the right."""
    t = seconds(length)
    size = len(sound) + len(t)
    out = []
    for _ in range(2):
        echo = shaped(_random.standard_normal(len(t)), band(150, 5000)) * np.exp(-t * 3.2) * np.clip(t / .012, 0, 1)
        echo /= math.sqrt((echo ** 2).sum())
        out.append(np.fft.irfft(np.fft.rfft(sound, size) * np.fft.rfft(echo, size), size)[:len(sound)])
    return np.stack([sound + wet * out[0], sound + wet * out[1]])


def track(seed, key, scale, melodic, speed, beats, pattern, lead, chord_sound, figure, beat_kind):
    beat = 60 / speed
    bars = 4 * round(64 / (beat * beats * 4))
    chords = [int(pattern[i % len(pattern)]) - 1 for i in range(bars)]
    chords[-1] = 0
    total = bars * beats * beat + 3
    parts = {name: np.zeros(int(total * RATE)) for name in ("lead", "chords", "figure", "bass", "beat")}

    def add(part, start, sound, volume):
        i = int((start * beat + _random.uniform(0, .008)) * RATE)
        piece = sound[:max(0, len(parts[part]) - i)]
        parts[part][i:i + len(piece)] += piece * volume

    intro, last = 2 if bars > 12 else 1, bars - 1
    for bar, chord in enumerate(chords):
        at = bar * beats
        tones = [key + degree(scale, chord + k) for k in (0, 2, 4)]
        for tone in tones:
            while tone > key + 9:
                tone -= 12
            add("chords", at, chord_sound(note(tone), beats * beat * (.98 if bar < last else 1.2)), 1)
        add("bass", at, bass(note(key - 24 + degree(scale, chord) % 12), beats * beat * .9), 1)
        if figure and bar < last and bar >= intro // 2:
            order = (0, 2, 1, 2) if beats == 4 else (0, 1, 2)
            for i in range(beats * (2 if speed > 70 and beats == 4 else 1)):
                step = i / (2 if speed > 70 and beats == 4 else 1)
                tone = tones[order[i % len(order)]]
                add("figure", at + step, figure(note(tone + (12 if i % 4 == 3 else 0)), beat * .6), .8 if i % 2 else 1)
        if beat_kind and intro <= bar < last:
            for i in range(beats * 2):
                strong = i == 0
                if beat_kind == "low" and i in (0, beats):
                    add("beat", at + i / 2, drum(56, .8), 1 if strong else .5)
                elif beat_kind == "march" and i % 2 == 0:
                    add("beat", at + i / 2, drum(74, .5), 1 if strong else .4)
                elif beat_kind == "hand" and i in (0, 3, 4, 6):
                    add("beat", at + i / 2, drum(95 if strong or i == 4 else 170, .3), .9 if strong else .5)
                elif beat_kind == "shake":
                    add("beat", at + i / 2, shaker(), .35 if i % 2 else .18)
                    if strong:
                        add("beat", at, drum(80, .4), .7)
                elif beat_kind == "pulse":
                    if i % 2 == 0:
                        add("beat", at + i / 2, drum(52, .3), .7)
                    else:
                        add("beat", at + i / 2, shaker(.04, 6500, 12000), .14)
    for start, length, semitones in tune_for(chords[intro:], scale, melodic, beats):
        high = 12 if key < 56 and lead in (pluck, flute, piano, bell, reed) else 0
        volume = _random.uniform(.8, 1) * (1 if start % beats == 0 else .85)
        add("lead", start + intro * beats, lead(note(key + high + semitones), length * beat * .95), volume)
    loud = {"lead": .5, "chords": .2, "figure": .14, "bass": .22, "beat": .2}
    dry = sum(level(sound, loud[name]) for name, sound in parts.items() if np.abs(sound).max() > 0)
    out = room(dry, .4)
    out *= np.clip((total - seconds(total)[:out.shape[1]]) / 3, 0, 1)
    return out


def write(folder, name, sound, volume, *codec):
    """Saves a sound. Its loudness is the same as that of its neighbours."""
    if volume:
        sound = sound * volume / math.sqrt((sound ** 2).mean())
        # Rounds off the few peaks that would be too loud.
        sound = np.where(np.abs(sound) > .6, np.sign(sound) * (.6 + .35 * np.tanh((np.abs(sound) - .6) / .35)), sound)
    sound = np.atleast_2d(sound)
    os.makedirs(os.path.join(OUT, folder), exist_ok=True)
    path = os.path.join(OUT, folder, f"{name}.ogg")
    data = (np.clip(sound.T, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "s16le", "-ar", str(RATE), "-ac", str(len(sound)), "-i", "-",
                    "-map_metadata", "-1", "-fflags", "+bitexact", *codec, path], input=data, check=True)
    print(f"SOUND {folder}/{name} {sound.shape[1] / RATE:.1f} s {os.path.getsize(path) // 1024} KB "
          f"peak {np.abs(sound).max():.2f} rms {math.sqrt((sound ** 2).mean()):.3f}", flush=True)


if __name__ == "__main__":
    group, *names = sys.argv[sys.argv.index("--") + 1:]
    for name in names or {"effects": EFFECTS, "places": PLACES, "music": MUSIC}[group]:
        if group == "music":
            _random = np.random.default_rng(MUSIC[name][0])
            write(group, name, track(*MUSIC[name]), .11, "-c:a", "libopus", "-b:a", "32k")
        elif group == "places":
            _random = np.random.default_rng(1)
            write(group, name, PLACES[name](), .07, "-c:a", "libvorbis", "-q:a", "1")
        else:
            _random = np.random.default_rng(1)
            write(group, name, EFFECTS[name](), None, "-c:a", "libvorbis", "-q:a", "3")
