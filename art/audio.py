"""Every sound and the music, synthesised. python art/audio.py sfx | musica"""
import subprocess, sys, wave
from pathlib import Path
import numpy as np
SR = 44100
OUT = Path(__file__).resolve().parent.parent / "audio"
rng = np.random.default_rng(11)
T = lambda s: np.arange(int(s * SR)) / SR
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
sin = lambda f, t: np.sin(2 * np.pi * f * t)
noise = lambda s: rng.standard_normal(int(s * SR))


def eq(x, lo=0, hi=22000, k=4):
    n = len(x); f = np.fft.rfft(x, n); q = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1)
    return np.fft.irfft(f / (1 + (lo / q) ** k) / (1 + (q / hi) ** k), n)


def sweep(x, f0, f1, width=.6, parts=24, curve=1.0):
    """Noise through a moving band: whooshes."""
    out = np.zeros(len(x)); w = len(x) // parts; win = np.hanning(2 * w)
    for i in range(parts):
        c = f0 * (f1 / f0) ** ((i / parts) ** curve); a = i * w; b = min(len(x), a + 2 * w)
        s = x[a:b] * win[: b - a]; out[a:b] += eq(s, c * (1 - width / 2), c * (1 + width), 3)
    return out


def glide(f0, f1, s, tau):
    t = T(s); f = f1 + (f0 - f1) * np.exp(-t / tau); return np.sin(2 * np.pi * np.cumsum(f) / SR)


def pad(x, s):
    return np.pad(x, (0, max(0, int(s * SR) - len(x))))[: int(s * SR)]


def mixdown(s, *parts):
    out = np.zeros(int(s * SR))
    for off, g, x in parts:
        i = int(off * SR); n = min(len(x), len(out) - i); out[i:i + n] += g * x[:n]
    return out


def room(x, s=.5, wet=.25, dark=5000):
    n = int(s * SR); ir = eq(noise(s), 200, dark) * np.exp(-T(s) * 6 / s); ir /= np.sqrt((ir ** 2).sum())
    L = len(x) + n; y = np.fft.irfft(np.fft.rfft(x, L) * np.fft.rfft(ir, L), L); return np.pad(x, (0, n)) + wet * y


def save(name, x, peak=.85):
    x = np.asarray(x, float); x = x - x.mean(); k = min(len(x), 60); x[-k:] *= np.linspace(1, 0, k); x = np.tanh(x / (np.abs(x).max() or 1) * 1.25) / np.tanh(1.25) * peak
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())


def ring(fs, s, d, amp=None):
    t = T(s); return sum((1 / (i + 1) ** .6) * np.exp(-t * d * (1 + .35 * i)) * sin(f, t + rng.random()) for i, f in enumerate(fs))


