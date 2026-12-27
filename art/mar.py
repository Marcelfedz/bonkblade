"""Map 6, the sunken city: python art/mar.py mar1..mar4 | mar_mundo | piezas
Three glass domes and a drain, joined by glass tubes, with the open sea in between."""
import sys
from pathlib import Path
_arg0 = sys.argv; sys.argv = ["x", "nada_"]
exec(compile((Path(__file__).parent / "desierto.py").read_text(encoding="utf-8").rsplit('\nTHEME = "pir"', 1)[0], str(Path(__file__).parent / "desierto.py"), "exec")); sys.argv = _arg0
Z.update({"mar1": dict(c=(0, 0, 0), s=("circ", 20)), "mar2": dict(c=(12, -2, -53), s=("circ", 19)), "mar3": dict(c=(-4, -4, -106), s=("circ", 20)), "mar4": dict(c=(-12, 22, -304), s=("circ", 23))})
MA, MA2, MA3 = rgb("9cc4c8"), rgb("d8ecec"), rgb("4a7484")
CO = [rgb(c) for c in ("ff6a8a", "ff9a4a", "c86aff", "ffd25a", "4ae0c8")]
ARE, ARE2 = rgb("cfc4a0"), rgb("eee4c4")


def bell(m, x, y, z, a):
    F = at(x, y, z, rz=a); m.cyl(1.7, 1.55, .3, MA3, F, n=14, slot="prop", bev=.06, top=MA2)
    for s in (-1, 1): [m.cyl(.3 - .02 * k, .28 - .02 * k, .6, MA if k % 2 else MA2, F @ at(s * 1.2, 0, .45 + .58 * k), n=10, slot="prop", bev=.04) for k in range(6)]; m.rock(.3, CO[0], F @ at(s * 1.2, 0, 4.0), slot="prop", rough=.1)
    m.box((3.2, .5, .3), MA2, F @ at(z=3.75), slot="prop", bev=.08); [m.cyl(.62 - .1 * k, .05, .2, CO[3], F @ at(0, -.3 - .02 * k, 3.95, rx=1.571) @ at(rz=k * .6), n=5, slot="prop") for k in range(1)]


def coral(m, x, y, s, k, seed, slot="prop"):
    """Branching, fan, tube or brain coral."""
    r = random.Random(seed); c = CO[k % 5]; c2 = mix(c, W, .45)
    if seed % 4 == 0:
        def rama(p, d, L, q, n):
            e = p + d * L; m.cyl(q, q * .72, L, c, Matrix.Translation((p + e) / 2) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=6, slot=slot, top=c2)
            if n == 0: m.rock(q * 1.0, c2, Matrix.Translation(e), slot=slot, rough=0); return
            for i in range(2 + (n > 1)): rama(e, (d + V((r.uniform(-.75, .75), r.uniform(-.75, .75), r.uniform(0, .3)))).normalized(), L * .72, q * .7, n - 1)
        rama(V((x, y, -.1)), V((0, 0, 1)), .85 * s, .2 * s, 3)
    elif seed % 4 == 1:
        F = at(x, y, 0, rz=r.uniform(0, 3)); m.cyl(.14 * s, .1 * s, .7 * s, c, F @ at(z=.3 * s), n=6, slot=slot)
        for i in range(9): a = -1.2 + .3 * i; L = (2.1 - .5 * abs(a)) * s; m.box((.09 * s, .07 * s, L), c if i % 2 else c2, F @ at(z=.55 * s, ry=a) @ at(z=L / 2), slot=slot, bev=.02)
        for q in (.8, 1.25, 1.65): [m.box((.3 * q * s, .05 * s, .06 * s), c, F @ at(z=.55 * s, ry=-1.05 + .3 * i) @ at(z=q * s), slot=slot, bev=0) for i in range(8)]
    elif seed % 4 == 2:
        for i in range(7): a = i * 2.4; q = .28 * s * math.sqrt(i); h = r.uniform(.9, 2.2) * s; F = at(x + q * 1.5 * math.cos(a), y + q * 1.5 * math.sin(a), 0, rx=.12 * math.sin(a), ry=.12 * math.cos(a)); m.cyl(.22 * s, .3 * s, h, c, F @ at(z=h / 2), n=9, slot=slot, top=c2); m.cyl(.2 * s, .2 * s, .03, INK, F @ at(z=h + .01), n=9, slot=slot)
    else: m.rock(.95 * s, c, at(x, y, .35 * s, s=(1.1, 1, .8)), slot=slot, rough=.18, sub=2, seed=seed, top=c2); [m.rock(.22 * s, c2, at(x + .8 * s * math.cos(i * 1.3), y + .8 * s * math.sin(i * 1.3), .55 * s), slot=slot, rough=.1, seed=i) for i in range(5)]


def alga(m, x, y, h, seed, slot="leaf"):
    r = random.Random(seed)
    for k in range(3):
        a = k * 2.1 + r.random(); p0 = V((x + .3 * math.cos(a), y + .3 * math.sin(a), -.1)); pr = None; L = h * r.uniform(.7, 1.1); c = mix(rgb("2f8a5a"), rgb("8ad85a"), r.random())
        for i in range(9): t = i / 8; p = p0 + V((.45 * math.sin(t * 5 + a) * t, .45 * math.cos(t * 4 + a) * t, L * t)); w = V((math.cos(a), math.sin(a), 0)) * (.3 * math.sin(math.pi * min(1, .15 + t * .85))); row = (p - w, p + w); pr and m.face((pr[0], pr[1], row[1], row[0]), c, slot, .12); pr = row


def concha(m, F, s, c, slot="prop", abre=.5):
    for q in (0, 1):
        G = F @ at(rx=(-abre if q else .0)) @ at(s=(s, s, s if q else -s * .55))
        for i in range(9): a, b = math.pi * (.06 + .88 * i / 9), math.pi * (.06 + .88 * (i + 1) / 9); f = lambda t, h, l: V((l * math.cos(t), -l * math.sin(t), h)); k = c if i % 2 else mix(c, W, .4); m.face([G @ f(a, .05, 0.02), G @ f(a, .5, .62), G @ f(b, .5, .62), G @ f(b, .05, .02)][:: 1 if q else -1], k, slot); m.face([G @ f(a, .5, .62), G @ f(a, .12, 1.15), G @ f(b, .12, 1.15), G @ f(b, .5, .62)][:: 1 if q else -1], k, slot); m.face([G @ f(a, .02, .02), G @ f(a, .1, 1.12), G @ f(b, .1, 1.12), G @ f(b, .02, .02)][:: -1 if q else 1], rgb("ffe0ec"), slot)


def columna_m(m, x, y, h, seed, roto=True):
    r = random.Random(seed); m.box((1.9, 1.9, .4), MA, at(x, y, .2), slot="prop", bev=.08, top=MA2); n = int(h / 1.05)
    for i in range(n): m.cyl(.68, .66, 1.02, mix(MA, MA2, r.random()), at(x, y, .9 + 1.05 * i, rz=i * .2), n=12, slot="prop", bev=.05, top=MA2)
    if not roto: m.box((1.9, 1.9, .5), MA2, at(x, y, .65 + 1.05 * n), slot="prop", bev=.1); [m.ring(.42, .15, MA, at(x + s * .8, y, .5 + 1.05 * n, rx=1.571), slot="prop", n=12) for s in (-1, 1)]
    for i in range(4): a = r.uniform(0, TAU); m.rock(.16, CO[i], at(x + .7 * math.cos(a), y + .7 * math.sin(a), r.uniform(.5, h * .8)), slot="prop", rough=.2)


