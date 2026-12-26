#!/usr/bin/env python3
"""Makes dithershell's sounds: short square-wave blips, 8-bit, quiet.
    python3 make.py     writes the .wav files next to this script
"""
import math
import os
import struct
import wave

RATE = 22050
HERE = os.path.dirname(os.path.abspath(__file__))


def tone(freq, ms, vol=0.5, duty=0.5):
    n = int(RATE * ms / 1000)
    out = []
    for i in range(n):
        t = i / RATE
        phase = (t * freq) % 1.0
        v = 1.0 if phase < duty else -1.0
        # a quick attack and a fall, so it clicks less
        env = min(1.0, i / (RATE * 0.002)) * (1 - i / n) ** 1.5
        out.append(v * vol * env)
    return out


def rest(ms):
    return [0.0] * int(RATE * ms / 1000)


def write(name, samples):
    with wave.open(os.path.join(HERE, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(1)
        w.setframerate(RATE)
        w.writeframes(bytes(int(128 + 100 * max(-1.0, min(1.0, s))) for s in samples))


C5, E5, G5, C6, E6, G6 = 523.25, 659.25, 783.99, 1046.5, 1318.5, 1568.0
write("tick", tone(1760, 22, 0.35, 0.25))                       # volume
write("notify", tone(C6, 55) + rest(10) + tone(G6, 80))         # a notification
write("lock", tone(G5, 60) + rest(8) + tone(C5, 90))            # locking: down
write("unlock", tone(C5, 50) + rest(8) + tone(G5, 50) + rest(8) + tone(C6, 80))
write("plug", tone(E5, 45) + rest(6) + tone(G5, 45) + rest(6) + tone(E6, 90))   # charging
write("low", tone(G5, 90, 0.45, 0.3) + rest(60) + tone(E5, 140, 0.45, 0.3))     # battery saver on