def sfx():
    env = lambda s, a, b: np.minimum(1, T(s) / a) * np.clip((s - T(s)) / b, 0, 1) ** 2
    for i in range(3):
        s = .26 + .02 * i; save(f"tajo{i}", sweep(noise(s), 500 + 90 * i, 3400 + 500 * i) * env(s, .05, .17) + .12 * ring([2900 + 170 * i, 4400], s, 16) * env(s, .06, .2), .6)
    s = .42; save("tajo_pesado", sweep(noise(s), 160, 1300) * env(s, .14, .25) + .4 * eq(noise(s), 40, 200) * env(s, .15, .2), .75)
    s = .55; save("giro", sweep(noise(s), 300, 2400) * (.6 + .4 * sin(9, T(s))) * env(s, .1, .3), .6)
    for i in range(3):  # Impact = click + body + crunch + blade ring.
        s = .34; t = T(s); body = glide(240 + 25 * i, 62, s, .025) * np.exp(-t * 17); click = eq(noise(s), 1800, 9000) * np.exp(-t * 130); crunch = eq(noise(s), 500, 2600) * np.exp(-t * 34) * (rng.random(len(t)) > .35)
        save(f"golpe{i}", 1.5 * body + 1.0 * click + .7 * crunch + .16 * ring([1900 + 210 * i, 3130, 4720], s, 13), .95)
    s = .9; t = T(s); save("golpe_pesado", 2 * glide(170, 38, s, .05) * np.exp(-t * 6.5) + .9 * eq(noise(s), 100, 1500) * np.exp(-t * 13) + .8 * eq(noise(s), 2000, 8000) * np.exp(-t * 80), .98)
    for i in range(3):  # Bones rattling apart plus a pop.
        s = .6; hits = [(0, 1.3, glide(520 + 80 * i, 130, .12, .02) * np.exp(-T(.12) * 28))] + [(rng.uniform(.0, .3), rng.uniform(.3, .7), ring([rng.uniform(700, 1700), rng.uniform(1900, 3600)], .09, 60)) for _ in range(11)]
        save(f"huesos{i}", room(mixdown(s, *hits) + .5 * eq(noise(s), 900, 5000) * np.exp(-T(s) * 40), .3, .15), .8)
    for i, m in enumerate((76, 78, 81, 83, 86, 88, 90, 93)): save(f"alma{i}", room(ring([hz(m), hz(m) * 2.01, hz(m) * 3.02], .4, 11), .4, .2), .4)
    s = .3; save("esquiva", sweep(noise(s), 900, 260, .8) * env(s, .03, .24), .5)
    s = .5; t = T(s); save("dano", 1.4 * glide(300, 70, s, .05) * np.exp(-t * 11) + .7 * eq(noise(s), 200, 1400) * np.exp(-t * 18) + .3 * sin(110, t) * np.exp(-t * 8), .9)
    for i in range(3): s = .13; save(f"paso{i}", eq(noise(s), 180 + 40 * i, 1500) * np.exp(-T(s) * 42) + .7 * glide(120, 60, s, .02) * np.exp(-T(s) * 40), .3)
    s = 4.5; t = T(s); save("campana", sum(a * np.exp(-t * d) * sin(196 * r, t) * (1 + .15 * sin(1.7 * r, t)) for r, a, d in ((.5, .8, .7), (1, 1, 1), (1.19, .8, 1.3), (1.5, .5, 1.6), (2, .7, 1.9), (2.74, .4, 3), (3.76, .25, 5), (5.4, .2, 9))) + .4 * eq(noise(s), 800, 6000) * np.exp(-t * 70), .85)
    s = .8; t = T(s); save("yunque", room(ring([820, 1310, 2160, 3390, 5200], s, 8) + .9 * eq(noise(s), 2500, 11000) * np.exp(-t * 90) + .8 * glide(200, 90, s, .03) * np.exp(-t * 25), .6, .25), .85)
    notes = [(0, 62), (.0, 69), (.11, 74), (.22, 78), (.33, 81), (.44, 86)]
    save("mejora", room(mixdown(2.2, *[(o, .8, ring([hz(m), hz(m) * 2, hz(m) * 3.01, hz(m) * 4.02], 1.7, 2.6)) for o, m in notes]) + .15 * sweep(noise(2.2), 1500, 9000) * np.exp(-T(2.2) * 1.5), .9, .4), .75)
    save("ronda", room(mixdown(1.6, *[(o, .8, horn(m, d)) for o, m, d in ((0, 62, .2), (.2, 69, .2), (.4, 74, .9))]), .8, .35), .7)
    save("superada", room(mixdown(2.4, *[(o, .7, horn(m, d)) for o, m, d in ((0, 69, .16), (.17, 74, .16), (.34, 78, .16), (.51, 81, 1.2), (.51, 74, 1.2), (.51, 66, 1.2))]), .9, .4), .7)
    save("muerte", room(mixdown(2.6, *[(o, .8, horn(m, d)) for o, m, d in ((0, 62, .35), (.35, 60, .35), (.7, 57, .35), (1.05, 50, 1.3))]), 1, .5, 2500), .7)
    for i in range(3): s = .5; t = T(s); save(f"piedra{i}", glide(150 + 30 * i, 55, s, .04) * np.exp(-t * 12) + .8 * eq(noise(s), 250, 1800) * np.exp(-t * 16) + .25 * ring([hz(74 + (0, 4, 7)[i])], s, 7), .7)
    s = 4; t = T(s); save("temblor", eq(noise(s), 22, 95, 3) * env(s, 1.2, 1.4) * (1 + .4 * sin(7, t)) + .25 * eq(noise(s), 150, 700) * env(s, 1, 2) * (rng.random(len(t)) > .6), .95)
    s = 2.6; t = T(s); f = 74 * (1 + .55 * np.exp(-((t - .5) / .45) ** 2)) * (1 + .03 * sin(23, t)); p = np.cumsum(f) / SR % 1; saw = 2 * p - 1
    save("rugido", room(np.tanh(3 * (eq(saw, 60, 420) + .8 * eq(saw * (1 + noise(s) * .8), 420, 1900) + .5 * eq(noise(s), 90, 900))) * env(s, .18, 1.6), 1.2, .5, 2500), .98)
    s = 1.0; t = T(s); save("explosion", 1.8 * glide(130, 32, s, .09) * np.exp(-t * 5) + eq(noise(s), 60, 1900) * np.exp(-t * 7), .95)
    s = .32; t = T(s); save("disparo", glide(900, 180, s, .03) * np.exp(-t * 26) + .7 * eq(noise(s), 1200, 7000) * np.exp(-t * 48) + .5 * ring([330, 660], s, 22), .7)
    s = .5; t = T(s); save("hechizo", (glide(300, 980, s, .2) + .5 * glide(450, 1480, s, .2)) * env(s, .08, .4) * (1 + .5 * sin(31, t)) + .2 * sweep(noise(s), 800, 5000), .5)
    s = .7; t = T(s); save("rayo", eq(noise(s) * (rng.random(len(t)) > .7), 1200, 11000) * np.exp(-t * 11) + .7 * np.sign(sin(95, t)) * np.exp(-t * 15) * rng.random(len(t)), .6)
    s = .6; save("onda", sweep(noise(s), 2800, 500) * env(s, .02, .55) + .5 * glide(1200, 300, s, .15) * env(s, .01, .5), .6)
    s = .06; save("ui", ring([1250, 2500], s, 70), .3); save("ui_ok", mixdown(.3, (0, 1, ring([hz(81), hz(93)], .2, 18)), (.07, 1, ring([hz(86), hz(98)], .2, 18))), .4); s = .25; save("ui_no", np.sign(sin(130, T(s))) * np.exp(-T(s) * 14), .3)
    s = .9; save("cura", room(mixdown(s, *[(i * .07, .7, ring([hz(m), 2 * hz(m)], .5, 7)) for i, m in enumerate((74, 78, 81, 86))]), .6, .3), .5)
    s = 9; t = T(s); w = eq(noise(s), 90, 620, 2) * (.6 + .25 * sin(2 / 9, t) + .15 * sin(5 / 9, t)); n = SR; w[:n] = w[:n] * np.sqrt(np.linspace(0, 1, n)) + w[-n:] * np.sqrt(np.linspace(1, 0, n)); save("viento", w[:-n], .35)
    s = .9; t = T(s); save("aviso", (sin(740, t) + sin(988, t)) * env(s, .01, .8) * np.exp(-t * 4), .35)
    print("[audio] sfx", len(list(OUT.glob("*.wav"))))


def horn(m, s):
    t = T(s + .15); f = hz(m) * (1 + .004 * sin(5.2, t) * np.clip(t * 3 - .5, 0, 1)); p = 2 * np.pi * np.cumsum(f) / SR; e = np.clip(t / .05, 0, 1) * np.clip((s + .15 - t) / .15, 0, 1)
    return e * sum(np.sin(k * p + k) * e ** (.6 * k) / k ** 1.25 for k in range(1, 11))


