"""Map 5, the pyramid: python art/desierto.py pir1..pir4 | pir_mundo | piezas
An oasis at sunset, two halls and a hollow heart open to the night sky, and everything that naps inside."""
import sys
from pathlib import Path
_arg = sys.argv; sys.argv = ["x", "nada_"]
exec(compile((Path(__file__).parent / "mina.py").read_text(encoding="utf-8").rsplit('\nTHEME = "min"', 1)[0], str(Path(__file__).parent / "mina.py"), "exec")); sys.argv = _arg
Z.update({"pir1": dict(c=(0, 0, 0), s=("circ", 20)), "pir2": dict(c=(0, -3, -56), s=("rect", 15, 20)), "pir3": dict(c=(0, -6, -108), s=("circ", 19)), "pir4": dict(c=(0, -2, -250), s=("circ", 23))})
SA, SA2, SA3 = rgb("e6bd78"), rgb("f6dda6"), rgb("a8743f")
PI1, PI2, PI3 = rgb("d6ac6c"), rgb("efd19a"), rgb("8f6238")
TU, LA, RO, INK = rgb("2fb8b0"), rgb("2f5ab8"), rgb("c8503a"), rgb("2a1c2c")
PINT = (TU, LA, RO, GOLD)


def bell(m, x, y, z, a):
    F = at(x, y, z, rz=a); m.cyl(1.7, 1.55, .3, PI3, F, n=4, slot="prop", bev=.06, top=PI2)
    for s in (-1, 1):
        for k in range(5): m.cyl(.3 if k else .4, .3, .66, PI1 if k % 2 else TU, F @ at(s * 1.2, 0, .45 + .66 * k), n=10, slot="prop", bev=.03, top=PI2)
        m.cyl(.3, .52, .36, GOLD, F @ at(s * 1.2, 0, 3.6), n=10, slot="prop")
    m.box((3.5, .8, .36), PI2, F @ at(z=3.9), slot="prop", bev=.06); m.cyl(.36, .36, .1, GOLD, F @ at(y=-.42, z=3.9, rx=1.571), n=14, slot="prop"); [m.box((.95, .06, .2), GOLD, F @ at(s * .8, -.42, 3.92, ry=-s * .14), slot="prop", bev=.02) for s in (-1, 1)]; m.box((2.2, .2, .2), WD, F @ at(z=3.2), slot="prop", bev=.03)


def glifos(m, F, w, h, seed, slot="prop"):
    """A painted panel: rows of made-up signs."""
    r = random.Random(seed); s = .42
    for i in range(int(w / s)):
        for j in range(int(h / s)):
            x, z = -w / 2 + s * (i + .5), s * (j + .5); c = r.choice(PINT); k = r.randrange(6)
            if r.random() < .16: continue
            if k == 0: m.cyl(.13, .13, .07, c, F @ at(x, 0, z, rx=1.571), n=9, slot=slot)
            elif k == 1: m.box((.3, .07, .08), c, F @ at(x, 0, z + .06), slot=slot, bev=0); m.box((.08, .07, .22), c, F @ at(x, 0, z - .06), slot=slot, bev=0)
            elif k == 2: [m.box((.12, .07, .06), c, F @ at(x - .1 + .1 * q, 0, z + .05 * (-1) ** q, ry=.7 * (-1) ** q), slot=slot, bev=0) for q in range(3)]
            elif k == 3: m.box((.22, .07, .22), c, F @ at(x, 0, z, ry=.785), slot=slot, bev=0)
            elif k == 4: m.box((.07, .07, .3), c, F @ at(x - .06, 0, z), slot=slot, bev=0); m.cyl(.08, .08, .07, c, F @ at(x + .08, 0, z + .08, rx=1.571), n=7, slot=slot)
            else: m.cyl(.15, .0, .24, c, F @ at(x, 0, z), n=4, slot=slot)


def loto(m, x, y, h, r=.85, seed=0):
    m.cyl(r * 1.5, r * 1.35, .5, PI3, at(x, y, .25), n=14, slot="prop", bev=.06, top=PI2); n = int((h - 2.2) / 1.1)
    for i in range(n): m.cyl(r * (1 - .1 * i / n), r * (1 - .1 * (i + 1) / n), 1.08, PINT[(i + seed) % 4] if i in (1, n - 2) else mix(PI1, PI2, .4 * (i % 2)), at(x, y, 1.05 + 1.1 * i), n=14, slot="prop", bev=.04)
    z = .5 + 1.1 * n; m.cyl(r * .85, r * 1.75, 1.3, TU, at(x, y, z + .65), n=10, slot="prop", top=PI2); [m.cyl(.16, .02, 1.2, GOLD, at(x, y, z + .7, rz=k * TAU / 10) @ at(x=r * 1.28, ry=.42), n=4, slot="prop") for k in range(10)]; m.box((r * 3.2, r * 3.2, .5), PI2, at(x, y, z + 1.5), slot="prop", bev=.06)


def antorcha(m, x, y, z, a, out, li=11):
    F = at(x, y, z, rz=a); m.cyl(.34, .12, .5, GOLD, F @ at(y=.45), n=8, slot="prop"); m.box((.12, .5, .12), GOLD, F @ at(y=.2, z=-.1), slot="prop", bev=.02)
    for i in range(4): m.rock(.25 - .05 * i, rgb(("ff8a2a", "ffa83a", "ffcf5a", "fff0a8")[i]), F @ at(y=.45, z=.36 + .2 * i), slot="glow", seed=i)
    p = F @ V((0, .9, .7)); out["luces"].append([*g(p.x, p.y, p.z), "ffa04a", li])


def chacal(m, F, s=1.0, slot="prop", c=None):
    """Seated jackal statue, about 4 m tall at s = 1. Faces -Y."""
    K, K2 = c or rgb("3a3048"), rgb("6a5a7a"); G = F @ at(s=s)
    m.box((2.0, 2.5, .8), PI3, G @ at(z=.4), slot=slot, bev=.08, top=PI2); glifos(m, G @ at(y=-1.27, z=.16), 1.7, .5, int(s * 10), slot)
    m.box((1.25, 1.7, .8), K, G @ at(y=.2, z=1.2), slot=slot, bev=.18, top=K2); m.box((1.05, .8, 1.7), K, G @ at(y=.45, z=2.2), slot=slot, bev=.2, taper=.85, top=K2)
    for q in (-1, 1): m.box((.36, 1.3, .4), K, G @ at(q * .42, -.75, 1.02), slot=slot, bev=.08, top=K2); m.box((.3, .34, 1.3), K, G @ at(q * .62, -.1, 2.0, rx=.5), slot=slot, bev=.08)
    m.cyl(.62, .5, .3, GOLD, G @ at(y=.35, z=3.05), n=12, slot=slot); m.box((.72, .72, .7), K, G @ at(y=.2, z=3.5), slot=slot, bev=.14, top=K2); m.box((.36, .8, .34), K, G @ at(y=-.42, z=3.36, rx=.1), slot=slot, bev=.09, top=K2)
    for q in (-1, 1): m.cyl(.2, .02, 1.1, K, G @ at(q * .27, .35, 4.25, ry=q * .12), n=4, slot=slot, top=GOLD); m.rock(.1, rgb("7dffe0"), G @ at(q * .24, -.18, 3.62), slot="glow", rough=0)


def palma(m, x, y, h, seed):
    r = random.Random(seed); a = r.uniform(0, TAU); p = V((x, y, -.2)); d = V((.16 * math.cos(a), .16 * math.sin(a), 1)); n = int(h / .55)
    for i in range(n): m.cyl(.27 - .1 * i / n, .33 - .1 * i / n, .6, mix(WD, WD2, i % 2), Matrix.Translation(p) @ at(rz=i * .7), n=7, slot="prop"); p = p + d * .55; d = (d + V((.012 * math.cos(a), .012 * math.sin(a), 0))).normalized()
    for k in range(9):
        b = k * TAU / 9 + r.uniform(-.2, .2); L = r.uniform(2.6, 3.4); pr = None; G1 = mix(rgb("3f8a4a"), rgb("6fbf4b"), r.random())
        for i in range(6):
            t = i / 5; c = p + V((math.cos(b) * L * t, math.sin(b) * L * t, .9 * math.sin(t * 2.0) - 1.9 * t * t)); w = .5 * math.sin(math.pi * min(1, t * .9 + .1)) + .03; l = V((-math.sin(b), math.cos(b), 0)) * w; row = (c - l - V((0, 0, w * .4)), c, c + l - V((0, 0, w * .4)))
            if pr: [m.face((pr[j], pr[j + 1], row[j + 1], row[j]), G1, "leaf", .12) for j in range(2)]
            pr = row
    [m.rock(.2, rgb("a8602a"), Matrix.Translation(p + V((.3 * math.cos(k * 2.1), .3 * math.sin(k * 2.1), -.25))), slot="prop", rough=0) for k in range(3)]