def suelo_mar(m, R, seed, c1, c2, dibujo):
    r = random.Random(seed); NS, NR = 64, 12
    for i in range(NR):
        for j in range(NS):
            r0, r1 = R * 1.05 * i / NR, R * 1.05 * (i + 1) / NR; a, b = j * TAU / NS, (j + 1) * TAU / NS; f = lambda q, t: V((q * math.cos(t), q * math.sin(t), 0)); c = mix(c1, c2, .5 + .7 * noise.noise(V((r1 * math.cos(a) * .16, r1 * math.sin(a) * .16, seed)))); m.face((f(r0, a), f(r1, a), f(r1, b), f(r0, b)) if i else (f(0, 0), f(r1, a), f(r1, b)), c, "ground", .02)
    for k in range(1, 9):  # worn mosaic, more broken towards the rim
        q = k * 1.25; nn = max(8, int(TAU * q / 1.15))
        for i in range(nn):
            if r.random() < (k - 3) * .11: continue
            a = (i + .5 * (k % 2)) * TAU / nn; m.box((1.16, TAU * q / nn * .93, .1), dibujo[k % len(dibujo)] if i % 2 or k < 3 else mix(MA, MA2, r.random()), at(q * math.cos(a), q * math.sin(a), .01, rz=a), slot="ground", bev=.03, var=.07)
    m.cyl(.62, .62, .12, CO[3], at(z=.02), n=5, slot="ground", bev=.03)


def borde_m(m, R, gates, seed, out, dens=26):
    r = random.Random(seed)
    for i in range(dens):
        a = i * TAU / dens + r.uniform(-.04, .04)
        if near(a, gates, 3.6 / R): continue
        x, y = (R + 1.0) * math.cos(a), (R + 1.0) * math.sin(a); m.rock(r.uniform(.8, 1.4), mix(MA3, rgb("5a6a8a"), r.random()), at(x, y, .1, s=(1, 1.2, .9), rz=a), slot="prop", rough=.3, sub=2, seed=i, top=mix(MA, ARE, .5)); coral(m, x + .9 * math.cos(a), y + .9 * math.sin(a), r.uniform(.8, 1.35), i, seed * 3 + i)
        if i % 3 == 0: alga(m, (R + 2.6) * math.cos(a + .08), (R + 2.6) * math.sin(a + .08), r.uniform(3, 6), i)
    for g0 in gates:  # brass ring where the tube begins
        F = at((R + .55) * math.cos(g0), (R + .55) * math.sin(g0), 0, rz=g0 + math.pi / 2)
        for k in range(13): t = math.pi * k / 12; m.box((1.02, .9, .55), rgb("c8923a") if k % 2 else GOLD, F @ at(3.4 * math.cos(t), 0, .2 + 4.9 * math.sin(t), ry=-t + math.pi / 2), slot="prop", bev=.08); (m.rock(.16, rgb("8ff8ff"), F @ at(3.4 * math.cos(t), -.5, .2 + 4.9 * math.sin(t)), slot="glow", rough=0) if k % 3 == 0 else None)


def farol(m, x, y, out, c="8ff0ff", h=3.4):
    m.cyl(.14, .1, h, rgb("8a6a3a"), at(x, y, h / 2), n=7, slot="prop"); m.ring(.4, .06, GOLD, at(x, y, h + .35), slot="prop", n=12); m.rock(.36, rgb(c), at(x, y, h + .35), slot="glow", rough=0, sub=2); m.cyl(.34, .1, .2, GOLD, at(x, y, h + .8), n=8, slot="prop"); out["luces"].append([*g(x, y, h), c, 11])


def zona(name, seed, gates, floor, dibujo, props, fo, be):
    R = Z[name]["s"][1]; m = Mesh(seed); out = dict(luces=[], col=[], cupula=R + 3.4); P = lambda a, q: (q * math.cos(a), q * math.sin(a)); solid = lambda x, y, q, h=5: out["col"].append([*g(x, y), q, h])
    suelo_mar(m, R, seed, *floor, dibujo); borde_m(m, R, gates, seed, out); props(m, out, solid, P); finish(m, name, out, *fo, *be)