def musica():
    BPM = 104; B = 60 / BPM; BAR = 4 * B; N = 16; L = int(N * BAR * SR)
    CH = [(50, 57, 62, 65), (46, 58, 62, 65), (53, 57, 60, 65), (48, 55, 60, 64), (50, 57, 62, 65), (46, 58, 62, 65), (43, 58, 62, 67), (45, 57, 61, 64), (50, 57, 62, 65), (53, 57, 60, 65), (48, 55, 60, 64), (43, 55, 59, 62), (46, 58, 62, 65), (48, 55, 60, 64), (50, 57, 62, 65), (50, 57, 62, 64)]
    def track(): return np.zeros((2, 2 * L))
    def put(tr, t0, x, g=1, pan=0):
        i = int(t0 * SR); th = (pan + 1) * np.pi / 4; n = min(len(x), 2 * L - i); tr[0, i:i + n] += g * np.cos(th) * x[:n]; tr[1, i:i + n] += g * np.sin(th) * x[:n]
    def pluck(m, s=1.8, br=1):
        f = hz(m); t = T(s); return sum(np.exp(-t * (1.6 + .9 * k)) * np.sin(2 * np.pi * f * k * (1 + .0002 * k * k) * t) * br ** (k - 1) / k ** 1.1 for k in range(1, 8)) * np.minimum(1, t / .003) * np.clip((s - t) / .1, 0, 1)
    def strings(m, s, att=.5, br=2200):
        t = T(s + .4); x = 0
        for d in (-.09, -.03, .04, .1): p = (hz(m + d) * t + rng.random()) % 1; x = x + 2 * p - 1
        return eq(x, 80, br, 3) * np.clip(t / att, 0, 1) * np.clip((s + .4 - t) / .4, 0, 1)
    def flute(m, s):
        t = T(s + .1); v = .006 * sin(5, t) * np.clip(t * 2 - .4, 0, 1); p = 2 * np.pi * np.cumsum(hz(m) * (1 + v)) / SR; return (np.sin(p) + .28 * np.sin(2 * p) + .1 * np.sin(3 * p) + .05 * eq(rng.standard_normal(len(t)), 1500, 6000)) * np.clip(t / .07, 0, 1) * np.clip((s + .1 - t) / .1, 0, 1)
    def taiko(f, s=.8, v=1): t = T(s); return v * (glide(f * 2.1, f, s, .03) * np.exp(-t * 7) + .35 * eq(noise(s), 200, 1800) * np.exp(-t * 45))
    def tick(s=.09, lo=5000): return eq(noise(s), lo, 14000) * np.exp(-T(s) * 55)
    def choir(m, s):
        t = T(s + .5); x = 0
        for d in (-.12, 0, .1): p = np.cumsum(hz(m + d) * (1 + .005 * sin(4.6 + d, t))) / SR % 1; x = x + 2 * p - 1
        return (eq(x, 500, 950, 3) + .6 * eq(x, 950, 1500, 3) + .35 * eq(x, 80, 400)) * np.clip(t / .35, 0, 1) * np.clip((s + .5 - t) / .5, 0, 1)
    calm, war, boss = track(), track(), track()
    MEL = [(0, 74, 2), (2, 77, 1), (3, 76, 1), (4, 74, 3), (7, 70, 1), (8, 72, 2), (10, 77, 2), (12, 76, 3), (15, 74, 1), (16, 81, 2), (18, 79, 1), (19, 77, 1), (20, 77, 3), (23, 74, 1), (24, 74, 1.5), (25.5, 70, .5), (26, 79, 2), (28, 76, 3.5), (32, 81, 2), (34, 86, 1), (35, 84, 1), (36, 81, 3), (39, 79, 1), (40, 79, 1.5), (41.5, 76, .5), (42, 84, 2), (44, 83, 3), (47, 79, 1), (48, 77, 1.5), (49.5, 79, .5), (50, 81, 2), (52, 79, 1.5), (53.5, 76, .5), (54, 72, 2), (56, 74, 6)]
    for b, m, d in MEL: put(calm, b * B, flute(m, d * B * .95), .2, .15); put(boss, b * B, horn(m - 12, d * B * .9), .13, -.2)
    for i, c in enumerate(CH):
        t0 = i * BAR
        for q, k in enumerate((0, 1, 2, 3, 2, 3, 1, 2)): put(calm, t0 + q * B / 2 + rng.uniform(0, .008), pluck(c[k] + (12 if q % 4 == 3 else 0)), .26 if q % 4 == 0 else .17, -.35 + .1 * k)
        for m in c[1:]: put(calm, t0, strings(m, BAR, .8, 1500), .035, .3)
        put(calm, t0, strings(c[0] - 0, BAR, .5, 700), .06)
        for q in range(16):
            ac = q % 8 in (0, 3, 6); put(war, t0 + q * B / 4, strings(c[1 + (0, 1, 0, 2)[q % 4]] + 0, B / 4 * .55, .012, 3200)[: int(B * .4 * SR)], .11 if ac else .06, .35 - .7 * (q % 2))
            put(war, t0 + q * B / 4, tick(lo=6000), .1 if q % 4 == 2 else .045, .4); ac2 = q in (0, 3, 6, 8, 11, 14)
            if ac2: put(boss, t0 + q * B / 4, strings(c[0] + (12 if q % 8 == 6 else 0), B / 4 * .8, .01, 1500)[: int(B * .5 * SR)], .26)
        for q, f, v in ((0, 52, 1), (.75, 70, .5), (1.5, 60, .75), (2, 52, .9), (2.75, 82, .45), (3, 70, .7), (3.5, 82, .5)): put(war, t0 + q * B, taiko(f, v=v), .5, .25 * np.sin(f))
        for q in (1, 3): put(war, t0 + q * B, eq(noise(.25), 900, 7000) * np.exp(-T(.25) * 22), .16)
        put(war, t0, strings(c[0] - 12 if c[0] > 47 else c[0], BAR * .95, .02, 380), .22)
        for q in range(8): put(boss, t0 + q * B / 2, taiko(44 if q % 4 == 0 else 62, .7, 1 if q % 2 == 0 else .55), .55, .3 * (-1) ** q)
        for q in (1, 2.5, 3): put(boss, t0 + q * B, eq(noise(.3), 700, 6500) * np.exp(-T(.3) * 17), .22)
        for m in c[1:]: put(boss, t0, choir(m, BAR * .95), .06, .4 * (m % 3 - 1))
        put(boss, t0, horn(c[0], BAR * .45), .16, .3); put(boss, t0 + 2 * B, horn(c[0], BAR * .4), .12, .3)
        if i % 4 == 3:
            for q in range(6): put(war, t0 + (2.5 + q / 4) * B, taiko(58 + 9 * q, .4, .4 + .09 * q), .45, -.5 + .2 * q)
    ir = np.stack([eq(noise(2.6), 180, 4200) * np.exp(-T(2.6) * 2.4) for _ in range(2)]); ir /= np.sqrt((ir ** 2).sum(1, keepdims=True))
    for name, tr, wet, peak in (("musica_calma", calm, .5, .7), ("musica_combate", war, .22, .8), ("musica_jefe", boss, .3, .9)):
        F = 4 * L; y = np.fft.irfft(np.fft.rfft(tr, F) * np.fft.rfft(ir, F), F)[:, : 2 * L]; x = tr + wet * y
        x = x[:, :L] + x[:, L:]  # Tail wraps round: seamless loop.
        x = np.tanh(x / np.abs(x).max() * 1.6) / np.tanh(1.6) * peak
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "5", str(OUT / f"{name}.ogg")], input=(x.T * 32767).astype("<i2").tobytes(), check=True)
        print("[audio]", name, round(L / SR, 2), "s")