def suelo_piedra(m, s, c1, c2, seed, dibujo=True):
    tiles(m, s, c1, c2, 1.9, keep=(lambda x, y: math.hypot(x, y) > 4.6) if dibujo else (lambda x, y: True))
    if not dibujo: return
    for k, (q, nn, c) in enumerate(((0, 1, GOLD), (1.15, 8, LA), (2.25, 14, PI2), (3.3, 20, TU), (4.25, 26, GOLD))):
        for i in range(nn): a = i * TAU / nn; m.box((1.04 if k else 1.5, (TAU * q / nn if k else 1.5) * .94, .12), c, at(q * math.cos(a), q * math.sin(a), .015, rz=a), slot="ground", bev=.03, var=.08)


def pared(m, s, gates, H, seed, th=1.5, z0=0):
    """Wall of big blocks round a zone; gates = angles left open."""
    r = random.Random(seed); bh = 1.45; rows = int(H / bh)
    if s[0] == "circ":
        R = s[1] + th / 2 + .15; n = int(TAU * R / 2.9)
        for j in range(rows):
            for i in range(n):
                a = (i + .5 * (j % 2)) * TAU / n
                if near(a, gates, 3.25 / s[1]) and j * bh < 5.1: continue
                c = mix(PI1, PI3, r.uniform(0, .38)); m.box((TAU * R / n * 1.04, th + r.uniform(0, .25), bh - .04), c, at((R + .03 * j) * math.cos(a), (R + .03 * j) * math.sin(a), z0 + bh * (j + .5), rz=a + math.pi / 2), slot="prop", bev=.07, top=PI2, var=.05)
        for i in range(n): a = i * TAU / n; m.box((TAU * R / n * 1.06, th * 1.35, .5), TU if i % 3 == 0 else PI2, at(R * math.cos(a), R * math.sin(a), z0 + bh * rows + .2, rz=a + math.pi / 2), slot="prop", bev=.06)
    else:
        X, Y = s[1] + th / 2 + .1, s[2] + th / 2 + .1
        for x0, y0, x1, y1, gp in ((-X, -Y, X, -Y, -math.pi / 2), (X, Y, -X, Y, math.pi / 2), (X, -Y, X, Y, None), (-X, Y, -X, -Y, None)):
            L = math.hypot(x1 - x0, y1 - y0); a = math.atan2(y1 - y0, x1 - x0); gp2 = (L / 2 - 2.9, L / 2 + 2.9, 5.2) if gp is not None and near(gp, gates, .1) else None
            for j in range(rows):
                x = -(j % 2) * 1.4
                while x < L:
                    p, q = max(0, x), min(L, x + 2.8); x += 2.8
                    if gp2 and j * bh < gp2[2] - .1 and q > gp2[0] and p < gp2[1]:
                        if p < gp2[0]: q = gp2[0]
                        elif q > gp2[1]: p = gp2[1]
                        else: continue
                    if q - p < .15: continue
                    c = mix(PI1, PI3, r.uniform(0, .38)); m.box((q - p - .04, th + r.uniform(0, .2), bh - .04), c, at(x0, y0, z0, rz=a) @ at((p + q) / 2, 0, bh * (j + .5)), slot="prop", bev=.07, top=PI2, var=.05)
            for i in range(int(L / 2)): m.box((2.03, th * 1.35, .5), TU if i % 3 == 0 else PI2, at(x0, y0, z0, rz=a) @ at(1 + 2 * i, 0, bh * rows + .2), slot="prop", bev=.06)


def portico(m, x, y, a, slot="prop"):
    """Doorway: two painted jambs, a lintel with a winged sun. Local -Y looks out of the room."""
    F = at(x, y, 0, rz=a)
    for s in (-1, 1): m.box((1.1, 1.9, 5.4), PI2, F @ at(s * 3.35, 0, 2.7), slot=slot, bev=.1, taper=.92); glifos(m, F @ at(s * 3.35, 1.0, .7, rz=math.pi), .85, 4.0, int(a * 7 + s), slot); m.box((1.3, 2.1, .4), LA, F @ at(s * 3.35, 0, 5.3), slot=slot, bev=.05)
    m.box((8.4, 2.1, 1.2), PI1, F @ at(z=6.0), slot=slot, bev=.12, top=PI2)
    for q in (-1, 1): G = F @ at(y=q * 1.1, z=6.0); m.cyl(.5, .5, .16, GOLD, G @ at(rx=1.571), n=16, slot=slot); [m.box((1.5 - .3 * k, .1, .17), (GOLD, TU, LA)[k], G @ at(s * (1.4 - .12 * k), 0, .3 - .2 * k, ry=-s * .1), slot=slot, bev=.02) for s in (-1, 1) for k in range(3)]


def duna(m, R, seed, c1=SA, c2=SA2):
    NS, NR = 72, 14; r = random.Random(seed)
    for i in range(NR):
        for j in range(NS):
            r0, r1 = R * 1.06 * i / NR, R * 1.06 * (i + 1) / NR; a, b = j * TAU / NS, (j + 1) * TAU / NS; f = lambda q, t: V((q * math.cos(t), q * math.sin(t), 0)); c = mix(c1, c2, .5 + .7 * noise.noise(V((r1 * math.cos(a) * .12, r1 * math.sin(a) * .12, seed)))); m.face((f(r0, a), f(r1, a), f(r1, b), f(r0, b)) if i else (f(0, 0), f(r1, a), f(r1, b)), c, "ground", .01)


def vasija(m, x, y, s, c, seed=0):
    for r1, r2, h, z in ((.3, .62, .5, .25), (.62, .56, .6, .8), (.56, .28, .35, 1.27), (.3, .4, .16, 1.52)): m.cyl(r1 * s, r2 * s, h * s, c, at(x, y, z * s), n=12, slot="prop", top=mix(c, W, .25))
    m.cyl(.63 * s, .63 * s, .12 * s, PINT[seed % 4], at(x, y, .62 * s), n=12, slot="prop")