def mar1():
    q0 = way("mar1", "mar2")
    def props(m, out, solid, P):
        for i, (a, h) in enumerate(((q0 + .55, 6), (q0 - .55, 5.2), (q0 + 2.5, 3), (q0 - 2.45, 6.4), (q0 + math.pi, 2.2))): x, y = P(a, 16.8); columna_m(m, x, y, h, i, h < 5); solid(x, y, 1.0)
        # Fountain of a giant clam, fallen colossus with a trident, market barrels.
        x, y = P(q0 + 2.95, 11.6); concha(m, at(x, y, .7, rz=q0 + 2.95 - 1.571), 2.6, CO[0]); m.rock(.62, W, at(x, y, 1.0), slot="glow", rough=0, sub=2); solid(x, y, 2.0, 2); out["luces"].append([*g(x, y, 2.4), "ffd0e8", 9])
        x, y = P(q0 - 1.95, 16.2); F = at(x, y, 0, rz=q0 - .5); m.rock(1.5, MA, F @ at(z=1.0, s=(1, .95, 1.15)), slot="prop", rough=.03, sub=2, top=MA2); m.box((.5, .5, .7), MA, F @ at(y=-1.4, z=1.0), slot="prop", bev=.15); [m.box((.6, .15, .16), MA3, F @ at(s * .6, -1.3, 1.5), slot="prop", bev=.03) for s in (-1, 1)]; [m.rock(.45, MA2, F @ at(.9 * math.cos(i * .7 + 3.6), -1.0, .3 + .1 * (i % 2)), slot="prop", rough=.2, seed=i) for i in range(6)]; [m.cyl(.22, .02, .8, GOLD, F @ at(1.2 * math.cos(i * TAU / 7), 1.0 * math.sin(i * TAU / 7) + .1, 2.3), n=4, slot="prop") for i in range(7)]; solid(x, y, 1.9)
        for a in (q0 + 1.15, q0 - 1.3, q0 + 2.05): farol(m, *P(a, 17.4), out); solid(*P(a, 17.4), .4)
        for k in range(4): x, y = P(q0 + 1.62 + .1 * (k % 3), 17.0 - .7 * (k // 3)); barrel(m, x, y, 0); solid(x, y, .5, 1.2)
        for a in (q0 + .85, q0 - 1.0): x, y = P(a, 17.6); concha(m, at(x, y, .3, rz=a - 1.571), 1.3, CO[2]); solid(x, y, 1.2, 1.5)
    zona("mar1", 61, [q0], (ARE, ARE2), (CO[4], MA, rgb("3a78b0"), MA2), props, (q0 + 1.75, 10.5), (q0 - 1.15, 10.2))


def mar2():
    a0, q0 = way("mar2", "mar1"), way("mar2", "mar3")
    def props(m, out, solid, P):
        # The cathedral: ribs of a whale, organ of tube corals.
        BO = rgb("efe8d6")
        for i in range(5):
            y0 = -11 + 5.5 * i
            for s in (-1, 1):
                pr = None
                for k in range(9): t = k / 8; p = V((s * (16.2 - 9.5 * t ** 2.1), y0, -.2 + 9.6 * math.sin(t * 1.35))); p = at(rz=q0 - math.pi / 2) @ p; (lambda d: m.cyl(.42 * (1 - .55 * (k - 1) / 8), .42 * (1 - .55 * k / 8), d.length * 1.06, BO, Matrix.Translation((p + pr) / 2) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=8, slot="prop", top=W))(p - pr) if pr else None; pr = p
                b = at(rz=q0 - math.pi / 2) @ V((s * 16.2, y0, 0)); solid(b.x, b.y, .7)
        for i, (a, c) in enumerate(((a0 + 1.0, 2), (a0 - .9, 0), (q0 + .85, 1), (q0 - .8, 4))): x, y = P(a, 16.6); coral(m, x, y, 1.7, c, 4 * i); solid(x, y, .9)
        for a, c in ((a0 + .6, "ffb0e0"), (a0 - .55, "8ff0ff"), (q0 + .5, "c8a0ff"), (q0 - .48, "8ff0ff")): farol(m, *P(a, 17.0), out, c); solid(*P(a, 17.0), .4)
        for i in range(7): x, y = P(a0 + 1.45 + .09 * i, 16.9); h = 2.2 + 1.8 * math.sin(i * .5 + .4); m.cyl(.36, .42, h, CO[2], at(x, y, h / 2), n=9, slot="prop", top=mix(CO[2], W, .5)); solid(x, y, .5) if i % 2 == 0 else None
    zona("mar2", 62, [a0, q0], (rgb("9c8cb8"), rgb("cfc0dc")), (CO[2], rgb("6a5ab8"), MA2, CO[0]), props, (q0 + 1.6, 9.8), (q0 - 1.2, 9.6))


def mar3():
    a0, q0 = way("mar3", "mar2"), way("mar3", "mar4")
    def props(m, out, solid, P):
        # A galleon broken in two, its cargo all over the place.
        for s, a in ((1, q0 + 1.5), (-1, q0 - 1.75)):
            x, y = P(a, 17.0); F = at(x, y, 0, rz=a + (0 if s > 0 else math.pi) + 1.571, rx=.16)
            for k in range(8):  # ribs and planks
                t = k / 7; w = 2.7 * math.sin(.5 + 1.2 * (1 - t)); m.box((.35, w * 2, .35), WD, F @ at(-4 + 1.15 * k, 0, .25), slot="prop", bev=.06)
                for q in (-1, 1): [m.box((1.3, .26, 1.0), mix(WD, WD2, (j + k) % 2 * .6), F @ at(-4 + 1.15 * k, q * (w + .22 * j), .6 + .95 * j, rx=-q * .2), slot="prop", bev=.05) for j in range(3) if not (q == s and j == 2 and k % 3 == 1)]
            m.cyl(.3, .2, 8.5, WD2, F @ at(-.5, 0, 4.2, ry=.18 * s), n=8, slot="prop"); m.box((.16, 4.6, .16), WD, F @ at(-.2 + s * .5, 0, 6.2), slot="prop", bev=.03); m.face([F @ V(p) for p in ((-.1, -2.1, 6.1), (-.1, 2.1, 6.1), (.5, 1.4, 3.4), (.6, -1.7, 3.9))], CRE, "prop"); m.face([F @ V(p) for p in ((.6, -1.7, 3.9), (.5, 1.4, 3.4), (-.1, 2.1, 6.1), (-.1, -2.1, 6.1))], CRE, "prop")
            for q in (-3, 0, 3): b = F @ V((q, 0, 0)); solid(b.x, b.y, 2.6)
        for i, a in enumerate((a0 + .75, q0 + .62, q0 - .7)): coins(m, *P(a, 17.0), 0, 1.3, i); solid(*P(a, 17.0), 1.6, 1.5)
        for i, a in enumerate((a0 - .75, a0 - .95)): x, y = P(a, 17.0); m.cyl(.36, .3, 2.0, rgb("3a4a5a"), at(x, y, .6, ry=1.4, rz=a), n=12, slot="prop", bev=.05); m.ring(.33, .07, rgb("5a6a7a"), at(x, y, .6, rz=a) @ at(ry=1.4) @ at(z=1.0), slot="prop", n=12); solid(x, y, 1.0, 1.4)
        for a in (a0 + .48, a0 - .5, q0 + .4, q0 - .42): farol(m, *P(a, 17.8), out, "ffd890"); solid(*P(a, 17.8), .4)
    zona("mar3", 63, [a0, q0], (rgb("a89478"), rgb("d8c8a0")), (WD2, rgb("5a8a98"), ARE2, rgb("3a6a88")), props, (q0 + 2.45, 10.0), (q0 - .95, 11.6))


def mar4():
    a0 = way("mar4", "mar3")
    def props(m, out, solid, P):
        # The plughole: tiles running down to a dark pool, with the chain and the plug beside it.
        m.cyl(6.4, 6.4, .14, rgb("0c2438"), at(z=.05), n=40, slot="ground"); m.ring(6.6, .5, GOLD, at(z=.0), slot="prop", n=44, m=8)
        for i in range(12): a = i * TAU / 12; m.box((2.2, .5, .1), rgb("c8923a"), at(5.2 * math.cos(a), 5.2 * math.sin(a), .1, rz=a), slot="ground", bev=.03)
        x, y = P(a0 + 2.3, 19.4); m.cyl(3.0, 2.5, 1.6, rgb("e8506a"), at(x, y, .9, rx=.25), n=26, slot="prop", bev=.18, top=rgb("ff8a9a")); m.ring(.7, .17, GOLD, at(x, y, 2.3, rx=1.571), slot="prop", n=14); solid(x, y, 2.9, 2)
        for i in range(9): m.ring(.42, .12, GOLD, at(x - 1.4 - .75 * i, y - .5 - .2 * i, .2, rx=1.571 * (i % 2), rz=.3), slot="prop", n=10, m=5)
        for i, a in enumerate((a0 + .65, a0 - .7, a0 + 1.4, a0 - 1.55, a0 - 2.3, a0 + 3.0)): x, y = P(a, 20.4); columna_m(m, x, y, 5 + 2 * (i % 2), i, i % 2 == 0); solid(x, y, 1.1)
        for a, c in ((a0 + 1.0, "ff9ad0"), (a0 - 1.1, "8ff0ff"), (a0 - 1.95, "ff9ad0"), (a0 + 2.75, "8ff0ff")): farol(m, *P(a, 20.6), out, c, 4.4); solid(*P(a, 20.6), .4)
        for i, a in enumerate((a0 - 2.65, a0 + 1.75)): coins(m, *P(a, 19.8), 0, 1.5, i); solid(*P(a, 19.8), 1.8, 1.5)
    zona("mar4", 64, [a0], (rgb("3a6a90"), rgb("6aa0b8")), (rgb("4aa8c8"), MA2, rgb("2a5a98"), CO[4]), props, (a0 + .6, 16.0), (a0 + math.pi - .95, 14.2))


RUTA = json.loads((ROOT / "art" / "mar_ruta.json").read_text()) if (ROOT / "art" / "mar_ruta.json").exists() else []
FONDO = -34.0


def alt_f(x, y):
    q = min(math.hypot(x - Z[k]["c"][0], y + Z[k]["c"][2]) for k in ("mar1", "mar2", "mar3", "mar4")); return FONDO + 15 * noise.noise(V((x * .011, y * .011, 3))) + 5 * noise.noise(V((x * .035, y * .035, 6))) + 40 * max(0, (math.hypot(x, y - 130) - 210) / 130) ** 1.5


def mar_mundo():
    m = Mesh(1); r = random.Random(5); w = Suave(); out = dict(luces=[]); N = 110; rows = []
    for i in range(N): x = -270 + 540 * i / (N - 1); rows.append([V((x, -140 + 540 * j / (N - 1), alt_f(x, -140 + 540 * j / (N - 1)))) for j in range(N)])
    w.grid(rows, lambda p: mix(mix(rgb("3a6a80"), rgb("8ab0a0"), (p.z - FONDO + 12) / 30), ARE, .25), closed=False); w.build("fondo", "ground")
    libre = lambda x, y, d: all(math.hypot(x - u, y - v) > d for u, v in RUTA) and all(math.hypot(x - Z[k]["c"][0], y + Z[k]["c"][2]) > Z[k]["s"][1] + d + 4 for k in ("mar1", "mar2", "mar3", "mar4"))
    # Every dome sits on a pillar of rock.
    for k in ("mar1", "mar2", "mar3", "mar4"):
        c = B(k); R = Z[k]["s"][1] + 4.2; sv = Suave(); pr = [(R, c.z - .4), (R * 1.02, c.z - 2.5), (R * .8, c.z - 9), (R * .55, c.z - 18), (R * .62, c.z - 32), (R * .95, FONDO - 12)]; sv.torno(c.x, c.y, pr, lambda p: mix(rgb("6a7a98"), rgb("2f4a68"), (c.z - p.z) / 34), N=40, rough=.13, seed=len(k) + int(c.x)); sv.build("pie_" + k, "roca")
        for i in range(26): a = i * TAU / 26; coral(m, c.x + (R - .4) * math.cos(a), c.y + (R - .4) * math.sin(a), 1.2, i, i + 7, "solid") if False else None
    # The drowned city: towers with lit windows, temples, arches; and forests of giant kelp.
    n = 0
    for i in range(400):
        if n > 46: break
        x, y = r.uniform(-150, 170), r.uniform(-60, 330)
        if not libre(x, y, 13): continue
        n += 1; z = alt_f(x, y) - 1.5; h = r.uniform(14, 40); q = r.uniform(3.2, 6); F = at(x, y, z, rz=r.uniform(0, 1.5), rx=r.uniform(-.09, .09), ry=r.uniform(-.09, .09)); c = mix(rgb("5a88a0"), rgb("9ac8c8"), r.random())
        if i % 3 == 0:
            for j in range(int(h / 6)): m.box((q * 2 * (1 - .07 * j), q * 2 * (1 - .07 * j), 5.8), mix(c, MA3, .3 * (j % 2)), F @ at(z=3 + 6 * j), bev=.2, top=MA2); [m.box((.9, .2, 2.0), rgb(("ffd890", "8ff0ff")[(j + a) % 2]), F @ at(z=3 + 6 * j, rz=a * math.pi / 2) @ at(s * q * .4, -q * (1 - .07 * j) - .05, 0), slot="glow", bev=.04) for a in range(4) for s in (-1, 1) if r.random() < .6]
            m.cyl(q * 1.25, .1, q * 1.7, CO[i % 5], F @ at(z=6 * int(h / 6) + q * .85, rz=.785), n=4, top=mix(CO[i % 5], W, .3))
        elif i % 3 == 1:
            for sx in (-1, 0, 1): [m.cyl(1.1, 1.0, 12, c, F @ at(sx * 6, sy * 5, 6), n=10, top=MA2) for sy in (-1, 1)]
            m.box((17, 13.5, 1.6), MA2, F @ at(z=12.6), bev=.2); [m.face([F @ V(p) for p in ((-8.2, s * 6.2, 13.4), (8.2, s * 6.2, 13.4), (0, s * 6.2, 17.5))][:: -s], c) for s in (-1, 1)]; m.box((9.6, 13, .7), CO[4], F @ at(-4.2, 0, 15.6, ry=-.46), bev=.1); m.box((9.6, 13, .7), CO[4], F @ at(4.2, 0, 15.6, ry=.46), bev=.1)
        else: m.cyl(q, q * .85, h, c, F @ at(z=h / 2), n=14, bev=.2, top=MA2); m.rock(q * 1.0, rgb("e8c86a"), F @ at(z=h, s=(1, 1, .8)), rough=0, sub=2, top=rgb("fff0a8")); [m.box((.2, .8, 1.8), rgb("ffd890"), F @ at(z=5 + 5 * j, rz=j * 1.3) @ at(x=q * .94), slot="glow", bev=.04) for j in range(int(h / 5.5))]
    n = 0
    for i in range(700):
        if n > 85: break
        x, y = r.uniform(-120, 140), r.uniform(-50, 310)
        if not libre(x, y, 6): continue
        n += 1; z = alt_f(x, y) - 1; h = r.uniform(14, 38); pr = None; c = mix(rgb("1f6a58"), rgb("6ac86a"), r.random()); a = r.uniform(0, 3)
        for k in range(12):
            t = k / 11; p = V((x + 1.6 * math.sin(t * 6 + i), y + 1.6 * math.cos(t * 5 + i), z + h * t)); d = V((math.cos(a), math.sin(a), 0)) * .25; row = (p - d, p + d); pr and m.face((pr[0], pr[1], row[1], row[0]), c, "leaf"); pr = row
            if k: s = (-1) ** k; e = V((math.cos(a + .8 * k), math.sin(a + .8 * k), 0)) * 2.4; m.face([p, p + e * .5 + V((0, 0, .9)), p + e + V((0, 0, .2)), p + e * .5 - V((0, 0, .3))], mix(c, rgb("b8f07a"), .3), "leaf", .15)
    m.build("entorno")
    def tubo(k, a, b):
        p, q = B(a), B(b); d = q - p; h = V((d.x, d.y, 0)).normalized(); A = p + h * (Z[a]["s"][1] - .7); C = q - h * (Z[b]["s"][1] - .7); m = Mesh(30 + k); F = Matrix.Translation(A) @ (C - A).to_track_quat("X", "Z").to_matrix().to_4x4(); LL = (C - A).length
        for i in range(int(LL / 1.05)): m.box((1.0, 5.4, .2), mix(MA, MA2, r.random()), F @ at(.55 + 1.05 * i, 0, -.07), slot="ground", bev=.04); m.box((1.0, 1.2, .06), CO[4] if i % 2 else CO[3], F @ at(.55 + 1.05 * i, 0, .04), slot="ground", bev=.01)
        for i in range(int((LL - 3) / 2.6) + 1):
            G = F @ at(1.8 + 2.6 * i, 0, 0, rz=math.pi / 2); [m.box((.72, .3, .26), GOLD if i % 2 else rgb("c8923a"), G @ at(3.15 * math.cos(math.pi * j / 14), 0, 4.6 * math.sin(math.pi * j / 14), ry=-math.pi * j / 14 + math.pi / 2), slot="prop", bev=.04) for j in range(15)]
        for i in range(12): a0, a1 = math.pi * i / 12, math.pi * (i + 1) / 12; f = lambda x, t: F @ V((x, 3.15 * math.cos(t), 4.6 * math.sin(t))); m.face([f(1, a0), f(LL - 1, a0), f(LL - 1, a1), f(1, a1)], W, "vidrio", 0)
        m.build(f"paso{k}", ao=.4, dist=2)
    tubo(1, "mar1", "mar2"); tubo(2, "mar2", "mar3"); p, q = B("mar3"), B("mar4"); d = V((q.x - p.x, q.y - p.y, 0)).normalized(); m = Mesh(40); F = Matrix.Translation(q - d * 22.7) @ at(rz=math.atan2(-d.y, -d.x))
    for i in range(9): m.box((1.2, 5.4, .45), mix(MA, MA2, r.random()), F @ at(.5 + 1.24 * i, 0, -.22), slot="ground", bev=.06); m.box((1.2, 1.2, .1), CO[4] if i % 2 else CO[3], F @ at(.5 + 1.24 * i, 0, .0), slot="ground", bev=.02)
    for s in (-1, 1): [coral(m, *(F @ V((1.5 + 3 * i, s * 2.7, 0))).xy, .7, i + (s > 0), 4 * i + 3) for i in range(0)]
    [m.cyl(1.5, 1.2, 3.0, mix(MA3, MA, .4 * (i % 2)), F @ at(8.4, 0, -1.9 - 3.0 * i), n=12, bev=.12) for i in range(12)]; m.build("paso3", ao=.4, dist=2)
    m = Mesh(41); m.cyl(2.75, 2.75, .4, rgb("a87a32"), at(z=2.45, rx=1.571), n=26, bev=.08)  # brass hatch
    for s in (-1, 1): G = at(z=2.45, rz=0 if s < 0 else math.pi) @ at(y=-.24); m.ring(2.3, .16, GOLD, G @ at(rx=1.571), n=28); m.ring(.8, .13, rgb("e8506a"), G @ at(y=-.25, rx=1.571), n=18); [m.box((1.6, .12, .14), rgb("e8506a"), G @ at(y=-.25, ry=a), bev=.03) for a in (0, 1.047, 2.094)]; [m.rock(.17, GOLD, G @ at(2.3 * math.cos(i * TAU / 12), -.1, 2.3 * math.sin(i * TAU / 12)), rough=0) for i in range(12)]; m.rock(.25, rgb("8ff8ff"), G @ at(y=-.3), slot="glow", rough=0)
    m.box((5.4, .3, 2.4), rgb("8a6428"), at(z=1.2), bev=.08); m.build("reja", ao=.4, dist=.6); export("mar_mundo.glb"); (ROOT / "models" / "mar_mundo.json").write_text(json.dumps(out))



def piezas():
    Y, Y2 = rgb("ffb02e"), rgb("ffe28a"); LAT, LAT2 = rgb("b8863a"), rgb("e8c070")
    # Puffer: a balloon with prickles.
    m = Mesh(1); m.rock(.68, Y, at(z=.45), rough=.02, sub=2, top=Y2); m.rock(.5, W, at(y=-.1, z=.22, s=(1.15, 1.15, .8)), rough=0, sub=2)
    for i in range(26):
        z = 1 - 2 * (i + .5) / 26; q = math.sqrt(1 - z * z); d = V((q * math.cos(i * 2.4), q * math.sin(i * 2.4), z))
        if d.y < -.72: continue
        m.cyl(.07, .003, .26, rgb("fff4d8"), Matrix.Translation(V((0, 0, .45)) + d * .76) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=4)
    [eye2(m, q * .28, -.55, .62, 1.1, "ffffff") for q in (-1, 1)]; m.ring(.13, .05, rgb("ff7a6a"), at(y=-.68, z=.32, rx=1.571), n=10); m.box((.05, .3, .42), rgb("ff8a3a"), at(y=.78, z=.45), bev=.02); m.build("gl_cuerpo", ao=.3, dist=.4)
    m = Mesh(2); [m.box((.34 - .06 * i, .05, .13), rgb("ff8a3a") if i % 2 else Y2, at(-.18 * 1, .06 * i, .12 - .12 * i), bev=.02) for i in range(3)]; m.build("gl_aleta")
    # Old deep-sea diver nobody is left inside of.
    T, T2 = rgb("5a7a6a"), rgb("88a890")
    m = Mesh(3); m.cyl(.44, .5, .85, T, at(z=.38), n=11, bev=.08, top=T2); m.cyl(.52, .46, .18, LAT, at(z=.82), slot="metal", n=14, bev=.04); m.cyl(.51, .51, .14, rgb("4a3a30"), at(z=.12), n=11); m.box((.24, .1, .2), LAT, at(y=-.5, z=.12), slot="metal", bev=.03); [m.cyl(.17, .17, .7, LAT, at(q * .2, .46, .45), slot="metal", n=10, bev=.05, top=LAT2) for q in (-1, 1)]; m.build("bz_cuerpo", ao=.4, dist=.4)
    m = Mesh(4); m.rock(.5, LAT, at(z=.34), slot="metal", rough=0, sub=2, top=LAT2); m.cyl(.3, .3, .16, LAT2, at(y=-.42, z=.36, rx=1.571), slot="metal", n=14, bev=.03); m.cyl(.23, .23, .1, rgb("7dffd0"), at(y=-.48, z=.36, rx=1.571), slot="glow", n=14); [m.box((.03, .06, .46), LAT2, at(q, -.54, .36), slot="metal", bev=0) for q in (-.08, .08)]; [m.cyl(.15, .15, .12, rgb("7dffd0"), at(q * .46, 0, .38, ry=1.571), slot="glow", n=10) for q in (-1, 1)]; m.cyl(.1, .14, .16, LAT, at(z=.86), slot="metal", n=8); alga(m, .2, .25, .7, 3, "solid"); m.build("bz_cabeza", ao=.3, dist=.3)
    m = Mesh(5); m.cyl(.17, .16, .52, T, at(z=-.26), n=8, bev=.03, top=T2); m.cyl(.19, .19, .1, LAT, at(z=-.5), slot="metal", n=9); m.rock(.19, rgb("6a4a3a"), at(z=-.62), rough=.05, sub=2); m.build("bz_brazo", ao=.3, dist=.3); m = Mesh(6); m.cyl(.21, .19, .4, T, at(z=-.18), n=8, bev=.03); m.box((.36, .56, .24), rgb("4a4a5c"), at(y=-.08, z=-.44), bev=.07, top=IR2); m.build("bz_pierna", ao=.3, dist=.3)
    m = Mesh(7); m.box((.12, 1.0, .16), WD, bev=.03); m.cyl(.05, .05, .9, IR2, at(y=-.8, rx=1.571), n=6); m.cyl(.16, .01, .34, LAT2, at(y=-1.35, rx=1.571), slot="metal", n=4); m.box((.08, .16, .28), WD, at(y=.2, z=-.16, rx=.3), bev=.02); m.build("bz_arpon")
    # Jellyfish: bell and eight ribbons, both glowing.
    m = Mesh(8); P1, P2 = rgb("c86aff"), rgb("ffb0f4"); pr = None
    for i in range(8):
        t = i / 7; q = .78 * math.sin(t * 1.72) + .001; z = .85 * math.cos(t * 1.55) + .1; row = [V((q * (1 + .05 * math.cos(8 * a)) * math.cos(a), q * (1 + .05 * math.cos(8 * a)) * math.sin(a), z)) for a in [j * TAU / 24 for j in range(24)]]
        if pr: [m.face((pr[j], row[j], row[(j + 1) % 24], pr[(j + 1) % 24]), mix(P2, P1, t + .15 * (j % 3 == 0)), "crystal", .04) for j in range(24)]
        pr = row
    [m.rock(.09, W, at(.45 * math.cos(i * TAU / 6), .45 * math.sin(i * TAU / 6), .66), slot="glow", rough=0) for i in range(6)]; m.rock(.3, P2, at(z=.35), slot="glow", rough=.15, sub=2); [eye2(m, q * .24, -.7, .3, .9, "ffffff") for q in (-1, 1)]; m.build("md_campana")
    m = Mesh(9)
    for k in range(8):
        a = k * TAU / 8; pr = None
        for i in range(9): t = i / 8; q = .5 - .16 * t + .1 * math.sin(t * 9 + k); p = V((q * math.cos(a), q * math.sin(a), -1.25 * t)); l = V((-math.sin(a), math.cos(a), 0)) * (.075 * (1 - .7 * t)); row = (p - l, p + l); pr and (m.face((pr[0], pr[1], row[1], row[0]), mix(P2, P1, t), "glow"), m.face((row[0], row[1], pr[1], pr[0]), mix(P2, P1, t), "glow")); pr = row
    m.build("md_hilos")
    # Piranha.
    R1_, R2_ = rgb("e0445a"), rgb("3a5a88"); m = Mesh(10); m.rock(.46, R2_, at(z=.05, s=(.62, 1.15, .95)), rough=.03, sub=2, top=rgb("6a8ac0")); m.rock(.4, R1_, at(y=-.08, z=-.1, s=(.62, 1.0, .75)), rough=.02, sub=2); [eye2(m, q * .2, -.38, .2, .9, "ffe45a") for q in (-1, 1)]; m.box((.4, .34, .1), R1_, at(y=-.5, z=-.24, rx=-.25), bev=.03); [m.cyl(.04, .002, .16, W, at(-.15 + .075 * i, -.6, -.13), n=4) for i in range(5)]; [m.cyl(.04, .002, .14, W, at(-.15 + .075 * i, -.56, -.02, rx=math.pi), n=4) for i in range(5)]; [m.box((.05, .34, .3), R1_, at(0, .66, s * .16 + .05, rx=s * .6), bev=.02) for s in (-1, 1)]; m.box((.05, .4, .26), R1_, at(y=.05, z=.5, rx=.3), bev=.02); m.build("pn_cuerpo", ao=.3, dist=.3)
    m = Mesh(11); [m.box((.5 - .1 * i, .16, .04), mix(rgb("e0445a"), W, .2 * i), at(.28, .15 * i - .1, 0, rz=.25 * i), bev=.01) for i in range(3)]; m.build("pn_ala")
    # Oyster turret: same rig as the jack-in-the-box.
    OS, OS2 = rgb("7a6a9a"), rgb("c0a8d8"); m = Mesh(12); m.rock(.85, OS, at(z=.35, s=(1.1, 1, .62)), rough=.22, sub=2, top=OS2); m.cyl(.66, .7, .1, rgb("ffd8ea"), at(z=.78), n=16); [m.rock(.2, MA3, at(.85 * math.cos(i * 1.05), .85 * math.sin(i * 1.05), .1), rough=.3, seed=i) for i in range(6)]; m.build("ot_caja", ao=.4, dist=.4)
    m = Mesh(13); m.rock(.8, OS, at(y=-.7, z=.1, s=(1.05, 1, .42)), rough=.2, sub=2, top=OS2); m.cyl(.62, .66, .08, rgb("ffd8ea"), at(y=-.7, z=-.02), n=16); m.build("ot_tapa", ao=.3, dist=.3); m = Mesh(14); m.rock(.42, rgb("fff4fa"), at(z=.3), slot="crystal", rough=0, sub=3, top=W); [eye2(m, q * .16, -.36, .36, .9, "ff7ab0") for q in (-1, 1)]; m.box((.26, .06, .05), INK, at(y=-.4, z=.16, ry=.12), bev=.01); m.build("ot_cabeza"); m = Mesh(15); m.cyl(.16, .16, .32, rgb("ff9ab8"), n=9, bev=.04); m.build("ot_muelle")
    # Triton mask: an angry fish head with a fin crest.
    F1, F2 = rgb("2f8a88"), rgb("7ae0c0"); m = Mesh(16); m.rock(.7, F1, at(z=.5, s=(1, 1, .98)), rough=.03, sub=2, top=F2); m.rock(.42, F2, at(y=-.5, z=.26, s=(1.25, .8, .7)), rough=.02, sub=2); m.box((.72, .1, .06), INK, at(y=-.84, z=.24), bev=.01); [m.cyl(.045, .003, .16, W, at(-.27 + .11 * i, -.86, .31 if i % 2 else .18, rx=0 if i % 2 == 0 else math.pi), n=4) for i in range(6)]; [(m.rock(.2, W, at(q * .42, -.42, .72), rough=0, sub=2), m.rock(.12, rgb("ff5a3a"), at(q * .47, -.55, .73), slot="glow", rough=0)) for q in (-1, 1)]; [m.box((.06, .3, .62 - .09 * abs(i - 2)), CO[0], at(0, -.3 + .22 * i, 1.2 - .05 * abs(i - 2), rx=.35 - .15 * i), bev=.02) for i in range(5)]; [m.box((.05, .3, .4), CO[0], at(q * .74, .1 + .12 * k, .45, rz=q * .4, ry=q * .5), bev=.02) for q in (-1, 1) for k in range(2)]; m.cyl(.66, .74, .14, GOLD, at(z=.0), slot="metal", n=16); m.build("ms_pez", ao=.35, dist=.4)
    # Old Pinchbeard: hermit crab with a ship for a shell.
    C, C2 = rgb("e0503a"), rgb("ff9a6a"); m = Mesh(17); m.rock(.8, C, at(y=-.15, z=.1, s=(1.15, 1, .72)), rough=.05, sub=2, top=C2); [(m.cyl(.07, .06, .62, C, at(q * .3, -.72, .72, rx=.25, ry=q * .12), n=6), m.rock(.2, W, at(q * .34, -.8, 1.08), rough=0, sub=2), m.rock(.11, INK, at(q * .34, -.95, 1.08), rough=0)) for q in (-1, 1)]; [m.cyl(.13 - .012 * i, .02, .75 - .07 * abs(i - 3), rgb("f4ead8"), at(-.45 + .15 * i, -.92, -.28, rx=math.pi - .25, ry=.1 * (3 - i)), n=5) for i in range(7)]; m.box((.7, .1, .1), INK, at(y=-.93, z=.12), bev=.02); m.cyl(.5, .5, .1, INK, at(.1, -.62, 1.36, rx=-.12), n=3); m.cyl(.34, .4, .3, INK, at(.1, -.5, 1.42), n=10); m.rock(.09, W, at(.1, -.86, 1.42), rough=0); m.build("cr_cuerpo", ao=.4, dist=.5)
    m = Mesh(18)  # shell: the stern of a galleon
    for i in range(7): t = i / 6; q = 1.35 * math.sin(.55 + 1.35 * (1 - t)); [m.box((.5, .3, .36), mix(WD, WD2, r_), at(rz=a) @ at(0, 0, 0) @ at(q * 1.02, 0, .1 + .33 * i) @ at(rz=math.pi / 2), bev=.05, top=WD2) for a, r_ in [(k * TAU / 14 + .2 * (i % 2), ((k * 7 + i) % 5) / 5) for k in range(14)]]
    m.cyl(1.25, 1.1, 2.0, WD, at(z=1.0), n=12); m.cyl(1.25, 1.25, .16, GOLD, at(z=1.1), slot="metal", n=20); m.cyl(.1, .08, 1.9, WD2, at(z=3.0), n=7); [m.face(q, INK) for q in ([V((.0, 0, 3.85)), V((1.25, 0, 3.5)), V((0, 0, 3.05))], [V((0, 0, 3.05)), V((1.25, 0, 3.5)), V((0, 0, 3.85))])]; m.rock(.17, W, at(.42, 0, 3.48, s=(1, .5, 1)), rough=0, sub=2)
    for a in (0, 1.05, 2.1, 3.14, 4.19, 5.24): F0 = at(rz=a) @ at(y=-1.25, z=.82); m.cyl(.24, .2, .55, IR, F0 @ at(rx=1.571), n=12, bev=.04, top=IR2); m.cyl(.15, .15, .06, INK, F0 @ at(y=-.28, rx=1.571), n=10)
    [m.box((.34, .1, .3), rgb("ffd890"), at(rz=.52 + i * 1.05) @ at(y=-1.18, z=1.62), slot="glow", bev=.03) for i in range(6)]; m.build("cr_concha", ao=.4, dist=.6)
    m = Mesh(19); m.cyl(.17, .15, .6, C, at(y=-.25, rx=1.571), n=8, bev=.03); m.rock(.55, C, at(y=-.85, s=(.85, 1.15, .7)), rough=.05, sub=2, top=C2); m.cyl(.27, .02, .95, C2, at(-.2, -1.55, .0, rx=1.571, rz=-.2), n=6); m.cyl(.2, .02, .8, C, at(.24, -1.48, .0, rx=1.571, rz=.35), n=6); [m.cyl(.05, .01, .16, W, at(.02, -1.3 - .18 * i, .0, ry=1.571), n=4) for i in range(3)]; m.build("cr_pinza", ao=.3, dist=.4)
    m = Mesh(20); 
    for a, b, q0, q1 in ((V((0, 0, 0)), V((.7, 0, .42)), .12, .1), (V((.7, 0, .42)), V((1.25, 0, -.72)), .1, .02)): d = b - a; m.cyl(q0, q1, d.length, C, Matrix.Translation((a + b) / 2) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=6, top=C2)
    m.build("cr_pata")
    # Krakabloop.
    K1, K2, K3 = rgb("b83a8a"), rgb("f07ac0"), rgb("ffd0e8"); m = Mesh(21); prof = [(2.9, -1.2), (3.2, .2), (3.0, 1.6), (2.7, 2.7), (3.1, 3.9), (3.25, 5.0), (2.8, 6.1), (1.7, 6.9), (.05, 7.2)]; pr = None
    for i in range(33):
        t = i / 32 * (len(prof) - 1); k = min(int(t), len(prof) - 2); f = t - k; f = f * f * (3 - 2 * f); q = prof[k][0] + (prof[k + 1][0] - prof[k][0]) * f; z = prof[k][1] + (prof[k + 1][1] - prof[k][1]) * (t - k); row = [V((q * (1 + .03 * math.sin(5 * a + z)) * math.cos(a), q * .95 * math.sin(a) + max(0, z - 3) ** 1.5 * .13, z)) for a in [j * TAU / 32 for j in range(32)]]
        if pr:
            for j in range(32): c = mix(K1, K2, (z + 1) / 8); c = mix(c, K3, .7) if noise.noise(V((math.cos(j * TAU / 32) * 2.4, math.sin(j * TAU / 32) * 2.4, z * .7))) > .28 and z > 2.8 else c; m.face((pr[j], pr[(j + 1) % 32], row[(j + 1) % 32], row[j]), c, "solid", .02)
        pr = row
    [m.box((1.5, .4, .32), K1, at(s * 1.35, -2.75, 3.75, ry=s * .3), bev=.12) for s in (-1, 1)]; m.rock(.62, rgb("ffb84a"), at(0, -3.05, .95, s=(.95, .9, 1.1)), rough=.05, sub=2, top=rgb("ffe08a")); m.box((1.0, .5, .1), INK, at(0, -3.35, .85), bev=.03); [m.rock(.2, K3, at(3.05 * math.cos(a), 2.9 * math.sin(a), .1), rough=0) for a in [i * TAU / 16 for i in range(16)]]; m.cyl(.95, .75, .9, INK, at(.5, .9, 7.7, rx=-.2, ry=.15), n=18, bev=.06); m.cyl(1.5, 1.5, .14, INK, at(.45, .82, 7.25, rx=-.2, ry=.15), n=20); m.cyl(.97, .93, .2, CO[0], at(.47, .85, 7.42, rx=-.2, ry=.15), n=18); m.build("kr_cabeza", ao=.35, dist=1.2)
    m = Mesh(22); m.rock(.82, W, at(s=(1, .62, 1.1)), rough=0, sub=3); m.cyl(.44, .44, .1, rgb("ffd23a"), at(y=-.5, rx=1.571), n=20, slot="glow"); m.box((.62, .1, .2), INK, at(y=-.57), bev=.04); m.rock(.09, W, at(-.16, -.62, .2), slot="glow", rough=0); m.build("kr_ojo")
    m = Mesh(23); m.cyl(1.0, .92, 1.06, K1, n=12, bev=.0, top=K2); [(m.cyl(.3, .24, .16, K3, at(q * .42, -.86, z, rx=1.571 - .1), n=9), m.cyl(.15, .15, .05, K1, at(q * .42, -.95, z, rx=1.571), n=8)) for q in (-1, 1) for z in (-.26, .26)]; [m.rock(.2, K2, at(.8 * math.cos(a), .8 * math.sin(a), .1, s=(1, 1, .5)), rough=0) for a in (.6, 1.6, 2.5)]; m.build("kr_seg", ao=.25, dist=.5)
    m = Mesh(24); m.cyl(1.0, .75, .6, K1, at(z=-.2), n=12, top=K2); m.cyl(.75, .1, .7, K2, at(z=.44), n=12); m.rock(.18, K3, at(z=.8), rough=0); m.build("kr_punta")
    # Steps: giant shells, starfish, a turtle.
    def disco(name, R, k, seed):
        m = Mesh(seed); n = 18; pr = None
        for q, z in ((.01, 0), (R * .55, .02), (R * .98, -.02), (R * 1.03, -.2), (R * .6, -.75), (.05, -1.1)):
            row = [V((q * (1 + .045 * math.cos(9 * a)) * math.cos(a), q * (1 + .045 * math.cos(9 * a)) * math.sin(a), z)) for a in [j * TAU / n for j in range(n)]]
            if pr: [m.face((pr[j], row[j], row[(j + 1) % n], pr[(j + 1) % n]), (mix(CO[k], W, .55) if j % 2 else mix(CO[k], W, .2)) if z > -.1 else mix(CO[k], INK, .15), "solid", .04) for j in range(n)]
            pr = row
        m.rock(.3, rgb("bff8ff"), at(z=-1.2), slot="glow", rough=.1); [m.rock(.1 + .05 * (i % 2), W, at(R * .9 * math.cos(i * 1.9), R * .9 * math.sin(i * 1.9), .02), rough=.1) for i in range(5)]; m.build(name, ao=.35, dist=.5)
    disco("mar_s", 1.25, 0, 30); disco("mar_m", 1.75, 3, 31); disco("mar_l", 2.5, 4, 32); disco("mar_xl", 3.65, 2, 33)
    m = Mesh(25); m.cyl(.45, .4, 5.4, WD2, at(z=-.42, ry=1.571), n=10, bev=.05, top=mix(WD2, W, .25)); [m.cyl(.5, .5, .2, GOLD, at(x, 0, -.42, ry=1.571), slot="metal", n=12) for x in (-2, 0, 2)]; m.box((5.2, .7, .08), WD2, at(z=-.04), bev=.02); m.build("mar_viga", ao=.3)
    m = Mesh(26); m.cyl(.55, .75, .9, rgb("6a4a9a"), at(z=-1.0), n=12, bev=.06); m.cyl(1.25, 1.1, .5, CO[2], at(z=-.32), n=16, bev=.1, top=mix(CO[2], W, .4)); [m.cyl(.1, .06, .75, CO[0] if i % 2 else CO[1], at(1.15 * math.cos(i * TAU / 16), 1.15 * math.sin(i * TAU / 16), -.12, rz=i * TAU / 16) @ at(ry=.5), n=6, top=W) for i in range(16)]; m.build("mar_bote", ao=.3)
    m = Mesh(27); G1, G2 = rgb("4a9a5a"), rgb("9ae07a"); m.rock(2.3, rgb("8a6a3a"), at(z=-.95, s=(1.02, .84, .42)), rough=.02, sub=3, top=rgb("c89a4a")); m.cyl(2.0, 2.15, .3, rgb("b88a44"), at(z=-.16), n=18, bev=.06, top=rgb("dab060")); [m.cyl(.55, .55, .06, rgb("8a6a3a"), at(q * math.cos(a), q * math.sin(a), .0), n=6) for q, a in [(0, 0)] + [(1.2, i * TAU / 6) for i in range(6)]]
    m.rock(.62, G1, at(2.75, 0, -.72, s=(1.15, .9, .85)), rough=.03, sub=2, top=G2); [(m.rock(.13, INK, at(3.1, s * .42, -.55), rough=0), m.rock(.05, W, at(3.17, s * .47, -.48), slot="glow", rough=0), m.box((1.9, .85, .18), G1, at(1.0, s * 2.35, -.95, rz=-s * .6, rx=s * .2), bev=.08, top=G2), m.box((1.1, .6, .16), G1, at(-1.8, s * 1.5, -.95, rz=s * .7), bev=.07, top=G2)) for s in (-1, 1)]; m.build("mar_va", ao=.35, dist=.8)
    m = Mesh(28); m.rock(1.2, rgb("ffd0ea"), at(z=-.9), slot="crystal", rough=0, sub=3, top=W); m.ring(1.5, .16, GOLD, at(z=-.9), slot="metal", n=24); m.cyl(.2, .2, 1.6, GOLD, at(z=.4), slot="metal", n=8); m.rock(.4, rgb("8ff8ff"), at(z=1.4), slot="glow", rough=0, sub=2); m.build("mar_eje", ao=.2)
    m = Mesh(29); m.rock(.55, CO[3], at(z=.45), rough=.05, sub=2); [(m.cyl(.3 - .03 * k, .27 - .03 * k, .72, CO[0] if k % 2 else mix(CO[0], W, .4), at(s * (.6 + .66 * k), 0, .55, ry=s * 1.571), n=9, bev=.03), m.rock(.09, W, at(s * (.6 + .66 * k), -.24, .4), rough=0)) for s in (-1, 1) for k in range(5)]; m.build("mar_barre")
    m = Mesh(30); m.cyl(.9, .95, 1.98, MA3, at(z=-1), n=12, bev=.06, top=MA); [m.box((.14, .1, 1.7), MA, at(z=-1, rz=i * TAU / 8) @ at(y=-.93), bev=.02) for i in range(8)]; m.build("mar_pila", ao=.2)
    m = Mesh(31); m.cyl(.08, .08, 3.0, IR2, at(z=-1.5), n=6); m.cyl(.3, .3, .4, IR, at(rx=1.571), n=10); m.cyl(.13, .13, 1.6, IR, at(z=-3.6), n=8); m.box((1.3, .16, .16), WD, at(z=-2.95), bev=.03); [m.box((.22, .2, 1.0), IR, at(s * .45, 0, -4.25, ry=-s * 1.05), bev=.05, top=IR2) for s in (-1, 1)]; [m.cyl(.26, .01, .5, IR2, at(s * .95, 0, -3.92, ry=s * .3), n=4) for s in (-1, 1)]; m.rock(.24, IR, at(z=-4.45), rough=0); m.build("mar_trampa", ao=.2)
    m = Mesh(32)  # arch of coral with a shell on top
    for i in range(15): a = math.pi * (i / 14); m.rock(1.5, mix(CO[i % 5], MA, .55), at(7.2 * math.cos(a), 0, 8.4 * math.sin(a) - 1, s=(1, .9, 1.1)), slot="prop", rough=.3, sub=2, seed=i, top=MA2)
    for s in (-1, 1): m.cyl(1.4, 1.7, 12, MA3, at(s * 7.2, 0, -7), n=9, slot="prop", top=MA)
    concha(m, at(0, -.2, 7.8), 3.0, CO[0]); [coral(m, 7.2 * math.cos(a), 0, .01, 0, 3) for a in ()]; m.build("aro_mar", ao=.3)
    m = Mesh(33); m.cyl(.42, .36, .8, WD, at(z=.4), n=8, bev=.04); [m.ring(.42, .05, rgb("5a8a78"), at(z=z), n=14) for z in (.2, .6)]; m.box((.66, .66, .1), WD2, at(z=.8), bev=.03); m.rock(.16, CO[0], at(.2, -.2, .86), rough=.2); m.rock(.12, W, at(-.15, .1, .86), slot="glow", rough=0); m.build("rompe6", ao=.3)
    # Shell game.
    m = Mesh(34); 
    for i in range(12):
        a, b = math.pi * i / 12, math.pi * (i + 1) / 12; f = lambda t, q, z: V((q * math.cos(t), -q * math.sin(t), z)); c = CO[4] if i % 2 else mix(CO[4], W, .5); m.face([f(a, .1, .05), f(b, .1, .05), f(b, 1.6, .55), f(a, 1.6, .55)], rgb("ffe0ec")); m.face([f(a, .1, -.05), f(a, 1.65, .5), f(b, 1.65, .5), f(b, .1, -.05)], c); m.face([f(a, 1.6, .55), f(b, 1.6, .55), f(b, 1.65, .5), f(a, 1.65, .5)], W)
    m.box((.9, .4, .3), GOLD, at(y=.1, z=.1), slot="metal", bev=.06); m.rock(.9, ARE, at(y=-.7, z=-.35, s=(1.7, 1.2, .5)), rough=.1, sub=2); m.build("cj_base", ao=.3, dist=.4)
    m = Mesh(35)
    for i in range(12):
        a, b = math.pi * i / 12, math.pi * (i + 1) / 12; f = lambda t, q, z: V((q * math.cos(t), -q * math.sin(t), z)); c = CO[4] if i % 2 else mix(CO[4], W, .5); m.face([f(a, .1, .1), f(a, 1.0, .75), f(b, 1.0, .75), f(b, .1, .1)][::-1], c); m.face([f(a, 1.0, .75), f(a, 1.65, .5), f(b, 1.65, .5), f(b, 1.0, .75)][::-1], c); m.face([f(a, .1, .06), f(a, .98, .7), f(b, .98, .7), f(b, .1, .06)], rgb("ffe0ec")); m.face([f(a, .98, .7), f(a, 1.63, .48), f(b, 1.63, .48), f(b, .98, .7)], rgb("ffe0ec"))
    m.build("cj_tapa", ao=.2, dist=.3); m = Mesh(36); m.rock(.42, rgb("fffafc"), slot="crystal", rough=0, sub=3, top=W); m.rock(.12, W, at(-.15, -.3, .2), slot="glow", rough=0); m.build("perla")
    GO, G9 = GOLD, rgb("ffe08a")
    m = Mesh(37); m.cyl(.05, .05, 1.2, GO, at(z=-.05), slot="metal", n=8); [m.cyl(.045, .045, .4, GO, at(x, 0, .5), slot="metal", n=7) for x in (-.24, 0, .24)]; m.cyl(.045, .045, .5, GO, at(z=.32, ry=1.571), slot="metal", n=7); [m.cyl(.09, .005, .22, G9, at(x, 0, .78), slot="metal", n=5) for x in (-.24, 0, .24)]; m.rock(.1, CO[4], at(y=-.05, z=.3), slot="glow", rough=0); m.build("rel_6_1")
    m = Mesh(38); m.cyl(.34, .34, .82, rgb("a8e8d8"), n=14, slot="crystal"); m.cyl(.14, .32, .24, rgb("a8e8d8"), at(z=.5), n=14, slot="crystal"); m.cyl(.14, .14, .16, WD2, at(z=.66), n=10); m.box((.7, .12, .16), WD, at(z=-.1), bev=.04); m.box((.03, .3, .4), CRE, at(.02, 0, .16), bev=0); m.cyl(.02, .02, .5, WD, at(z=.1), n=4); m.build("rel_6_2")
    m = Mesh(39); m.rock(.5, W, at(s=(1, .92, 1)), slot="crystal", rough=0, sub=3); [m.ring(.52, .04, CO[k], at(rx=.6 * k, ry=.5), n=24) for k in (0, 1, 4)]; m.rock(.2, rgb("fff0a8"), slot="glow", rough=0, sub=2); m.build("rel_6_3")
    m = Mesh(40); Y = rgb("ffd02e"); m.rock(.42, Y, at(y=.06, z=-.12, s=(.95, 1.2, .8)), rough=.03, sub=2, top=rgb("ffe880")); m.rock(.29, Y, at(y=-.26, z=.3), rough=.02, sub=2, top=rgb("ffe880")); m.box((.26, .26, .08), rgb("ff7a2e"), at(y=-.6, z=.26), bev=.03); m.box((.44, .1, .2), rgb("4aa8ff"), at(y=-.5, z=.38), slot="crystal", bev=.05); m.ring(.3, .035, INK, at(y=-.24, z=.38), n=16); m.cyl(.035, .035, .62, CO[0], at(.36, -.2, .55), n=7); m.box((.2, .06, .06), CO[0], at(.28, -.35, .26), bev=.02); m.build("rel_6_4")
    export("mar.glb")


THEME = "mar"
if __name__ == "__main__": reset(); globals()[sys.argv[1]]()