def mapa(kind):
    """Three synced stems per map. 1 = castle: harpsichord, organ, choir. 2 = fair: a waltz for a broken carousel. 3 = mine: marimba, anvils and a work song."""
    fair = kind == 2; mine = kind == 3; sand = kind == 4; sea = kind == 5; BPM = 152 if fair else 108 if mine else 104 if sand else 88 if sea else 96; B = 60 / BPM; Q = 3 if fair else 4; BAR = Q * B; N = 24 if fair else 16; L = int(N * BAR * SR)
    if fair:  # E minor / harmonic, creaky.
        base = [(40, 55, 59, 64), (40, 55, 59, 64), (47, 54, 57, 63), (47, 54, 57, 63), (47, 54, 57, 63), (45, 54, 57, 63), (40, 55, 59, 64), (40, 52, 59, 64), (45, 57, 60, 64), (45, 57, 60, 64), (40, 55, 59, 64), (43, 55, 59, 64), (42, 54, 60, 66), (47, 54, 57, 63), (40, 55, 59, 64), (40, 52, 56, 62)]
        CH = base + base[8:]; MEL = [(0, 71, 1), (1, 76, 1), (2, 79, 1), (3, 78, 2), (5, 76, 1), (6, 75, 1), (7, 78, 1), (8, 81, 1), (9, 79, 3), (12, 81, 1), (13, 78, 1), (14, 75, 1), (15, 71, 2), (17, 74, 1), (18, 76, 3), (21, 76, 1), (22, 75, 1), (23, 76, 1), (24, 84, 2), (26, 83, 1), (27, 81, 3), (30, 83, 2), (32, 81, 1), (33, 79, 3), (36, 78, 1), (37, 79, 1), (38, 81, 1), (39, 83, 1), (40, 81, 1), (41, 78, 1), (42, 76, 6)]
        MEL += [(b + 24, m, d) for b, m, d in MEL if b >= 24]
    else:  # C minor with a Phrygian turn.
        CH = [(48, 55, 60, 63), (44, 56, 60, 63), (41, 56, 60, 65), (43, 55, 59, 62), (48, 55, 60, 63), (46, 58, 62, 65), (44, 56, 60, 63), (43, 55, 59, 65), (41, 56, 60, 65), (46, 53, 58, 62), (51, 55, 58, 63), (44, 56, 60, 63), (49, 56, 61, 65), (48, 55, 60, 63), (43, 55, 59, 65), (48, 55, 60, 63)]
        MEL = [(0, 72, 1.5), (1.5, 74, .5), (2, 75, 2), (4, 72, 1), (5, 75, 1), (6, 80, 2), (8, 77, 1.5), (9.5, 75, .5), (10, 74, 1), (11, 72, 1), (12, 71, 3), (16, 75, 1.5), (17.5, 77, .5), (18, 79, 2), (20, 77, 1), (21, 74, 1), (22, 70, 2), (24, 72, 2), (26, 75, 2), (28, 74, 2), (30, 71, 2), (32, 80, 2), (34, 77, 2), (36, 82, 1.5), (37.5, 80, .5), (38, 77, 2), (40, 79, 2), (42, 75, 2), (44, 72, 2), (46, 75, 2), (48, 80, 1.5), (49.5, 77, .5), (50, 73, 2), (52, 75, 2), (54, 72, 2), (56, 74, 1), (57, 77, 1), (58, 71, 2), (60, 72, 4)]
    if mine:  # D dorian, a tune to swing a pickaxe to
        CH = [(50, 57, 62, 65), (50, 57, 62, 65), (48, 55, 60, 64), (43, 55, 59, 62), (50, 57, 62, 65), (53, 57, 60, 65), (43, 55, 59, 62), (45, 57, 61, 64), (46, 58, 62, 65), (48, 55, 60, 64), (50, 57, 62, 65), (50, 57, 62, 65), (46, 58, 62, 65), (43, 55, 58, 62), (45, 57, 61, 64), (50, 57, 62, 65)]
        MEL = [(0, 74, 1), (1, 74, .5), (1.5, 77, .5), (2, 81, 1.5), (3.5, 79, .5), (4, 77, 1), (5, 76, .5), (5.5, 77, .5), (6, 74, 2), (8, 72, 1), (9, 76, 1), (10, 79, 1.5), (11.5, 76, .5), (12, 74, 1), (13, 71, 1), (14, 67, 2), (16, 74, 1), (17, 74, .5), (17.5, 77, .5), (18, 81, 1), (19, 84, 1), (20, 81, 1), (21, 77, 1), (22, 72, 2), (24, 74, 1), (25, 79, 1), (26, 83, 1), (27, 79, 1), (28, 76, 1.5), (29.5, 73, .5), (30, 69, 2), (32, 82, 2), (34, 77, 1), (35, 74, 1), (36, 79, 2), (38, 76, 1), (39, 72, 1), (40, 77, 1), (41, 81, 1), (42, 86, 2), (44, 84, .5), (44.5, 81, .5), (45, 77, 1), (46, 74, 2), (48, 82, 1.5), (49.5, 81, .5), (50, 77, 2), (52, 79, 1.5), (53.5, 77, .5), (54, 74, 2), (56, 73, 1), (57, 76, 1), (58, 81, 1), (59, 79, 1), (60, 74, 4)]
    if sand:  # D Hijaz: a snake charmer who keeps nodding off
        CH = [(50, 57, 62, 66), (50, 57, 62, 66), (51, 58, 63, 67), (50, 57, 62, 66), (43, 55, 58, 62), (48, 55, 60, 63), (51, 58, 63, 67), (50, 57, 62, 66)] * 2
        A = [(0, 74, 1.5), (1.5, 75, .5), (2, 78, 1), (3, 75, 1), (4, 74, 3), (7, 72, 1), (8, 75, 1), (9, 78, .5), (9.5, 79, .5), (10, 81, 1.5), (11.5, 79, .5), (12, 78, 1), (13, 75, 1), (14, 74, 2), (16, 79, 1), (17, 82, 1), (18, 81, .5), (18.5, 79, .5), (19, 78, 1), (20, 79, 1.5), (21.5, 75, .5), (22, 72, 2), (24, 75, .5), (24.5, 78, .5), (25, 79, 1), (26, 78, 1), (27, 75, 1), (28, 74, 4)]
        MEL = A + [(b + 32, m + (12 if 8 <= b < 24 else 0), d) for b, m, d in A]
    if sea:  # E minor over a pedal, half lullaby, half shanty
        CH = [(40, 55, 59, 64), (48, 55, 60, 64), (43, 55, 59, 62), (50, 57, 62, 66), (40, 55, 59, 64), (48, 55, 60, 67), (45, 57, 60, 64), (47, 54, 59, 63), (48, 55, 60, 64), (50, 57, 62, 66), (43, 55, 59, 62), (40, 55, 59, 64), (45, 57, 60, 64), (48, 55, 60, 64), (47, 54, 57, 63), (40, 55, 59, 64)]
        MEL = [(0, 76, 1.5), (1.5, 79, .5), (2, 83, 2), (4, 84, 1), (5, 83, 1), (6, 79, 2), (8, 74, 1.5), (9.5, 76, .5), (10, 79, 2), (12, 78, 1), (13, 74, 1), (14, 69, 2), (16, 71, 1), (17, 76, 1), (18, 79, 1), (19, 83, 1), (20, 88, 2), (22, 86, 1), (23, 84, 1), (24, 81, 2), (26, 84, 1), (27, 81, 1), (28, 78, 2), (30, 75, 2), (32, 79, 1.5), (33.5, 76, .5), (34, 72, 2), (36, 81, 1.5), (37.5, 78, .5), (38, 74, 2), (40, 83, 1), (41, 86, 1), (42, 83, 1), (43, 79, 1), (44, 76, 4), (48, 81, 1), (49, 84, 1), (50, 88, 2), (52, 86, 1), (53, 84, 1), (54, 79, 2), (56, 78, 1), (57, 81, 1), (58, 75, 2), (60, 76, 4)]
    tr = [np.zeros((2, 2 * L)) for _ in range(3)]
    def put(t, t0, x, g=1, pan=0): i = int(t0 * SR); th = (pan + 1) * np.pi / 4; n = min(len(x), 2 * L - i); t[0, i:i + n] += g * np.cos(th) * x[:n]; t[1, i:i + n] += g * np.sin(th) * x[:n]
    env = lambda s, a, r: np.minimum(1, T(s) / a) * np.clip((s - T(s)) / r, 0, 1)
    cache = {}
    def memo(f):
        def g(*k):
            if (f, k) not in cache: cache[(f, k)] = f(*k)
            return cache[(f, k)]
        return g
    @memo
    def harpsi(m, s): t = T(s); f = hz(m); return sum(np.exp(-t * (2.2 + .35 * k)) * np.sin(2 * np.pi * f * k * t) / k ** .55 * abs(np.sin(k * .42)) for k in range(1, 14)) * env(s, .001, .08)
    @memo
    def organ(m, s): t = T(s); f = hz(m); return sum(a * np.sin(2 * np.pi * f * r * t + r) for r, a in ((.5, .5), (1, 1), (2, .6), (3, .35), (4, .3), (6, .12), (8, .14))) * env(s, .03, .08)
    @memo
    def box(m, s): t = T(s); f = hz(m); return (np.sin(2 * np.pi * f * t) + .5 * np.exp(-t * 9) * np.sin(2 * np.pi * f * 4.02 * t) + .25 * np.exp(-t * 20) * np.sin(2 * np.pi * f * 9.1 * t)) * np.exp(-t * 3) * env(s, .001, .1)
    @memo
    def calli(m, s): t = T(s); f = hz(m) * (1 + .009 * np.sin(2 * np.pi * 6.3 * t)); p = 2 * np.pi * np.cumsum(f) / SR; return (np.sin(p) + .22 * np.sin(2 * p) + .3 * np.sin(3 * p) + .08 * eq(noise(s), 1500, 7000)) * env(s, .02, .05)
    @memo
    def tuba(m, s): t = T(s); p = hz(m) * t; return sum(np.sin(2 * np.pi * k * p) / k ** 1.4 for k in range(1, 8)) * env(s, .02, .08)
    @memo
    def strs(m, s): t = T(s); x = sum(2 * ((hz(m + d) * t + d * 7) % 1) - 1 for d in (-.09, .02, .1)); return eq(x, 90, 2600, 3) * env(s, .012, .06)
    @memo
    def chr_(m, s): t = T(s); x = sum(2 * (np.cumsum(hz(m + d) * (1 + .005 * np.sin(2 * np.pi * (4.7 + d) * t))) / SR % 1) - 1 for d in (-.12, 0, .1)); return (eq(x, 480, 950, 3) + .6 * eq(x, 950, 1500, 3) + .3 * eq(x, 80, 400)) * env(s, .25, .3)
    @memo
    def marim(m, s): t = T(s); f = hz(m); return (np.sin(2 * np.pi * f * t) * np.exp(-t * 5) + .35 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t * 16) + .12 * np.sin(2 * np.pi * f * 9.6 * t) * np.exp(-t * 40)) * env(s, .001, .05)
    anvil = memo(lambda f: ring([f, f * 2.41, f * 3.87, f * 5.2], .5, 13) + .4 * eq(noise(.5), 2500, 9000) * np.exp(-T(.5) * 70))
    if mine: harpsi = lambda m, s: 1.5 * marim(m - 12, s)
    if sand:  # plucked oud, reed flute, darbuka
        harpsi = memo(lambda m, s: 1.5 * sum(np.exp(-T(s) * (3.2 + .5 * k)) * np.sin(2 * np.pi * hz(m - 12) * k * T(s) * (1 + .0004 * k * k)) / k ** .8 * abs(np.sin(k * .55)) for k in range(1, 16)) * env(s, .001, .06))
        ney = memo(lambda m, s: (lambda p: (np.sin(p) + .35 * np.sin(2 * p) + .12 * np.sin(3 * p) + .5 * eq(noise(s), hz(m) * .9, hz(m) * 2.5) * 1.2))(2 * np.pi * np.cumsum(hz(m) * (1 + .012 * np.sin(2 * np.pi * 5.1 * T(s)) * np.minimum(1, T(s) * 2))) / SR) * env(s, .07, .1))
        dum = memo(lambda k: glide(150, 72, .5, .04) * np.exp(-T(.5) * 9)); tek = memo(lambda k: (ring([820, 1310], .16, 34) + .5 * eq(noise(.16), 2500, 9000) * np.exp(-T(.16) * 45)))
    if sea: glup = memo(lambda k: (lambda f: np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-T(.16) * 22))(260 + 90 * k + 1500 * T(.16)))
    drum = memo(lambda f, d, nz: glide(f * 2.2, f, .7, .03) * np.exp(-T(.7) * d) + nz * eq(noise(.7), 300, 5000) * np.exp(-T(.7) * d * 3))
    hat = memo(lambda k: eq(noise(.08), 6000, 15000) * np.exp(-T(.08) * 60)); snr = memo(lambda k: eq(noise(.22), 900, 8000) * np.exp(-T(.22) * 22) + .4 * glide(260, 170, .22, .02) * np.exp(-T(.22) * 25))
    calm, war, boss = tr
    for b, m, d in MEL:
        if fair: put(calm, b * B, box(m + 12, 1.6), .2, .2); put(war, b * B, calli(m, round(d * B * .92, 3)), .15, -.15); put(boss, b * B, organ(m, round(d * B * .95, 3)), .1, .2); put(boss, b * B, calli(m + 12, round(d * B * .9, 3)), .07, -.3)
        else: put(calm, b * B, harpsi(m, round(min(2.4, d * B + .5), 3)), .17, .15); put(war, b * B, horn(m - 12, d * B * .9), .13, .2); put(boss, b * B, organ(m, round(d * B * .95, 3)), .13, 0); put(boss, b * B, horn(m - 12, d * B * .9), .11, -.3)
    if sand:
        for b, m, d in MEL: put(calm, b * B, ney(m, round(d * B * .95, 3)), .10, .3); put(war, b * B, ney(m + 12, round(d * B * .9, 3)), .08, -.2)
        for i in range(16):
            for q, k, v in ((0, 0, .5), (.5, 1, .16), (1.5, 1, .2), (2, 0, .42), (3, 1, .22), (3.5, 1, .12)): x = dum(0) if k == 0 else tek(0); put(calm, i * BAR + q * B, x, v * .4, -.2); put(war, i * BAR + q * B, x, v, -.25); put(boss, i * BAR + q * B, x, v * 1.1, .25)
            for q in range(8): put(war, i * BAR + (q + .5) * B / 2, tek(0), .07, .4)
    if sea:
        for b, m, d in MEL: put(calm, b * B, box(m + 12, 2.2), .13, .25); put(war, b * B, calli(m, round(d * B * .92, 3)), .09, -.2)
        for i in range(16):
            for q, k in ((.5, 0), (1.75, 2), (2.5, 1), (3.25, 3)): put(calm, i * BAR + (q + .25 * (i % 2)) * B, glup((k + i) % 4), .07, .7 * (-1) ** k)
            for q in range(4): put(war, i * BAR + (q + .5) * B, strs(CH[i][1 + q % 3], .16), .09, .3)
    for i, c in enumerate(CH):
        t0 = i * BAR
        if fair:
            put(calm, t0, tuba(c[0], .3), .2); [put(calm, t0 + q * B, box(m, .7), .07, .3 * (-1) ** q) for q in (1, 2) for m in c[1:]]
            put(war, t0, tuba(c[0] - (12 if c[0] > 44 else 0), .32), .3); put(war, t0, drum(52, 9, .3), .5)
            for q in (1, 2): [put(war, t0 + q * B, strs(m, .17), .07, .3) for m in c[1:]]; put(war, t0 + q * B, snr(0), .16)
            for q in range(6): put(war, t0 + q * B / 2, hat(0), .07, .4)
            put(boss, t0, organ(c[0], round(BAR * .95, 3)), .2); put(boss, t0, chr_(c[2], round(BAR, 3)), .08, .3); put(boss, t0, chr_(c[3], round(BAR, 3)), .07, -.3); put(boss, t0, drum(44, 6, .5), .65)
            for q in range(6): put(boss, t0 + q * B / 2, strs(c[1 + q % 3], .13), .1, .5 - q * .2); put(boss, t0 + q * B / 2, drum(80, 14, .5), .22 if q % 2 else .0)
        else:
            for q, k in enumerate((0, 2, 3, 2, 1, 2, 3, 2)): put(calm, t0 + q * B / 2, harpsi(c[k] + (12 if k and q > 3 else 0), 1.2), .1, -.4 + .1 * q)
            if mine:
                for q, f, v in ((1, 640, .13), (3, 640, .13), (3.5, 820, .08)): put(war, t0 + q * B, anvil(f), v, .35); put(boss, t0 + q * B, anvil(f * .8), v * 1.2, -.3)
                put(calm, t0 + 2 * B, anvil(700), .03, .5); put(calm, t0 + (3.5 if i % 2 else 1.5) * B, marim(98, .4), .06, -.5)
            for m in c[1:]: put(calm, t0, chr_(m, round(BAR, 3)), .022, .4 * (m % 3 - 1))
            put(calm, t0, organ(c[0] - 12, round(BAR * .98, 3)), .05)
            for q in range(16):
                ac = q % 4 == 0; put(war, t0 + q * B / 4, strs(c[(1, 2, 3, 2)[q % 4]], round(B / 4 * .8, 3)), .11 if ac else .065, .3 - .6 * (q % 2)); put(war, t0 + q * B / 4, hat(0), .04, .4)
                put(boss, t0 + q * B / 4, strs(c[0] + (12 if q % 4 == 3 else 0), round(B / 4 * .8, 3)), .2)
            put(war, t0, strs(c[0] - 12, round(BAR * .95, 3)), .16)
            for q, f, v in ((0, 50, .6), (1.5, 50, .4), (2, 64, .5), (3, 50, .45), (3.5, 74, .35)): put(war, t0 + q * B, drum(f, 8, .3), v)
            for q in (1, 3): put(war, t0 + q * B, snr(0), .16); put(boss, t0 + q * B, snr(0), .25)
            for q in range(8): put(boss, t0 + q * B / 2, drum(43 if q % 2 == 0 else 60, 7, .4), .6 if q % 2 == 0 else .32, .3 * (-1) ** q)
            for m in c[1:]: put(boss, t0, chr_(m + 12, round(BAR * .97, 3)), .06, .4 * (m % 3 - 1)); put(boss, t0, organ(m, round(BAR * .97, 3)), .035)
            put(boss, t0, organ(c[0] - 12, round(BAR * .97, 3)), .13)
    F = 1 << int(np.ceil(np.log2(3 * L))); ir = np.stack([eq(noise(2.2), 180, 4600) * np.exp(-T(2.2) * (3 if fair else 2.2)) for _ in range(2)]); ir /= np.sqrt((ir ** 2).sum(1, keepdims=True)); IR = np.fft.rfft(ir, F)
    for name, t, wet, peak in (("calma", calm, .45, .7), ("combate", war, .2, .82), ("jefe", boss, .28, .9)):
        x = t + wet * np.fft.irfft(np.fft.rfft(t, F) * IR, F)[:, : 2 * L]; x = x[:, :L] + x[:, L:]; x = np.tanh(x / np.abs(x).max() * 1.6) / np.tanh(1.6) * peak
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "5", str(OUT / f"musica_{name}{kind}.ogg")], input=(x.T * 32767).astype("<i2").tobytes(), check=True)
    print("[audio] mapa", kind, round(L / SR, 1), "s")