def pir1():
    m = Mesh(51); R = 20; out = dict(luces=[], col=[], haces=[]); q0 = math.pi / 2; P = lambda a, q: (q * math.cos(a), q * math.sin(a)); solid = lambda x, y, q, h=4: out["col"].append([*g(x, y), q, h]); r = random.Random(3)
    duna(m, R, 3)
    for i in range(30):  # the half-buried road to the gate
        y = 1.2 + .66 * i; [m.box((1.5, .6, .14), mix(PI1, PI2, r.random()), at(-1.6 + 1.6 * k + r.uniform(-.1, .1), y, .0, rz=r.uniform(-.06, .06)), slot="ground", bev=.04) for k in range(3) if r.random() > .16]
    for i in range(26): a, q = r.uniform(0, TAU), R * .95 * math.sqrt(r.uniform(.3, 1)); m.rock(r.uniform(.08, .24), mix(SA3, PI2, r.random()), at(q * math.cos(a), q * math.sin(a), .04), slot="ground", seed=i)
    # Water, reeds and palms.
    x, y = P(-2.5, 12.6); m.cyl(4.3, 4.3, .12, TU, at(x, y, .06, s=(1.15, .85, 1)), n=34, slot="water"); solid(x, y, 3.8, .5)
    for i in range(24): a = i * TAU / 24; m.rock(r.uniform(.3, .55), mix(PI1, SA3, r.random()), at(x + 5.0 * math.cos(a), y + 3.75 * math.sin(a), .08), slot="prop", seed=i, top=PI2)
    for i in range(26): a = r.uniform(0, TAU); [m.cyl(.035, .01, r.uniform(1, 1.9), rgb("5a9a4a"), at(x + (4.4 + .3 * k) * math.cos(a), y + 3.3 * math.sin(a), .7, rx=r.uniform(-.2, .2), ry=r.uniform(-.2, .2)), n=4, slot="leaf") for k in range(3)]
    for i, (a, q, h) in enumerate(((-3.05, 16.8, 6.4), (-1.85, 16.9, 7.4), (-2.75, 18.2, 8.2), (-2.05, 18.4, 5.6), (-.55, 17.0, 6.8), (-.28, 18.2, 5.4), (2.55, 17.4, 6.0), (.62, 17.8, 7.0))): x2, y2 = P(a, q); palma(m, x2, y2, h, i); solid(x2, y2, .45, 5)
    # Two jackals guard the road, broken columns and a camp that did not end well.
    for s in (-1, 1): a = q0 + s * .42; x2, y2 = P(a, 16.2); chacal(m, at(x2, y2, 0, rz=a - math.pi / 2), 1.15); solid(x2, y2, 1.7, 5)
    for a, h in ((2.95, 4), (2.2, 2.4), (.15, 3.2), (-.95, 4.4)): x2, y2 = P(a, 17.6); loto(m, x2, y2, h + 2, .75, int(a * 5)) if h > 4 else [m.cyl(.8, .78, 1.0, mix(PI1, PI2, .3 * (k % 2)), at(x2, y2, .5 + k), n=14, slot="prop", bev=.05, top=PI2) for k in range(int(h))]; solid(x2, y2, 1.0)
    x2, y2 = P(-1.2, 15.6); m.cyl(2.4, .1, 2.5, RO, at(x2, y2, 1.4, rz=.4), n=4, slot="prop", top=CRE); m.box((1.2, .1, 1.5), INK, at(x2 - .3, y2 + 1.35, .8, rz=.4, rx=.35), slot="prop", bev=0); solid(x2, y2, 1.7, 3); [crate(m, x2 + 2.4 + .3 * k, y2 + .4 * k, .9 * k, .3 * k, .9) for k in range(2)]; solid(x2 + 2.5, y2 + .1, .7, 2)
    for a, c, k in ((2.75, RO, 0), (2.68, LA, 1), (.35, TU, 2), (-.05, RO, 3)): x2, y2 = P(a, 16.6); vasija(m, x2, y2, 1.0, c, k); solid(x2, y2, .65, 1.6)
    for i in range(16):  # low ruined wall along the rim
        a = i * TAU / 16 + .2
        if near(a, [q0], .3): continue
        for k in range(2 + i % 2): m.box((2.1, .95, .8), mix(PI1, PI3, r.random() * .4), at(*P(a + .07 * k, R + .75), .4 + .8 * (k % 2), rz=a + math.pi / 2 + r.uniform(-.1, .1)), slot="prop", bev=.09, top=PI2)
    for s in (-1, 1): x2, y2 = P(q0 + s * .27, 18.4); brazier(m, x2, y2, 0, out, s=1.0); solid(x2, y2, .6)
    finish(m, "pir1", out, q0 + 1.45, 10.5, q0 - 1.1, 10.4)


def pir2():
    m = Mesh(52); s = Z["pir2"]["s"]; out = dict(luces=[], col=[], haces=[[*g(0, 0), 3.4], [*g(-8, 9), 1.8], [*g(8, -9), 1.8]]); solid = lambda x, y, q, h=6: out["col"].append([*g(x, y), q, h]); up = math.pi / 2
    suelo_piedra(m, s, rgb("b98d55"), rgb("d8b47a"), 5); pared(m, s, [up, -up], 10.2, 5)
    for y, a in ((20.8, math.pi), (-20.8, 0)): portico(m, 0, y, a)
    for sx in (-1, 1):
        for i, y in enumerate((-15, -7.5, 0, 7.5, 15)):
            loto(m, sx * 12.6, y, 8.6, .8, i); solid(sx * 12.6, y, 1.15)
            if i < 4: glifos(m, at(sx * 14.98, y + 3.75, 2.2, rz=sx * math.pi / 2), 4.6, 3.8, i * 3 + sx); antorcha(m, sx * 14.95, y + 3.75, 2.0 if i % 2 else 7.2, sx * math.pi / 2, out, 13) if i % 2 == 0 or sx > 0 else None
        for y in (18.0, -18.0): chacal(m, at(sx * 8.6, y, 0, rz=math.pi if y > 0 else 0) if y < 0 else at(sx * 8.6, y, 0), 1.0); solid(sx * 8.6, y, 1.5)
    # Grooves the great ball rolls along.
    out["vias"] = []
    for x0, y0, x1, y1 in ((-14.4, -11.2, 14.4, -11.2), (14.4, 11.2, -14.4, 11.2), (-14.4, 3.7, 14.4, 3.7)):
        d = V((x1 - x0, y1 - y0, 0)); [m.box((1.0, 1.7, .05), mix(PI3, rgb("6a4426"), .4 * (i % 2)), at(x0 + d.x * (i + .5) / 28, y0, .06), slot="ground", bev=0) for i in range(28)]; out["vias"].append([g(x0, y0), g(x1, y1)])
        for x in (x0, x1): m.cyl(1.7, 1.7, .5, INK, at(x * 1.035, y0, 1.7, ry=1.571), n=18, slot="prop"); m.ring(1.75, .22, GOLD, at(x * 1.015, y0, 1.7, ry=1.571), slot="prop", n=18)
    finish(m, "pir2", out, math.pi + .02, 7.2, 0.0, 7.4)


def pir3():
    m = Mesh(53); R = 19; s = Z["pir3"]["s"]; up = math.pi / 2; out = dict(luces=[], col=[], haces=[[*g(0, 0), 4.2]]); P = lambda a, q: (q * math.cos(a), q * math.sin(a)); solid = lambda x, y, q, h=6: out["col"].append([*g(x, y), q, h])
    suelo_piedra(m, s, rgb("8f6f86"), rgb("b896a4"), 6); pared(m, s, [up, -up], 10.2, 6); portico(m, 0, R + .8, math.pi); portico(m, 0, -R - .8, 0)
    K, K2 = rgb("3a3048"), rgb("6a5a7a")
    for i in range(6):  # giant cats round the room, all watching the middle
        a = [.35, 1.05, 2.1, 2.8, 3.95, 5.5][i]; x, y = P(a, 16.4); F = at(x, y, 0, rz=a - up, s=1.25); m.cyl(1.35, 1.25, .7, PI3, F @ at(z=.35), n=14, slot="prop", bev=.06, top=PI2); m.rock(.95, K, F @ at(y=.15, z=1.55, s=(.85, 1.05, 1)), slot="prop", rough=.03, sub=2, top=K2); m.rock(.62, K, F @ at(y=-.05, z=2.35, s=(.85, .8, 1.25)), slot="prop", rough=.03, sub=2, top=K2); m.rock(.5, K, F @ at(y=-.25, z=3.3), slot="prop", rough=.02, sub=2, top=K2); m.cyl(.52, .55, .22, GOLD, F @ at(y=-.12, z=2.88), n=14, slot="prop")
        for q in (-1, 1): m.cyl(.2, .01, .55, K, F @ at(q * .27, -.2, 3.82, ry=q * .2), n=4, slot="prop", top=GOLD); m.rock(.09, rgb("ffe45a"), F @ at(q * .19, -.68, 3.36), slot="glow", rough=0); m.box((.26, .3, 1.5), K, F @ at(q * .3, -.62, 1.35), slot="prop", bev=.08)
        solid(x, y, 1.75)
    for i in range(6): a = [0, .7, 2.45, 3.14, 4.35, 5.05][i]; antorcha(m, *P(a, R - .05), 4.2, a + up, out, 13)
    for a, c in ((-1.05, 0), (-2.15, 1)):
        for k in range(3): x, y = P(a + .09 * k, 17.3 - .5 * (k % 2)); vasija(m, x, y, .95, PINT[(k + c) % 4], k + c); solid(x, y, .6, 1.5)
    for i, a in enumerate((.72, 2.42)): coins(m, *P(a, 17.0), 0, 1.1, i); solid(*P(a, 17.0), 1.4, 1.5)
    finish(m, "pir3", out, -.62, 12.4, math.pi + .62, 12.2)


