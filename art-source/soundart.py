#!/usr/bin/env python3
"""Generate original Shadetree tool sound effects (stdlib only, deterministic).

Writes to the current directory:
    stg_turn.wav   - metal ratchet, 0.15 s
    stg_click.wav  - small cap click, 0.10 s
    stg_door.wav   - roller garage door operating, 0.90 s
All files: 44100 Hz, mono, PCM16.
"""
import math
import random
import struct
import wave

SR = 44100
TAU = 2.0 * math.pi


# ---------------------------------------------------------------- helpers

def n_samples(dur):
    return int(round(dur * SR))


def silence(dur):
    return [0.0] * n_samples(dur)


def add_mode(buf, start, freq, amp, decay, attack=0.0002):
    """Add an exponentially damped sine (one modal resonance) at time start."""
    i0 = n_samples(start)
    length = min(len(buf) - i0, n_samples(decay * 7.0))
    w = TAU * freq / SR
    att = max(1, n_samples(attack))
    k = math.exp(-1.0 / (decay * SR))
    env = amp
    for n in range(max(0, length)):
        a = env * (n / att if n < att else 1.0)
        buf[i0 + n] += a * math.sin(w * n)
        env *= k


def add_noise_burst(buf, start, dur, amp, rng, decay=None):
    """Add a short decaying white-noise burst (excitation transient)."""
    i0 = n_samples(start)
    length = min(len(buf) - i0, n_samples(dur))
    decay = decay or dur / 3.0
    k = math.exp(-1.0 / (decay * SR))
    env = amp
    for n in range(max(0, length)):
        buf[i0 + n] += env * rng.uniform(-1.0, 1.0)
        env *= k


def bandpass(x, freq, q):
    """RBJ biquad band-pass (constant 0 dB peak gain)."""
    w0 = TAU * freq / SR
    alpha = math.sin(w0) / (2.0 * q)
    a0 = 1.0 + alpha
    b0, b2 = alpha / a0, -alpha / a0
    a1, a2 = -2.0 * math.cos(w0) / a0, (1.0 - alpha) / a0
    y = [0.0] * len(x)
    x1 = x2 = y1 = y2 = 0.0
    for i, v in enumerate(x):
        out = b0 * v + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1 = x1, v
        y2, y1 = y1, out
        y[i] = out
    return y


def lowpass(x, cutoff):
    a = 1.0 - math.exp(-TAU * cutoff / SR)
    y, s = [0.0] * len(x), 0.0
    for i, v in enumerate(x):
        s += a * (v - s)
        y[i] = s
    return y


def highpass(x, cutoff):
    rc = 1.0 / (TAU * cutoff)
    a = rc / (rc + 1.0 / SR)
    y = [0.0] * len(x)
    px = py = 0.0
    for i, v in enumerate(x):
        py = a * (py + v - px)
        px = v
        y[i] = py
    return y


def mix(*layers):
    out = [0.0] * max(len(l) for l in layers)
    for layer in layers:
        for i, v in enumerate(layer):
            out[i] += v
    return out


def scale(x, g):
    return [v * g for v in x]


def finish(x, peak=0.89, fade_in=0.0003, fade_out=0.006):
    """Remove DC, gently saturate, normalize, and fade the edges."""
    x = highpass(x, 25.0)
    m = max(abs(v) for v in x) or 1.0
    x = [math.tanh(1.3 * v / m) for v in x]
    m = max(abs(v) for v in x) or 1.0
    x = [peak * v / m for v in x]
    fi, fo = max(1, n_samples(fade_in)), max(1, n_samples(fade_out))
    for i in range(min(fi, len(x))):
        x[i] *= i / fi
    for i in range(min(fo, len(x))):
        x[len(x) - 1 - i] *= i / fo
    return x