def sfx2():
    env = lambda s, a, b: np.minimum(1, T(s) / a) * np.clip((s - T(s)) / b, 0, 1) ** 2
    s = 1.7; t = T(s); save("fuego", eq(noise(s), 60, 1500) * env(s, .15, .7) * (1 + .4 * eq(noise(s), 1, 25) * 8) + .4 * eq(noise(s), 1500, 6000) * env(s, .1, 1.2), .8)
    s = .5; save("aleteo", sweep(noise(s), 700, 120, .8) * env(s, .06, .35) + .5 * glide(120, 50, s, .1) * env(s, .03, .3), .7)
    s = 2.4; t = T(s); f = 95 * (1 + .9 * np.exp(-((t - .45) / .3) ** 2)) * (1 + .05 * sin(31, t)); p = np.cumsum(f) / SR % 1; save("dragon", room(np.tanh(4 * (eq(2 * p - 1, 80, 900) + 1.1 * eq((2 * p - 1) * noise(s), 700, 4200))) * env(s, .08, 1.6), 1.4, .5, 4000), .98)
    s = .7; t = T(s); f = 140 + 500 * np.abs(np.sin(2 * np.pi * (6.5 - 5 * t) * t)) * np.exp(-t * 2); save("muelle", (sin(1, np.cumsum(f) / SR) + .5 * sin(2, np.cumsum(f) / SR)) * np.exp(-t * 4), .6)
    s = 1.9; t = T(s); parts = [(i * .2, .9, (lambda q: (eq(2 * (np.cumsum(330 * 1.06 ** (-i) * (1 + .12 * sin(9, q))) / SR % 1) - 1, 500, 2600)) * np.minimum(1, q / .02) * np.clip((.17 - q) / .06, 0, 1))(T(.17))) for i in range(8)]; save("risa", room(mixdown(s, *parts), .7, .4, 3500), .85)
    s = .16; t = T(s); save("bocina", np.tanh(3 * (2 * ((230 * t) % 1) - 1)) * env(s, .01, .08), .4)
    s = .22; t = T(s); save("pato", eq(2 * (np.cumsum(620 - 900 * t) / SR % 1) - 1, 700, 2600) * env(s, .01, .1), .5)
    s = .3; save("moneda", mixdown(s, (0, 1, ring([hz(88), hz(95)], .1, 30)), (.05, 1, ring([hz(93), hz(105)], .24, 13))), .35)
    s = 2.2; t = T(s); k = sum(ring([rng.uniform(500, 900), rng.uniform(1500, 2600)], .1, 45).__len__() * 0 for _ in range(1)); hits = [(i * .13, .8, ring([620 + 40 * (i % 2), 1490, 2380], .12, 34)) for i in range(14)]; save("cadenas", room(mixdown(s, *hits) + .5 * eq(noise(s), 60, 400) * env(s, .2, .6), .6, .3), .7)
    s = .45; t = T(s); save("escudo", ring([540, 1130, 1870, 2900], s, 12) + 1.0 * eq(noise(s), 900, 5000) * np.exp(-t * 60) + .8 * glide(170, 80, s, .03) * np.exp(-t * 20), .8)
    print("[audio] sfx2")