def pir4():
    m = Mesh(54); R = 23; s = Z["pir4"]["s"]; up = math.pi / 2; out = dict(luces=[], col=[], haces=[[*g(0, 0), 5.5]]); P = lambda a, q: (q * math.cos(a), q * math.sin(a)); solid = lambda x, y, q, h=6: out["col"].append([*g(x, y), q, h])
    suelo_piedra(m, s, rgb("4a4a86"), rgb("6a68a8"), 7); pared(m, s, [-up], 7.4, 7); portico(m, 0, -R - .8, 0)
    # The royal bed, at the far end: a sarcophagus the size of a house, tucked in.
    F = at(0, 20.6, 0); m.box((13, 5.0, .9), PI3, F @ at(z=.45), slot="prop", bev=.12, top=PI2); m.box((8.6, 3.6, 2.3), GOLD, F @ at(z=2.0), slot="prop", bev=.3, top=rgb("ffe08a")); [m.box((.5, 3.7, 2.35), PINT[i % 3], F @ at(-3.4 + 1.36 * i, 0, 2.0), slot="prop", bev=.1) for i in range(6)]; m.box((8.8, 2.4, .5), rgb("e8e0f0"), F @ at(y=-.9, z=3.35), slot="prop", bev=.2); m.box((2.4, 2.2, .9), W, F @ at(-3.0, .2, 3.5, ry=-.1), slot="prop", bev=.35)
    for x in (-5, -1.7, 1.7, 5): solid(x, 20.6, 2.6)
    for i in range(8):
        a = [.1, .62, 2.52, 3.04, 3.62, 4.1, 5.32, 5.8][i]; x, y = P(a, 20.6); loto(m, x, y, 8.0, .95, i); solid(x, y, 1.35)
        if i % 2 == 0: b = a + .26; brazier(m, *P(b, 20.6), 0, out, col="3ad8ff", s=1.25); out["luces"][-1][3] = "6adcff"; solid(*P(b, 20.6), .8)
    for i, a in enumerate((.86, 2.28, 3.32, 5.56)): coins(m, *P(a, 19.8), 0, 1.5, i); solid(*P(a, 19.8), 1.8, 1.5)
    for i, a in enumerate((3.85, 5.56)): chacal(m, at(*P(a, 19.2), 0, rz=a - up), 1.25, c=rgb("a8782a")); solid(*P(a, 19.2), 1.8)
    finish(m, "pir4", out, -up + .55, 15.8, up - 1.05, 14.0)


def bloques(m, p0, d, up, w, h, bw, bh, col, col2, r, n, slot="solid", keep=lambda p: True):
    """A big wall as single faces, each block a little in or out of line."""
    for j in range(int(h / bh)):
        for i in range(-1, int(w / bw) + 1):
            x0 = max(0, (i + .5 * (j % 2)) * bw); x1 = min(w, (i + 1 + .5 * (j % 2)) * bw)
            if x1 - x0 < .2 or not keep(p0 + d * (x0 + x1) / 2 + up * (j + .5) * bh): continue
            o = n * r.uniform(0, .5); q = [p0 + d * (x0 + .06) + up * (j * bh + .06) + o, p0 + d * (x1 - .06) + up * (j * bh + .06) + o, p0 + d * (x1 - .06) + up * ((j + 1) * bh - .06) + o, p0 + d * (x0 + .06) + up * ((j + 1) * bh - .06) + o]; m.face(q, mix(col, col2, r.random()), slot, .04); b = [v - o - n * .5 for v in q]
            for a in range(4): c = (a + 1) % 4; m.face((q[a], b[a], b[c], q[c]), mix(col2, INK, .25), slot, .03)


# Where the steps of the crossing are, so nothing is built on them (from ./rutas.sh, x and -z).
RUTA = json.loads((ROOT / "art" / "pir_ruta.json").read_text()) if (ROOT / "art" / "pir_ruta.json").exists() else []
X0, X1, Y0, Y1, L = -48, 104, 112, 250, -36.0


def pir_mundo():
    m = Mesh(1); r = random.Random(5); U = V((0, 0, 1)); out = dict(foso=[(X0 + X1) / 2, L, -(Y0 + Y1) / 2, (X1 - X0) / 2, (Y1 - Y0) / 2], caidas=[], luces=[])
    # Dunes to the horizon, smooth.
    w = Suave(); rows = []; N = 120
    for i in range(34):
        q = 19.5 + 330 * (i / 33) ** 2.1; row = []
        for j in range(N): a = j * TAU / N; x, y = q * math.cos(a), q * math.sin(a); k = min(1, max(0, q - 24) / 40); z = -.5 - 1.2 * min(1, (q - 19.5) / 6) + k * (9 * noise.noise(V((x * .012, y * .012, 2))) + 3.5 * abs(noise.noise(V((x * .03 + 5, y * .02, 7)))) + 2 + .028 * q); row.append(V((x, y, z if not (abs(x) < 34 and y > 0) else min(z, -.6))))
        rows.append(row)
    w.grid(rows, lambda p: mix(mix(SA3, SA, .75), SA2, .5 + .5 * noise.noise(p * .02)), skip=lambda c: abs(c.x) < 122 and c.y > 34 and c.y < 280); w.build("dunas", "arena")
    # Hull of the great pyramid: outside only, so from within there is just sky.
    B2, yc, y0 = 125, 26 + 125, -2
    for k in range(4):
        F = at(0, yc, 0, rz=k * math.pi / 2)
        for i in range(46):
            z0, z1 = y0 + 3.4 * i, y0 + 3.4 * (i + 1); h0 = B2 - 2.7 * i; h1 = h0 - 2.7; n = max(1, int(h0 * 2 / (6.4 if k == 0 else 16)))
            for j in range(n):
                xa, xb = -h0 + 2 * h0 * j / n, -h0 + 2 * h0 * (j + 1) / n
                if k == 0 and abs((xa + xb) / 2) < 5.2 and z0 < 7.4: continue
                c = mix(PI1, PI2, r.random()) if i < 41 else mix(GOLD, rgb("ffe89a"), r.random()); m.face([F @ V(p) for p in ((xa, -h0, z0), (xb, -h0, z0), (xb * h1 / h0, -h1, z1), (xa * h1 / h0, -h1, z1))], mix(c, PI3, .12), "solid", .06)
    G = at(0, 25.4, 0)  # its gate
    for s in (-1, 1): m.box((4.6, 5.5, 15), PI1, G @ at(s * 7.4, 0, 6.0), slot="solid", bev=.3, taper=.86, top=PI2); glifos(m, G @ at(s * 7.4, -2.75, 1.4), 3.2, 8.2, 40 + s, "solid"); chacal(m, G @ at(s * 13.5, -1.5, -1.0), 2.3, "solid")
    m.box((13, 5.2, 2.6), PI2, G @ at(z=8.9), slot="solid", bev=.2); m.cyl(1.3, 1.3, .5, GOLD, G @ at(y=-2.7, z=8.9, rx=1.571), n=22, slot="solid", bev=.08); [m.box((3.6 - .7 * k, .3, .42), (GOLD, TU, LA)[k], G @ at(s * (3.0 - .3 * k), -2.7, 9.5 - .5 * k, ry=-s * .12), slot="solid", bev=.04) for s in (-1, 1) for k in range(3)]
    # The hollow heart: four stepped walls going down to a sea of sand.
    ro = [(B("pir3"), 21.6), (B("pir4"), 25.6)]; lejos = lambda p: all((p.xy - c.xy).length > d for c, d in ro)
    for p0, d, n, wd in ((V((X0, Y1, L)), V((1, 0, 0)), V((0, -1, 0)), X1 - X0), (V((X1, Y0, L)), V((-1, 0, 0)), V((0, 1, 0)), X1 - X0), (V((X1, Y1, L)), V((0, -1, 0)), V((-1, 0, 0)), Y1 - Y0), (V((X0, Y0, L)), V((0, 1, 0)), V((1, 0, 0)), Y1 - Y0)):
        for k in range(4): bloques(m, p0 - n * 5.0 * k + U * 15 * k, d, U, wd, 15, 7.5, 3.75, rgb("a87a4c") if k < 2 else rgb("b98d60"), rgb("7a5238") if k < 2 else rgb("8f6a58"), r, n, keep=lejos); m.face([p0 - n * 5.0 * k + U * (15 * k + 15), p0 + d * wd - n * 5.0 * k + U * (15 * k + 15), p0 + d * wd - n * 5.0 * (k + 1) + U * (15 * k + 15), p0 - n * 5.0 * (k + 1) + U * (15 * k + 15)], PI1, "solid") if k < 3 else None
        for q in range(int(wd / 38)):  # colossal seated guardians and lit niches
            p = p0 + d * (wd * (q + .5) / int(wd / 38)); F = Matrix.Translation(p + n * 3 + U * 0) @ at(rz=math.atan2(n.y, n.x) + math.pi / 2)
            if lejos(p + n * 6) and not any(math.hypot(p.x + n.x * 4 - x, p.y + n.y * 4 - y) < 9 for x, y in RUTA): chacal(m, F, 7.0, "solid", rgb("5a4658"))
            for t in (-1, 1):
                e = p + d * 11 * t + U * 34 - n * 9.4
                if lejos(e): m.box((2.2, .4, 5), rgb("ffb85a"), Matrix.Translation(e) @ at(rz=math.atan2(n.y, n.x) + math.pi / 2), slot="glow", bev=.1)
        for q in (.27, .73):  # sand pouring in
            p = p0 + d * wd * q - n * 4.6 + U * 30
            if lejos(p) and not any(math.hypot(p.x + n.x * 7 - x, p.y + n.y * 7 - y) < 8 for x, y in RUTA): out["caidas"].append([*g(p.x, p.y, p.z), math.atan2(n.y, n.x), 6.0])
    for c, d in ro:  # each hall stands on a drum
        for j in range(8):
            n = 26; z1 = c.z - .55 - 4.4 * j; z0 = z1 - 4.3
            for i in range(n): a, b = i * TAU / n, (i + .97) * TAU / n; q = d - .4 + r.uniform(0, .4); m.face([V((c.x + q * math.cos(t), c.y + q * math.sin(t), z)) for t, z in ((a, z0), (b, z0), (b, z1), (a, z1))], mix(PI1, PI3, r.random() * .7), "solid")
        m.cyl(d, d, .5, PI3, at(c.x, c.y, c.z - .45), n=40)
    n = 0
    for i in range(140):  # obelisks out of the sand, clear of every step
        if n > 15: break
        x, y = r.uniform(X0 + 10, X1 - 10), r.uniform(Y0 + 10, Y1 - 10); h = r.uniform(12, 30)
        if any((V((x, y)) - c.xy).length < d + 6 for c, d in ro) or any(math.hypot(x - u, y - v) < 7.5 for u, v in RUTA): continue
        n += 1; F = at(x, y, L - 1, rz=r.uniform(0, 1.5), rx=r.uniform(-.07, .07)); m.box((3.4, 3.4, h), PI1, F @ at(z=h / 2), slot="solid", bev=.15, taper=.72, top=PI2); m.cyl(1.75, .02, 2.6, GOLD, F @ at(z=h + 1.2, rz=.785), n=4, top=rgb("ffe89a")); glifos(m, F @ at(y=-1.6, z=2, rx=-.035), 2, min(12, h - 5), i, "solid")
    m.build("entorno")
    # Passages: a painted corridor down into the pyramid, another between the halls, and the bridge to the king.
    def corredor(k, a, b, ha, hb):
        p, q = B(a), B(b); m = Mesh(30 + k); A = p + V((0, ha - .7, 0)); C = q - V((0, hb - .7, 0)); F = Matrix.Translation(A) @ (C - A).to_track_quat("X", "Z").to_matrix().to_4x4(); LL = (C - A).length
        for i in range(int(LL / 1.3)): m.box((1.24, 5.6, .2), mix(PI1, PI2, r.random()), F @ at(.65 + 1.3 * i, 0, -.07), slot="ground", bev=.03); m.box((1.24, 1.4, .06), LA if i % 2 else GOLD, F @ at(.65 + 1.3 * i, 0, .05), slot="ground", bev=.01)
        for s in (-1, 1):
            for i in range(int((LL - 5) / 2.6)): x = 3.4 + 2.6 * i; [m.box((2.55, .8, 1.5), mix(PI1, PI3, r.random() * .4), F @ at(x, s * 3.35, .7 + 1.52 * j), slot="prop", bev=.06) for j in range(4)]; glifos(m, F @ at(x, s * 2.93, 1.2, rz=math.pi / 2 + s * math.pi / 2), 1.9, 2.4, i + 9 * k)
        m.box((LL - 4, 8, .7), PI3, F @ at(LL / 2, 0, 6.3), slot="prop", bev=.1); m.build(f"paso{k}", ao=.5, dist=2.5, rays=10)
    corredor(1, "pir1", "pir2", 20, 20); corredor(2, "pir2", "pir3", 20, 19)
    q = B("pir4"); m = Mesh(40); F = Matrix.Translation(q - V((0, 22.7, 0))) @ at(rz=-math.pi / 2)
    for i in range(8): m.box((1.34, 5.4, .5), mix(PI1, PI2, r.random()), F @ at(.6 + 1.38 * i, 0, -.24), slot="ground", bev=.05); m.box((1.34, 1.4, .1), GOLD if i % 2 else LA, F @ at(.6 + 1.38 * i, 0, .0), slot="ground", bev=.02)
    for s in (-1, 1): [m.box((.8, .8, 1.6), PI2, F @ at(1.4 + 2.8 * i, s * 2.75, .7), slot="prop", bev=.1, top=TU) for i in range(4)]
    for i in range(9): m.box((3.4, 3.4, 3.6), mix(PI1, PI3, r.random() * .5), F @ at(8.4, 0, -2.4 - 3.7 * i), bev=.14)
    m.build("paso3", ao=.4, dist=2)
    m = Mesh(41); m.box((5.6, .5, 5.2), PI2, at(z=2.6), bev=.1)
    for s in (-1, 1): F = at(y=s * .27, rz=0 if s < 0 else math.pi); m.cyl(1.1, 1.1, .14, GOLD, F @ at(z=2.8, rx=1.571), n=20, slot="metal"); m.rock(.55, TU, F @ at(z=2.8, y=-.08, s=(1, .35, .7)), rough=0, sub=2); m.rock(.24, INK, F @ at(z=2.8, y=-.27, s=(1, .4, 1)), rough=0, sub=2); glifos(m, F @ at(-1.95, 0, .4), 1.3, 4.2, 3, "solid"); glifos(m, F @ at(1.95, 0, .4), 1.3, 4.2, 4, "solid")
    m.build("reja", ao=.4, dist=.6); export("pir_mundo.glb"); (ROOT / "models" / "pir_mundo.json").write_text(json.dumps(out))