def write_wav(name, x):
    frames = struct.pack(
        "<%dh" % len(x),
        *(max(-32767, min(32767, int(round(v * 32767.0)))) for v in x),
    )
    with wave.open(name, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(frames)


# ---------------------------------------------------------------- sounds

def make_turn():
    """Metal ratchet: a run of pawl ticks over a chrome-vanadium body."""
    rng = random.Random(0x5EED_0353)
    dur = 0.15
    ring = silence(dur)
    grit = silence(dur)
    body = silence(dur)

    metal = [(2870.0, 1.00, 0.0110),
             (4130.0, 0.70, 0.0085),
             (5560.0, 0.48, 0.0065),
             (7340.0, 0.30, 0.0045),
             (9120.0, 0.18, 0.0030)]
    ticks = [0.004, 0.027, 0.049, 0.070, 0.090, 0.109]
    for k, t in enumerate(ticks):
        t += rng.uniform(-0.0012, 0.0012)
        level = 0.95 - 0.07 * k
        detune = 1.0 + rng.uniform(-0.012, 0.012)
        for f, a, d in metal:
            add_mode(ring, t, f * detune, level * a * rng.uniform(0.85, 1.0), d)
        add_noise_burst(grit, t, 0.0018, level * 0.9, rng, decay=0.0005)
        # pawl spring "tock" through the handle
        add_mode(body, t, 610.0 * detune, level * 0.35, 0.016)
        add_mode(body, t, 1340.0 * detune, level * 0.20, 0.010)

    # faint socket ring-out after the last tick
    add_mode(ring, ticks[-1] + 0.002, 3480.0, 0.12, 0.030)

    grit = bandpass(highpass(grit, 2500.0), 6200.0, 1.4)
    out = mix(scale(ring, 0.55), scale(grit, 0.75), scale(body, 0.60))
    out = lowpass(out, 12500.0)
    return finish(out, fade_out=0.010)


def make_click():
    """Small cap click: firm snap, then a softer seating click."""
    rng = random.Random(0xC1_1C_0008)
    dur = 0.10
    ring = silence(dur)
    snap = silence(dur)
    body = silence(dur)

    shell = [(1720.0, 0.80, 0.0070),
             (2930.0, 1.00, 0.0055),
             (4480.0, 0.60, 0.0040),
             (6150.0, 0.32, 0.0028)]
    for t, level, shift in ((0.003, 1.00, 1.00), (0.031, 0.38, 1.07)):
        for f, a, d in shell:
            add_mode(ring, t, f * shift, level * a, d)
        add_noise_burst(snap, t, 0.0012, level, rng, decay=0.0003)
        add_mode(body, t, 365.0 * shift, level * 0.45, 0.014)
        add_mode(body, t, 820.0 * shift, level * 0.25, 0.009)

    snap = bandpass(snap, 3600.0, 2.2)
    out = mix(scale(ring, 0.50), scale(snap, 1.10), scale(body, 0.55))
    out = lowpass(out, 11000.0)
    return finish(out, fade_out=0.012)


def make_door():
    """Roller garage door: opener motor, chain hiss, roller bumps, panel rattle."""
    rng = random.Random(0x0D00_0353)
    dur = 0.90
    n = n_samples(dur)

    # overall operating envelope
    def env(t):
        a = min(1.0, t / 0.08)
        r = min(1.0, max(0.0, (dur - 0.03 - t) / 0.12))
        return (a * a * (3 - 2 * a)) * (r * r * (3 - 2 * r))

    # opener motor: slightly spun-up fundamental with warm harmonics
    motor = [0.0] * n
    phase = 0.0
    harm = ((1, 1.00), (2, 0.55), (3, 0.26), (4, 0.14), (6, 0.05))
    for i in range(n):
        t = i / SR
        spin = 0.86 + 0.14 * min(1.0, t / 0.18)
        spin *= 1.0 - 0.08 * max(0.0, (t - 0.74) / 0.16)
        phase += TAU * 116.0 * spin / SR
        wob = 1.0 + 0.06 * math.sin(TAU * 7.3 * t)
        s = sum(a * math.sin(h * phase) for h, a in harm)
        motor[i] = s * wob * env(t)

    # track rumble: low-passed noise pulsed by the roller passing rate
    rumble = lowpass(lowpass([rng.uniform(-1.0, 1.0) for _ in range(n)], 380.0), 380.0)
    for i in range(n):
        t = i / SR
        pulse = 0.65 + 0.35 * math.sin(TAU * 11.0 * t) ** 2
        rumble[i] *= pulse * env(t)

    # chain / belt hiss
    hiss = bandpass([rng.uniform(-1.0, 1.0) for _ in range(n)], 2300.0, 0.9)
    for i in range(n):
        t = i / SR
        hiss[i] *= (0.7 + 0.3 * math.sin(TAU * 23.0 * t)) * env(t)

    # roller bumps exciting the panel resonances
    panel = [0.0] * n
    modes = [(188.0, 1.00, 0.050), (306.0, 0.70, 0.040),
             (452.0, 0.50, 0.030), (718.0, 0.30, 0.020),
             (1240.0, 0.15, 0.012)]
    t = 0.07
    while t < 0.80:
        tj = t + rng.uniform(-0.004, 0.004)
        lvl = env(tj) * rng.uniform(0.55, 0.85)
        for f, a, d in modes:
            add_mode(panel, tj, f * rng.uniform(0.98, 1.02),
                     lvl * a * rng.uniform(0.8, 1.0), d, attack=0.001)
        t += 1.0 / 11.0

    # start jolt and stop clunk
    thud = [0.0] * n
    for t0, lvl in ((0.012, 0.55), (0.835, 0.85)):
        add_mode(thud, t0, 82.0, lvl, 0.060, attack=0.002)
        add_mode(thud, t0, 141.0, lvl * 0.6, 0.045, attack=0.002)
        add_mode(thud, t0, 236.0, lvl * 0.35, 0.030, attack=0.002)
        add_mode(thud, t0, 590.0, lvl * 0.12, 0.015, attack=0.001)

    out = mix(scale(motor, 0.16), scale(rumble, 2.6), scale(hiss, 0.10),
              scale(panel, 0.32), scale(thud, 0.55))
    out = lowpass(out, 7000.0)
    return finish(out, peak=0.85, fade_in=0.004, fade_out=0.030)


def main():
    write_wav("stg_turn.wav", make_turn())
    write_wav("stg_click.wav", make_click())
    write_wav("stg_door.wav", make_door())


if __name__ == "__main__":
    main()