def sfx3():
    env = lambda s, a, b: np.minimum(1, T(s) / a) * np.clip((s - T(s)) / b, 0, 1) ** 2
    bell = lambda m, s, d=4: ring([hz(m), hz(m) * 2, hz(m) * 3.01], s, d)
    save("llave", room(mixdown(1.3, *[(i * .09, .8, bell(m, .9)) for i, m in enumerate((79, 83, 86, 91, 95))]), .8, .35), .6)
    save("cofre", room(mixdown(1.6, (0, .9, eq(noise(.5), 200, 1500) * env(.5, .1, .35) * (1 + .6 * sin(17, T(.5)))), (.42, 1.2, glide(180, 60, .4, .03) * np.exp(-T(.4) * 14))), .6, .3), .7)
    save("tesoro", room(mixdown(3.4, *[(o, .55, horn(m, d)) for o, m, d in ((0, 67, .18), (.2, 71, .18), (.4, 74, .18), (.6, 79, .5), (1.15, 77, .2), (1.4, 79, 1.6), (1.4, 74, 1.6), (1.4, 71, 1.6), (1.4, 55, 1.6))], *[(1.4 + i * .07, .4, bell(m, 1.2)) for i, m in enumerate((91, 95, 98, 103, 107))]), 1.1, .4), .8)
    save("control", room(mixdown(.9, (0, .8, bell(81, .7, 6)), (.1, .8, bell(88, .8, 6))), .5, .25), .5)
    save("bien", mixdown(.5, (0, .8, bell(84, .4, 9)), (.08, .8, bell(91, .42, 9))), .45)
    s = .55; t = T(s); f = 180 + 420 * (t / s) ** .5; save("trampolin", (sin(1, np.cumsum(f) / SR) + .4 * sin(2, np.cumsum(f) / SR)) * np.exp(-t * 5) + .5 * glide(160, 70, s, .03) * np.exp(-t * 18), .7)
    s = .5; hits = [(rng.uniform(0, .2), rng.uniform(.4, .9), ring([rng.uniform(1100, 2600), rng.uniform(3000, 5200)], .12, 40)) for _ in range(14)]; save("rompe", mixdown(s, *hits) + 1.1 * eq(noise(s), 500, 5000) * np.exp(-T(s) * 22), .75)
    s = 3.2; t = T(s); save("carga_final", (sweep(noise(s), 200, 6000, .8, 40) * (t / s) ** 1.5 * 1.6 + .7 * sin(1, np.cumsum(50 + 500 * (t / s) ** 3) / SR) * (t / s) ** 1.2) * np.clip((s - t) / .03, 0, 1), .85)
    s = 4.0; t = T(s); save("supernova", room(1.9 * glide(110, 24, s, .25) * np.exp(-t * 1.6) + 1.2 * eq(noise(s), 40, 1200) * np.exp(-t * 2.2) + .6 * eq(noise(s), 1500, 9000) * np.exp(-t * 6), 1.6, .5, 3000), .98)
    s = 2.6; t = T(s); f = 520 * (1 + .25 * sin(5.5, t) * (t / s)) * (1 - .35 * t / s); save("deshincha", (eq(2 * (np.cumsum(f) / SR % 1) - 1, 400, 2600) + .6 * eq(noise(s), 1200, 6000)) * env(s, .05, .3) * (.7 + .3 * np.sign(sin(27, t))), .7)
    s = .5; t = T(s); save("campo", ring([980, 1480, 2210], s, 9) * (1 + .5 * sin(38, t)) + .5 * glide(900, 300, s, .08) * np.exp(-t * 12), .5)
    s = .9; save("campo_roto", mixdown(s, *[(rng.uniform(0, .25), rng.uniform(.3, .8), ring([rng.uniform(1500, 3800), rng.uniform(4000, 7000)], .3, 18)) for _ in range(18)]) + .6 * eq(noise(s), 2500, 11000) * np.exp(-T(s) * 16), .6)
    s = .7; save("chapuzon", room(sweep(noise(s), 1800, 300, .9) * env(s, .02, .6) + .7 * glide(300, 70, s, .06) * np.exp(-T(s) * 9), .4, .2), .7)
    print("[audio] sfx3")