def mano_f(m, F, c, c2, s=1.0):
    """Open right hand, palm down, fingers to -Y, about 3 m long."""
    G = F @ at(s=s); m.box((1.9, 1.9, .7), c, G @ at(y=.2), bev=.24, top=c2)
    for i, (x, l) in enumerate(((-.72, .85), (-.24, 1.05), (.24, 1.0), (.72, .75))): m.box((.42, .8, .5), c, G @ at(x, -1.05, 0), bev=.13, top=c2); m.box((.4, l, .46), c, G @ at(x, -1.35 - l / 2, -.12, rx=.22), bev=.13, top=c2); m.box((.44, .2, .54), GOLD, G @ at(x, -1.0, .0), slot="metal", bev=.04); m.box((.26, .3, .1), rgb("7dffe0"), G @ at(x, -1.3 - l, .02, rx=.22), slot="glow", bev=.03)
    m.box((.46, 1.3, .5), c, G @ at(1.12, -.35, -.1, rz=.65), bev=.14, top=c2); m.cyl(.95, 1.05, .5, GOLD, G @ at(y=1.3, rx=1.571), slot="metal", n=16, bev=.06); m.cyl(1.0, 1.0, .16, LA, G @ at(y=1.3, rx=1.571), n=16); [m.box((.05, .5, .74), TU, G @ at(x, 1.28, 0), bev=0) for x in (-.6, 0, .6)]


