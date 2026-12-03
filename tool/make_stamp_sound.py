"""Makes assets/sounds/stamp_thud.wav: a rubber stamp pressed onto a
passport page on a desk. A soft low thump (the desk), a short papery
slap on top (the rubber on paper), no ring. Run from the repo root:

    py -I tool/make_stamp_sound.py
"""
import math
import random
import struct
import wave

RATE = 44100
LENGTH = 0.26
random.seed(11)

samples = []
low = 0.0
band = 0.0
phase = 0.0
for i in range(int(RATE * LENGTH)):
    t = i / RATE
    # The desk: a sine falling from 110 to 55 Hz, gone in ~120 ms.
    freq = 55 + 55 * math.exp(-t * 38)
    phase += 2 * math.pi * freq / RATE
    thump = math.sin(phase) * math.exp(-t * 24) * min(1.0, t * 900)
    # The rubber on paper: noise through a low-pass, a 25 ms slap.
    noise = random.uniform(-1, 1)
    low += 0.22 * (noise - low)
    band += 0.06 * (low - band)
    slap = (low - band) * math.exp(-t * 95) * min(1.0, t * 2500)
    # A second, softer contact as the stamp rocks flat.
    t2 = t - 0.034
    rock = 0.0
    if t2 > 0:
        rock = math.sin(2 * math.pi * 78 * t2) * math.exp(-t2 * 42) * 0.28
    samples.append(0.78 * thump + 0.9 * slap + rock)

peak = max(abs(s) for s in samples)
with wave.open('assets/sounds/stamp_thud.wav', 'wb') as out:
    out.setnchannels(1)
    out.setsampwidth(2)
    out.setframerate(RATE)
    out.writeframes(
        b''.join(struct.pack('<h', int(s / peak * 0.82 * 32767)) for s in samples)
    )
print('assets/sounds/stamp_thud.wav', len(samples), 'samples')