def sfx4():
    """Survival arrivals: a hole opening in the ground, and a black orb that swells and bursts."""
    s = 1.5; t = T(s); burst = np.where(t > .7, np.exp(-(t - .7) * 7), 0)
    save("brota", room(1.2 * sweep(noise(s), 90, 700, .7) * np.minimum(1, t / .6) * np.where(t < .7, 1, np.exp(-(t - .7) * 9)) + .7 * sin(1, np.cumsum(46 + 30 * t) / SR) * np.minimum(1, t / .3) * np.clip((1.3 - t) / .5, 0, 1) + 1.5 * eq(noise(s), 120, 1700) * burst + .8 * eq(noise(s), 1800, 5000) * burst ** 2, .4, .2), .8)
    s = 1.3; t = T(s); up = np.where(t < .7, (t / .7) ** 2, 0); pop = np.where(t > .7, np.exp(-(t - .7) * 9), 0)
    save("brota_bola", room(.9 * sweep(noise(s), 200, 2600, .7) * up + .8 * sin(1, np.cumsum(70 + 260 * np.minimum(1, t / .7) ** 2) / SR) * (1 + .4 * sin(19, t)) * up + 1.2 * sin(1, np.cumsum(60 + 240 * np.exp(-np.maximum(0, t - .7) * 16)) / SR) * pop + .7 * eq(noise(s), 600, 4500) * pop ** 2, .6, .28), .75)
    s = 1.7; t = T(s); f = 250 + 330 * np.sin(np.pi * np.minimum(1, t / 1.5) ** .55) * (1 + .02 * sin(6, t)); p = np.cumsum(f) / SR
    save("aullido", room((sin(1, p) + .45 * sin(2, p) + .25 * sin(3, p) + .25 * eq(noise(s), 500, 2200)) * np.minimum(1, t / .12) * np.clip((1.6 - t) / .5, 0, 1), 1.2, .45), .6)
    s = .34; t = T(s); f = 210 * np.exp(-t * 3.5) + 60; p = np.cumsum(f) / SR; save("ladrido", np.tanh(3 * (eq(2 * (p % 1) - 1, 120, 1500) + .8 * eq(noise(s), 300, 2400))) * np.minimum(1, t / .01) * np.exp(-t * 11), .7)
    print("[audio] sfx4")