def piezas():
    VE, VE2, VE3 = rgb("e8dcc0"), rgb("fff6e0"), rgb("a8946e")
    def vendas(m, F, r, h, n, sq=1.0, seed=0):
        for i in range(n): z = h * (i + .5) / n; m.cyl(r * (1 + .05 * (-1) ** i), r * (1 + .04 * (-1) ** (i + 1)), h / n * 1.12, mix(VE, VE3, .32 * (i % 2)), F @ at(z=z, rx=.09 * math.sin(i * 2.3 + seed), ry=.09 * math.cos(i * 1.7 + seed), s=(1, sq, 1)), n=9, top=VE2)
    m = Mesh(1); vendas(m, at(z=-.05), .4, .82, 5, .8); m.box((.1, .06, .6), VE2, at(.3, -.33, .1, ry=.2), bev=.01); m.box((.1, .06, .75), VE, at(-.34, .28, -.05, ry=-.15, rx=.2), bev=.01); m.rock(.1, TU, at(y=-.36, z=.55), slot="glow", rough=0); m.build("mm_cuerpo", ao=.4, dist=.4)
    m = Mesh(2); m.rock(.47, VE, at(z=.36, s=(1.02, .95, 1)), rough=.03, sub=2, top=VE2); [m.ring(.455 - .05 * abs(i - 1.4), .055, mix(VE, VE3, .3 * (i % 2)), at(z=.12 + .17 * i, rx=.16 * (-1) ** i, ry=.12 * math.sin(i * 2)), n=16, m=5) for i in range(4)]; m.box((.66, .16, .2), INK, at(y=-.4, z=.38), bev=.04); m.rock(.11, rgb("ffe45a"), at(-.16, -.47, .39), slot="glow", rough=0); m.rock(.075, rgb("ffe45a"), at(.17, -.47, .37), slot="glow", rough=0); m.box((.08, .05, .5), VE2, at(.36, .24, .2, rx=.5), bev=.01); m.build("mm_cabeza", ao=.35, dist=.4)
    m = Mesh(3); vendas(m, at(z=-.66), .155, .72, 5, 1, 2); m.rock(.17, VE3, at(z=-.7), rough=.1, sub=2); m.box((.07, .05, .45), VE2, at(.1, .05, -.85, rx=.2), bev=.01); m.build("mm_brazo", ao=.3, dist=.3)
    m = Mesh(4); vendas(m, at(z=-.44), .19, .5, 4, 1, 4); m.box((.3, .46, .16), VE3, at(y=-.08, z=-.44), bev=.05); m.build("mm_pierna", ao=.3, dist=.3)
    # Scarab, riding the ball it pushes.
    A, A2 = rgb("2458a8"), rgb("5ad0e8")
    m = Mesh(5); m.rock(.62, A, at(y=.1, z=.28, s=(1, 1.2, .7)), slot="solid", rough=0, sub=2, top=A2); m.box((.04, 1.2, .1), INK, at(y=.2, z=.7), bev=0); m.rock(.36, A, at(y=-.72, z=.24, s=(1.1, .8, .75)), rough=0, sub=2, top=A2); [m.cyl(.09, .01, .5, GOLD, at(q * .2, -1.02, .42, rx=.9, ry=q * .3), n=5, slot="metal") for q in (-1, 1)]; [eye2(m, q * .25, -.96, .3, .8, "ffb84a") for q in (-1, 1)]; [m.cyl(.055, .02, .8, INK, at(q * .62, -.45 + .45 * k, -.02, ry=q * 2.2), n=5) for q in (-1, 1) for k in range(3)]; m.cyl(.24, .24, .07, GOLD, at(y=.1, z=.74), slot="metal", n=14); m.build("es_cuerpo", ao=.35, dist=.4)
    m = Mesh(6); m.rock(.78, SA3, rough=.14, sub=2, top=SA); [m.rock(.2, mix(SA3, PI3, .5), Matrix.Translation(V((math.cos(i * 2.4) * math.sqrt(1 - (i / 6 - 1) ** 2), math.sin(i * 2.4) * math.sqrt(1 - (i / 6 - 1) ** 2), i / 6 - 1)) * .72), rough=.3, seed=i) for i in range(1, 12)]; m.build("es_bola", ao=.3, dist=.4)
    # Jackal mask worn over a cursed guard.
    K, K2 = rgb("2e2840"), rgb("5a4e74"); m = Mesh(7); m.rock(.66, K, at(z=.5, y=.02, s=(1, .98, 1)), rough=.02, sub=2, top=K2); m.box((.42, .85, .36), K, at(y=-.72, z=.34, rx=.08), bev=.12, top=K2, taper=.85); m.rock(.11, INK, at(y=-1.14, z=.4), rough=0); [m.cyl(.23, .03, .95, K, at(q * .34, .12, 1.35, ry=q * .14), n=4, top=GOLD) for q in (-1, 1)]; [m.rock(.12, rgb("7dffe0"), at(q * .3, -.56, .62, s=(1.3, .6, .7)), slot="glow", rough=0) for q in (-1, 1)]; [m.box((.3, .2, 1.0), (LA, GOLD)[k % 2], at(q * (.56 + .02 * k), .1 + .2 * k, .02, ry=-q * .1), bev=.05) for q in (-1, 1) for k in range(3)]; m.cyl(.68, .74, .14, GOLD, at(z=.02, y=.05), slot="metal", n=16); m.build("ms_chacal", ao=.35, dist=.4)
    # Cobra in a basket.
    C, C2, BE = rgb("3f9a6a"), rgb("8ae0a0"), rgb("c89a58"); m = Mesh(8)
    for k in range(6): m.cyl(.62 + .1 * math.sin(k * .6), .62 + .1 * math.sin((k + 1) * .6), .2, mix(BE, SA3, .5 * (k % 2)), at(z=.1 + .195 * k), n=16)
    m.cyl(.56, .56, .06, INK, at(z=1.2), n=14); [m.box((.2, .06, .24), PINT[i % 4], at(.7 * math.cos(i * TAU / 10), .7 * math.sin(i * TAU / 10), .6, rz=i * TAU / 10 + 1.571), bev=.01) for i in range(10)]; m.build("cb_caja", ao=.4, dist=.4)
    m = Mesh(9); m.cyl(.7, .5, .16, BE, at(y=-.68, z=.06), n=16, top=SA2); m.cyl(.3, .05, .22, BE, at(y=-.68, z=.22), n=10); m.rock(.09, RO, at(y=-.68, z=.36), rough=0); m.build("cb_tapa", ao=.3, dist=.3)
    m = Mesh(10); m.rock(.34, C, at(y=-.2, z=.4, s=(1, 1.35, .75)), rough=.02, sub=2, top=C2)
    for q in (-1, 1): m.rock(.5, C, at(q * .32, .08, .2, s=(.95, .22, 1.25), ry=-q * .3), rough=.02, sub=2, top=C2); m.rock(.13, GOLD, at(q * .36, -.05, .26, s=(1, .4, 1.3)), rough=0); eye2(m, q * .19, -.5, .48, .75, "ff5a4a"); m.cyl(.035, .002, .22, W, at(q * .1, -.6, .16, rx=math.pi), n=4)
    [m.box((.3 - .03 * i, .08, .1), C2, at(0, -.06, .02 - .13 * i + .1), bev=.02) for i in range(3)]; m.box((.03, .3, .02), rgb("ff5a7a"), at(0, -.72, .28), bev=0); m.build("cb_cabeza", ao=.3, dist=.3)
    m = Mesh(11); m.cyl(.21, .21, .36, C, n=10, bev=.05, top=C2); m.box((.26, .05, .3), C2, at(y=-.2), bev=.02); m.build("cb_muelle")
    # Falcon of Horus.
    H, H2 = rgb("3a5aa8"), rgb("ffcf6a"); m = Mesh(12); m.rock(.42, H, at(z=.05, s=(.9, 1.35, .85)), rough=.04, sub=2, top=H2); m.rock(.3, H2, at(y=-.52, z=.28), rough=.02, sub=2, top=W); m.cyl(.11, .01, .34, INK, at(y=-.86, z=.2, rx=1.9), n=5); [eye2(m, q * .17, -.72, .34, .7, "ff7a2e") for q in (-1, 1)]; [m.box((.07, .22, .05), INK, at(q * .24, -.62, .24, rz=q * .5), bev=0) for q in (-1, 1)]; [m.box((.17, .6, .05), (H, GOLD, H)[k], at(-.17 + .17 * k, .75, .02, rz=-.18 + .18 * k), bev=.02) for k in range(3)]; [m.cyl(.05, .02, .3, GOLD, at(q * .15, .1, -.4), n=5) for q in (-1, 1)]; m.build("hc_cuerpo", ao=.3, dist=.4)
    m = Mesh(13)
    for i in range(7): t = i / 6; m.box((.34, .95 - .4 * t, .05), (H2, GOLD, H)[min(2, i // 2)] if i < 5 else INK, at(.16 + .22 * i, .28 - .1 * t, .02 * i, rz=-.25 * t), bev=.02, top=mix(H, W, .2)); m.box((.26, .3, .1), H, at(.14 + .22 * i, -.15 + .06 * t, .03 + .02 * i), bev=.03)
    m.build("hc_ala")
    # Cleocatra: sleek, gold collar, one bell.
    G1, G2 = rgb("332a52"), rgb("6a5aa0")
    m = Mesh(14); m.rock(.56, G1, at(y=.36, z=.02, s=(.82, 1.0, .85)), rough=.02, sub=2, top=G2); m.rock(.55, G1, at(y=-.36, z=.06, s=(.8, 1.0, .95)), rough=.02, sub=2, top=G2); m.cyl(.42, .42, .7, G1, at(z=.02, rx=1.571), n=12, top=G2); [m.box((.72 - .1 * k, .13, .06), (GOLD, TU, LA)[k], at(0, -.1 + .26 * k, .47 - .02 * k), slot="metal" if k == 0 else "solid", bev=.02) for k in range(3)]; m.cyl(.4, .5, .3, GOLD, at(y=-.78, z=.24, rx=.9), slot="metal", n=14, top=rgb("ffe89a")); m.build("gt_cuerpo", ao=.35, dist=.4)
    m = Mesh(15); m.rock(.46, G1, at(s=(1.05, .92, .92)), rough=.01, sub=2, top=G2); m.rock(.19, G2, at(y=-.4, z=-.12, s=(1.25, .8, .75)), rough=.02, sub=2); m.rock(.05, rgb("ff8ab0"), at(y=-.55, z=-.05), rough=0)
    for q in (-1, 1): m.cyl(.21, .02, .5, G1, at(q * .27, .03, .5, ry=q * .22), n=4, top=G2); m.cyl(.12, .01, .34, rgb("ff8ab0"), at(q * .26, -.06, .47, ry=q * .22), n=4); m.rock(.125, rgb("6affc0"), at(q * .2, -.37, .1, s=(1.15, .5, .9)), slot="glow", rough=0, sub=2); m.box((.035, .06, .16), INK, at(q * .2, -.44, .1), bev=0); m.box((.26, .05, .05), GOLD, at(q * .4, -.3, .13, rz=-q * .5, ry=-q * .3), slot="metal", bev=.01); [m.cyl(.01, .01, .5, W, at(q * .4, -.42, -.12 + .06 * k, ry=1.571 + q * .15 * k), n=3) for k in (0, 1)]
    m.cyl(.4, .46, .14, GOLD, at(z=.38, y=.05, rx=.1), slot="metal", n=14); m.rock(.13, RO, at(y=-.35, z=.42), slot="glow", rough=0); m.cyl(.07, .02, .3, GOLD, at(y=-.36, z=.6), slot="metal", n=6); m.build("gt_cabeza", ao=.3, dist=.3)
    m = Mesh(16); m.cyl(.14, .19, .5, G1, at(z=-.22), n=9, bev=.03, top=G2); m.cyl(.12, .13, .5, G1, at(z=-.62, y=.02), n=8); m.cyl(.155, .155, .1, GOLD, at(z=-.72), slot="metal", n=10); m.box((.25, .36, .16), G1, at(y=-.07, z=-.88), bev=.06, top=G2); [m.cyl(.03, .003, .13, W, at(q, -.27, -.9, rx=1.9), n=4) for q in (-.07, 0, .07)]; m.build("gt_pata", ao=.3, dist=.3)
    m = Mesh(17); p = V((0, 0, 0)); 
    for i in range(9): a = .2 + .24 * i; d = V((0, math.cos(a), math.sin(a))) * .24; m.cyl(.1 - .004 * i, .095 - .004 * i, .28, G1 if i < 7 else GOLD, Matrix.Translation(p + d / 2) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=7, top=G2); p = p + d
    m.build("gt_cola"); m = Mesh(18); m.rock(.19, GOLD, slot="metal", rough=0, sub=2, top=rgb("ffe89a")); m.box((.24, .05, .04), INK, at(y=-.17, z=-.06), bev=0); m.rock(.09, rgb("fff0a0"), at(z=-.17), slot="glow", rough=0); m.build("gt_cascabel")
    # Napkhamun: a golden head the size of a cottage, in a nightcap. Origin at the chin; hands apart.
    F1, F2 = rgb("e8b040"), rgb("ffdf80"); m = Mesh(19)
    m.rock(1.55, F1, at(y=-.1, z=1.75, s=(1, .85, 1.18)), slot="metal", rough=0, sub=3, top=F2)
    for i in range(11): z = .1 + .36 * i; q = 2.15 - .11 * max(0, i - 4) ** 1.35 if i > 4 else 2.15 + .02 * i; m.box((q * 2, 1.75, .35), LA if i % 2 else F1, at(0, .75, z), slot="solid" if i % 2 else "metal", bev=.09, top=None if i % 2 else F2)
    for s in (-1, 1):
        for i in range(7): m.box((.95 - .05 * i, .75, .34), LA if i % 2 else F1, at(s * 1.72, -.35 - .02 * i, .3 - .34 * i + .75, ry=-s * .05), slot="solid" if i % 2 else "metal", bev=.08)
        m.box((.72, .16, .12), INK, at(s * .62, -1.36, 2.42, ry=s * .12), bev=.04); m.box((.5, .1, .1), INK, at(s * 1.18, -1.12, 1.98, ry=-s * .4, rz=s * .6), bev=.03); m.rock(.26, F1, at(s * 1.5, -.15, 1.8, s=(.5, .9, 1.4)), slot="metal", rough=0, sub=2)
    m.box((.4, .5, .85), F1, at(0, -1.52, 1.6, rx=-.16), slot="metal", bev=.14, top=F2); m.box((1.0, .24, .2), rgb("a8682a"), at(0, -1.38, .92), bev=.08); m.box((.86, .26, .12), rgb("d88a4a"), at(0, -1.4, .78), bev=.05); [m.cyl(.3 - .03 * k, .27 - .03 * k, .34, LA if k % 2 else F1, at(0, -1.0 - .05 * k, .2 - .33 * k), slot="solid" if k % 2 else "metal", n=10) for k in range(4)]
    m.rock(.26, F1, at(0, -1.2, 3.38), slot="metal", rough=0, sub=2); m.rock(.18, C, at(0, -1.42, 3.5), rough=0, sub=2); m.rock(.07, rgb("ff5a4a"), at(0, -1.58, 3.54), slot="glow", rough=0)
    CA, CA2 = rgb("5a4ab8"), rgb("8a7ae8"); p = V((0, .2, 3.65)); m.cyl(1.72, 1.66, .55, W, at(0, .2, 3.6), n=20, bev=.16)
    for i in range(8): a = .22 * i; d = V((math.sin(a) * .85, .1, math.cos(a))) * .52; q = 1.55 * (1 - i / 8.6) ** .85; m.cyl(q, q * .86, .58, CA if i % 2 else CA2, Matrix.Translation(p + d / 2 + V((0, 0, .2))) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=16, bev=.04); p = p + d
    m.rock(.42, W, at(p.x + .1, p.y, p.z + .1), rough=.12, sub=2); m.build("fa_cabeza", ao=.4, dist=1.0)
    m = Mesh(20); [(m.rock(.34, W, at(s * .62, -1.24, 2.05, s=(1.2, .5, .72)), rough=0, sub=2), m.rock(.2, rgb("6affe8"), at(s * .62, -1.4, 2.04, s=(1, .45, 1)), slot="glow", rough=0, sub=2), m.rock(.09, INK, at(s * .62, -1.49, 2.04), rough=0)) for s in (-1, 1)]; m.build("fa_ojos")
    m = Mesh(21); [(m.rock(.37, F1, at(s * .62, -1.24, 2.05, s=(1.2, .55, .75)), slot="metal", rough=0, sub=2), m.box((.72, .1, .07), INK, at(s * .62, -1.45, 1.9, ry=-s * .06), bev=.02)) for s in (-1, 1)]; m.build("fa_parpados")
    m = Mesh(22); mano_f(m, at(), F1, F2); m.build("fa_mano", ao=.35, dist=.5)
    m = Mesh(23); [m.box((1.5, .1, .34), rgb("e8f4ff"), at(z=.6 * s), slot="glow", bev=.02) for s in (-1, 1)]; m.box((1.7, .1, .34), rgb("e8f4ff"), at(ry=-.78), slot="glow", bev=.02); m.build("zeta")
    # Steps: slabs held up by blue scarabs, a carpet, a palm drum.
    def losa(name, L, seed):
        m = Mesh(seed); m.box((L * 1.9, L * 1.9, .42), PI1, at(z=-.21), bev=.1, top=PI2); m.box((L * 1.35, L * 1.35, .06), (LA, TU, RO, GOLD)[seed % 4], at(z=.0), bev=.02); m.box((L * 1.0, L * 1.0, .08), PI2, at(z=.0), bev=.02); m.cyl(.3, .3, .1, GOLD, at(z=.0), n=12)
        for a in range(4): [m.box((.3, .06, .22), PINT[(k + a) % 4], at(rz=a * math.pi / 2) @ at((k - 1) * L * .5, -L * .955, -.2), bev=.02) for k in range(3)]
        m.cyl(L * .8, L * .25, .7, PI3, at(z=-.75, rz=.785, rx=math.pi), n=4) if False else m.cyl(L * .25, L * .8, .7, PI3, at(z=-.75, rz=.785), n=4); m.rock(.34, TU, at(z=-1.2), slot="glow", rough=.1); m.build(name, ao=.4, dist=.6)
    losa("pir_s", 1.18, 40); losa("pir_m", 1.6, 41); losa("pir_l", 2.3, 42)
    m = Mesh(24); m.cyl(3.6, 3.4, .5, PI1, at(z=-.25), n=24, bev=.1, top=PI2)
    for q, nn, c in ((1.0, 8, LA), (2.0, 14, GOLD), (3.0, 20, TU)): [m.box((.85, TAU * q / nn * .9, .06), c if i % 2 else PI2, at(q * math.cos(i * TAU / nn), q * math.sin(i * TAU / nn), .0, rz=i * TAU / nn), bev=.02) for i in range(nn)]
    m.cyl(1.2, 3.0, 1.4, PI3, at(z=-1.2), n=12); m.rock(.6, TU, at(z=-2.1), slot="glow", rough=.1); m.build("pir_xl", ao=.4, dist=.8)
    m = Mesh(25); m.box((5.4, .85, .5), PI1, at(z=-.25), bev=.08, top=PI2); [m.box((.5, .9, .54), (LA, GOLD, TU)[i % 3], at(-2.2 + 1.1 * i, 0, -.25), bev=.05) for i in range(5)]; m.build("pir_viga", ao=.3)
    m = Mesh(26); m.cyl(.7, 1.1, 1.1, WD, at(z=-.85), n=14, bev=.05); m.cyl(1.28, 1.15, .3, RO, at(z=-.2), n=18, bev=.05); m.cyl(1.2, 1.2, .08, CRE, at(z=-.03), n=18); m.cyl(.5, .5, .04, RO, at(z=.01), n=14); [m.cyl(.04, .04, .95, GOLD, at(1.0 * math.cos(i * TAU / 9), 1.0 * math.sin(i * TAU / 9), -.75, rx=.25 * (-1) ** i), n=4) for i in range(9)]; m.build("pir_bote", ao=.3)
    m = Mesh(27); cc = (RO, LA, GOLD, TU, rgb("8a3a8a"))  # flying carpet
    for i in range(12): x = -2.2 + .4 * i; z = -.08 + .07 * math.sin(i * 1.1); m.box((.42, 3.4, .1), cc[i % 5] if i in (1, 2, 9, 10) else rgb("a82a4a"), at(x, 0, z), bev=.02); [m.box((.42, .3, .11), GOLD, at(x, s * 1.5, z), bev=.02) for s in (-1, 1)]
    m.box((1.3, 1.3, .05), GOLD, at(z=.02, rz=.785), bev=.01); m.box((.9, .9, .06), LA, at(z=.03, rz=.785), bev=.01); [m.cyl(.05, .02, .6, GOLD, at(sx * 2.45, sy * 1.2 * (k - .5) * 1.3, -.25, ry=sx * .3), n=4) for sx in (-1, 1) for sy in (-1, 1) for k in range(3)]; m.build("pir_va", ao=.2)
    m = Mesh(28); m.cyl(1.2, 1.5, .8, PI1, at(z=-.8), n=4, bev=.08, top=PI2); m.cyl(.3, .3, 1.7, GOLD, at(z=.1), slot="metal", n=8); m.cyl(.75, .75, .16, GOLD, at(z=1.3, rx=1.571), slot="metal", n=20); [m.box((.14, .1, .6), F2, at(z=1.3) @ at(ry=k * TAU / 10) @ at(z=1.0), slot="glow", bev=.02) for k in range(10)]; m.build("pir_eje", ao=.3)
    m = Mesh(29); m.cyl(.42, .5, 1.1, PI1, at(z=.5), n=8, bev=.05, top=GOLD); m.cyl(.14, .14, 6.4, GOLD, at(z=.55, ry=1.571), slot="metal", n=8); [(m.box((.12, .9, .5), IR2, at(s * (1.2 + 1.0 * k), 0, .55, rx=.6 * k), bev=.03), m.box((.05, 1.05, .1), W, at(s * (1.2 + 1.0 * k), 0, .55, rx=.6 * k + 1.571), bev=0)) for s in (-1, 1) for k in range(3)]; m.build("pir_barre")
    m = Mesh(30); m.box((1.9, 1.9, 1.96), PI1, at(z=-1), bev=.1, top=PI2); [m.box((1.2, .06, .3), PINT[a], at(z=-1, rz=a * math.pi / 2) @ at(y=-.96), bev=.02) for a in range(4)]; m.build("pir_pila", ao=.2)
    m = Mesh(31)  # gate of two jackals to run through
    for s in (-1, 1): m.box((2.4, 2.4, 20), PI1, at(s * 7, 0, -4), slot="prop", bev=.15, taper=.85, top=PI2); glifos(m, at(s * 7, -1.2, -3), 1.7, 7, 5 + s); chacal(m, at(s * 7, 0, 5.9), .9)
    m.build("aro_pir", ao=.3)
    m = Mesh(32); m.rock(1.55, PI1, rough=.05, sub=3, top=PI1); [m.ring(1.5, .16, GOLD if i == 0 else PI3, at(rx=1.571 * (i == 0), ry=1.571 * (i == 1)), n=26, m=5) for i in range(2)]; m.box((.9, .3, .9), INK, at(y=-1.45, ry=.785), bev=.05); m.build("bola_gorda", ao=.2)
    m = Mesh(33); vasija(m, 0, 0, .62, TU, 0); m.box((.2, .06, .2), GOLD, at(y=-.36, z=.42, ry=.785), slot="metal", bev=.02); m.build("rompe5", ao=.3)
    # Puzzle: four obelisks, each with its own stone.
    m = Mesh(34); m.box((1.5, 1.5, .5), PI3, at(z=.25), bev=.08, top=PI2); m.box((1.0, 1.0, 2.5), PI1, at(z=1.7), bev=.08, taper=.72, top=PI2); [glifos(m, at(rz=a * math.pi / 2) @ at(y=-.46, z=.7, rx=-.055), .7, 1.7, a, "solid") for a in range(4)]; m.build("obelisco", ao=.4, dist=.5)
    m = Mesh(35); m.cyl(.02, .5, .55, W, at(z=-.27), n=6); m.cyl(.5, .02, .75, W, at(z=.37), n=6); m.build("gema")
    B1 = GOLD
    m = Mesh(36); m.rock(.34, B1, at(y=.1, z=-.12, s=(.8, 1.0, 1.1)), slot="metal", rough=0, sub=2, top=F2); m.rock(.25, B1, at(y=-.1, z=.4), slot="metal", rough=0, sub=2, top=F2); [m.cyl(.1, .01, .26, B1, at(s * .14, -.08, .66, ry=s * .2), slot="metal", n=4) for s in (-1, 1)]; [m.rock(.05, TU, at(s * .1, -.32, .43), slot="glow", rough=0) for s in (-1, 1)]; m.cyl(.24, .27, .1, LA, at(y=-.03, z=.18), n=12); m.build("rel_5_1")
    m = Mesh(37); m.rock(.42, TU, at(s=(1.15, .5, .8)), rough=0, sub=2, top=rgb("a0fff0")); m.rock(.2, INK, at(y=-.17, s=(1, .4, 1)), rough=0, sub=2); m.box((1.1, .16, .1), B1, at(z=.36, ry=.08), slot="metal", bev=.03); m.cyl(.06, .02, .5, B1, at(-.1, 0, -.52, ry=.2), slot="metal", n=6); m.ring(.13, .04, B1, at(.34, 0, -.42, rx=1.571), slot="metal", n=12); m.build("rel_5_2")
    m = Mesh(38); m.box((1.05, .6, .3), W, at(z=-.12), bev=.13); m.box((1.0, .62, .1), LA, at(z=-.12), bev=.03); [m.rock(.05, F2, at(-.3 + .3 * i, -.32, -.12), slot="glow", rough=0) for i in range(3)]; m.box((.7, .1, .16), B1, at(z=.2, ry=-.1), slot="metal", bev=.04); m.rock(.12, B1, at(.3, 0, .3), slot="metal", rough=0, sub=2); m.build("rel_5_3")
    m = Mesh(39); Y = rgb("ffd02e"); m.rock(.42, Y, at(y=.06, z=-.12, s=(.95, 1.2, .8)), rough=.03, sub=2, top=rgb("ffe880")); m.rock(.29, Y, at(y=-.26, z=.3), rough=.02, sub=2, top=rgb("ffe880")); m.box((.26, .26, .08), rgb("ff7a2e"), at(y=-.58, z=.26), bev=.03); [m.rock(.05, INK, at(s * .13, -.48, .38), rough=0) for s in (-1, 1)]; [m.box((.68 - .06 * abs(i - 2), .42, .09), LA if i % 2 else B1, at(0, -.1, .14 + .1 * i), bev=.03) for i in range(5)]; m.cyl(.04, .01, .22, C, at(y=-.42, z=.64), n=5); m.build("rel_5_4")
    export("desierto.glb")

THEME = "pir"
if __name__ == "__main__": reset(); globals()[sys.argv[1]]()