def sfx5():
    """Firearms: one minigun round, the barrels winding up, and a tongue of flame (overlaps with itself while the trigger is held)."""
    s = .16; t = T(s); save("metralla", 1.3 * eq(noise(s), 500, 6500) * np.exp(-t * 55) + 1.1 * glide(260, 70, s, .02) * np.exp(-t * 32) + .3 * ring([1900, 3100], s, 40), .6)
    s = .7; t = T(s); f = 90 + 420 * np.minimum(1, t / .5) ** 1.5; save("canones", (eq(2 * (np.cumsum(f) / SR % 1) - 1, 200, 2400) * (1 + .4 * sin(28, t)) + .3 * eq(noise(s), 1500, 5000)) * np.minimum(1, t / .08) * np.clip((s - t) / .2, 0, 1), .4)
    s = .55; t = T(s); save("llamas", (eq(noise(s), 70, 900) * 1.5 + eq(noise(s), 900, 4200) * .45 * (1 + .6 * eq(noise(s), 1, 30) * 6)) * np.sin(np.pi * t / s) ** .7, .6)
    s = .6; t = T(s); save("vapor", eq(noise(s), 2500, 9000) * np.minimum(1, t / .03) * np.exp(-t * 6), .5)
    print("[audio] sfx5")


if sys.argv[1] == "sfx5": sfx5()
elif sys.argv[1] == "sfx4": sfx4()
elif sys.argv[1] == "sfx3": sfx3()
elif sys.argv[1] == "mapa": mapa(int(sys.argv[2]))
elif sys.argv[1] == "sfx2": sfx2()
else: {"sfx": sfx, "musica": musica}[sys.argv[1]]()
