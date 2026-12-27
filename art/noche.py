"""Survival map: a big moor at night. python art/noche.py sup1 | sup_mundo | piezas"""
import sys
from pathlib import Path
_mio = sys.argv; sys.argv = ["x", "nada_"]
exec(compile((Path(__file__).parent / "mina.py").read_text(encoding="utf-8").rsplit('\nTHEME = "min"', 1)[0], str(Path(__file__).parent / "mina.py"), "exec")); sys.argv = _mio
RS = 62; Z["sup1"] = dict(c=(0, 0, 0), s=("circ", RS))
G1, G2, PA1, PA2 = rgb("3f5a4a"), rgb("6a8a5e"), rgb("6e6478"), rgb("8e8496"); OR, OR2 = rgb("f07a24"), rgb("ffb04a")
CAM = [((0, 0), (0, 40)), ((0, 0), (39, 7)), ((0, 0), (4, -42)), ((0, 0), (-38, -6)), ((0, 0), (-28, 27)), ((0, 0), (31, -29)), ((-28, 27), (0, 40)), ((39, 7), (31, -29)), ((-38, -6), (4, -42))]


def alto(x, y):
    q = math.hypot(x, y); return (.75 * noise.noise(V((x * .045, y * .045, 2))) + .25 * noise.noise(V((x * .12, y * .12, 5)))) * min(1, max(0, q - 9) / 9)


def cam(x, y):
    d = 99
    for (ax, ay), (bx, by) in CAM:
        dx, dy = bx - ax, by - ay; t = max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy))); w = 3.2 * noise.noise(V((x * .09, y * .09, 8))); d = min(d, math.hypot(x - ax - dx * t + w, y - ay - dy * t - w))
    return d


RH, LINDES = 24, (-58, -16.5, 50, 113, 162.5, 232)      # same numbers as scripts/puertas.gd: the inner wall and the angles between zones
def lejos_muro(x, y, d=2.4):
    r = math.hypot(x, y); a = math.atan2(y, x)
    return abs(r - RH) > d and (r < RH or all(math.cos(a - math.radians(q)) < 0 or abs(r * math.sin(a - math.radians(q))) > d for q in LINDES))


def tomb(m, x, y, a, k, r):
    z = alto(x, y); F = at(x, y, z, rz=a, rx=r.uniform(-.12, .12), ry=r.uniform(-.1, .1)); c = mix(ST, ST2, r.random())
    if k == 0: m.box((.95, .26, 1.1), c, F @ at(z=.5), slot="prop", bev=.05, top=ST2); m.cyl(.475, .475, .26, c, F @ at(z=1.05, rx=1.571), n=14, slot="prop", bev=.04, top=ST2)
    elif k == 1: m.box((.26, .26, 1.7), c, F @ at(z=.8), slot="prop", bev=.04, top=ST2); m.box((1.0, .24, .26), c, F @ at(z=1.15), slot="prop", bev=.04, top=ST2)
    else: m.box((.9, .5, .3), ST3, F @ at(z=.12), slot="prop", bev=.05); m.box((.6, .3, 1.5), c, F @ at(z=.9), slot="prop", bev=.05, taper=.7, top=ST2)
    m.box((1.0, 1.9, .16), rgb("4a3f44"), at(x, y, z, rz=a) @ at(y=-1.15, z=.03), slot="ground", bev=.06)


def pumpkin(m, x, y, z, s, face=False, seed=0):
    for i in range(8): a = i * TAU / 8; m.rock(.42 * s, mix(OR, OR2, .25 * (i % 2)), at(x + .26 * s * math.cos(a), y + .26 * s * math.sin(a), z + .4 * s, s=(.82, .82, .95), rz=a), slot="prop", rough=.05, sub=2, seed=seed + i, top=OR2)
    m.cyl(.09 * s, .06 * s, .35 * s, rgb("5a7a3a"), at(x, y, z + .92 * s, rx=.3), n=6, slot="prop")
    if face: F = at(x, y, z + .45 * s, rz=seed); [m.box((.16 * s, .1, .16 * s), rgb("ffe27a"), F @ at(q * .2 * s, -.64 * s, .1 * s, ry=.785), slot="glow", bev=0) for q in (-1, 1)]; m.box((.5 * s, .1, .1 * s), rgb("ffe27a"), F @ at(0, -.64 * s, -.14 * s), slot="glow", bev=0)


def house(m, x, y, a, s, roof, out, solid, broken=False):
    z = alto(x, y) - .1; F = at(x, y, z, rz=a, s=s); WA = rgb("a8988a"); m.box((6.4, 5.0, .5), ST3, F @ at(z=.2), slot="prop", bev=.1)
    for sx, sy, w, d in ((0, -2.3, 6, .35), (0, 2.3, 6, .35), (-2.85, 0, .35, 4.6), (2.85, 0, .35, 4.6)): h = 3.2 if not broken else m.r.uniform(1.4, 3.2); m.box((w, d, h), WA, F @ at(sx, sy, h / 2 + .3), slot="prop", bev=.05, var=.05)
    for sx in (-1, 1):
        for sy in (-1, 1): m.box((.42, .42, 3.6), WD, F @ at(sx * 2.85, sy * 2.3, 1.9), slot="prop", bev=.05)
    if not broken:
        for k in (-1, 1): m.box((7.2, 3.75, .3), rgb(roof), F @ at(0, k * 1.5, 4.65, rx=-k * .72), slot="prop", bev=.06, top=mix(rgb(roof), W, .15)); [m.box((7.3, .5, .14), mix(rgb(roof), INK, .25), F @ at(0, k * (.55 + .85 * i), 5.36 - .74 * i, rx=-k * .72), slot="prop", bev=.03) for i in range(4)]
        for k in (-1, 1): m.face([F @ V((k * 2.95, -2.4, 3.4)), F @ V((k * 2.95, 2.4, 3.4)), F @ V((k * 2.95, 0, 5.6))][::k], WA, "prop")
        m.box((.9, .9, 2.4), ST, F @ at(1.7, .9, 5.6), slot="prop", bev=.08, top=ST2)
    else: [m.box((.24, 5.0, .24), WD2, F @ at(-2 + 1.3 * i, 0, 3.7, rx=.12 * (-1) ** i, rz=.1), slot="prop", bev=.03) for i in range(4)]; [m.box((.8, .6, .5), WA, F @ at(m.r.uniform(-4, 4), m.r.uniform(-4, -3), .35, rz=i), slot="prop", bev=.06) for i in range(5)]
    m.box((1.3, .16, 2.2), WD, F @ at(-.9, -2.5, 1.3), slot="prop", bev=.04)
    for q in (1.4,): m.box((1.2, .14, 1.1), rgb("ffc860") if not broken else INK, F @ at(q, -2.5, 2.0), slot="glow" if not broken else "prop", bev=.03); m.box((1.35, .2, .12), WD, F @ at(q, -2.52, 2.0), slot="prop", bev=0); m.box((.12, .2, 1.25), WD, F @ at(q, -2.52, 2.0), slot="prop", bev=0)
    p = F @ V((1.4, -4.0, 2.2))
    if not broken: out["luces"].append([*g(p.x, p.y, p.z), "ffb860", 9])
    for i in range(-1, 2): [solid(*(F @ V((i * 2.0, k * 1.2, 0))).xy, 1.6 * s, 6) for k in (-1, 1)]


def sup1():
    m = Mesh(41); out = dict(luces=[], col=[]); r = random.Random(7); solid = lambda x, y, q, h=5: out["col"].append([*g(x, y, alto(x, y)), q, h]); NS, NR = 120, 44
    for i in range(NR):
        for j in range(NS):
            r0, r1 = RS * 1.06 * i / NR, RS * 1.06 * (i + 1) / NR; a, b = j * TAU / NS, (j + 1) * TAU / NS; f = lambda q, t: V((q * math.cos(t), q * math.sin(t), alto(q * math.cos(t), q * math.sin(t))))
            for tri in (((f(r0, a), f(r1, a), f(r1, b)), (f(r0, a), f(r1, b), f(r0, b))) if i else ((f(0, 0), f(r1, a), f(r1, b)),)):
                c = (tri[0] + tri[1] + tri[2]) / 3; n = noise.noise(V((c.x * .07, c.y * .07, 3))); k = cam(c.x, c.y); col = mix(G1, G2, .45 + .9 * n + r.uniform(-.08, .08)); col = mix(mix(PA1, PA2, .5 + n), col, max(0, min(1, (k - 1.3) / 1.2))); m.face(tri, col, "ground", .04)
    # Safe square: cobbles, lamps, stalls.
    for k in range(1, 7):
        nn = max(6, int(TAU * k * 1.35 / 1.45))
        for i in range(nn): a = (i + .5 * (k % 2)) * TAU / nn; m.cyl(.7, .64, .16, mix(PA1, PA2, r.random()), at(k * 1.35 * math.cos(a), k * 1.35 * math.sin(a), .02, rz=a), n=6, slot="ground", bev=.04)
    for a in (.4, 1.9, 3.5, 5.0): x, y = 10.4 * math.cos(a), 10.4 * math.sin(a); lamp(m, x, y, out, "ffc870"); solid(x, y, .35)
    for a, c in ((2.7, RED), (4.3, rgb("6a4fb0"))): x, y = 11.6 * math.cos(a), 11.6 * math.sin(a); stall(m, x, y, a - math.pi / 2, c, goods=("f07a24", "ffb04a", "7fae6a")); [solid(x - q * math.sin(a), y + q * math.cos(a), .95, 2.5) for q in (-1, 0, 1)]
    # Ruined church to the north.
    z = alto(0, 40); masonry(m, -8, 34, -8, 52, 6.5, z0=z - .4); masonry(m, 8, 34, 8, 46, 4.5, z0=z - .4); masonry(m, -8, 52, 8, 52, 8, z0=z - .4); masonry(m, -8, 34, -3, 34, 5, cren=False, z0=z - .4); masonry(m, 3, 34, 8, 34, 3.4, cren=False, z0=z - .4); tower(m, -11, 35, 3.0, 15, roof="2f3a5c", z0=z - .5, flag="5a2a78"); solid(-11, 35, 3.2)
    for i in range(7): solid(-8, 34.8 + 2.7 * i, 1.15); solid(-7 + 2.4 * i, 52, 1.2); (solid(8, 34.8 + 2.6 * i, 1.1) if i < 5 else None)
    for x in (-6.6, -4.4, 4.2, 6.4): solid(x, 34, 1.0)
    for i in range(6): sx = -1 if i % 2 else 1; m.box((3.4, .7, .5), WD2, at(sx * 3.4, 38 + 3.4 * (i // 2), z + .55, rz=r.uniform(-.2, .2)), slot="prop", bev=.05); m.box((3.4, .16, .8), WD, at(sx * 3.4, 38.4 + 3.4 * (i // 2), z + 1.0, rz=r.uniform(-.1, .1)), slot="prop", bev=.04); [solid(sx * 3.4 + q, 38 + 3.4 * (i // 2), .6, 1.2) for q in (-1, 1)]
    m.box((3, 1.4, 1.2), ST2, at(0, 49, z + .6), slot="prop", bev=.1); solid(0, 49, 1.5, 1.6); brazier(m, -4.6, 49, z, out, "8aff9a", 1.0, 12); brazier(m, 4.6, 49, z, out, "8aff9a", 1.0, 12); solid(-4.6, 49, .6); solid(4.6, 49, .6)
    for i in range(5): m.box((.5, .12, 1.5), rgb(("9a6aff", "5ac8ff", "ff8ab0")[i % 3]), at(-6 + 3 * i, 51.4, z + 4.6), slot="glow", bev=.04)
    # Graveyard to the east, with its fence and mausoleum.
    for i in range(6):
        for j in range(5):
            x, y = 31 + 3.6 * i + r.uniform(-.4, .4), -3 + 4.2 * j + r.uniform(-.4, .4)
            if cam(x, y) < 2.4 or math.hypot(x, y) > 57 or r.random() < .14: continue
            tomb(m, x, y, 1.571 + r.uniform(-.2, .2), r.choice((0, 0, 1, 2)), r); solid(x, y, .5, 1.6)
    for i in range(30):
        x, y = (28.4, -6 + 1.6 * i) if i < 15 else (28.4 + 1.6 * (i - 15), 18.6)
        if cam(x, y) < 2.6 or math.hypot(x, y) > 58: continue
        q = alto(x, y); m.cyl(.06, .06, 1.7, INK, at(x, y, q + .8), n=5, slot="prop"); m.cyl(.1, .005, .25, INK, at(x, y, q + 1.75), n=4, slot="prop"); m.box((1.6, .07, .07) if i >= 15 else (.07, 1.6, .07), INK, at(x, y, q + 1.35), slot="prop", bev=0); solid(x, y, .3, 1.6) if i % 2 == 0 else None
    x, y = 49, 13; z = alto(x, y); m.box((6, 7, .6), ST3, at(x, y, z + .2), slot="prop", bev=.1); m.box((5, 5.6, 3.6), ST, at(x, y, z + 2.2), slot="prop", bev=.12, top=ST2); m.cyl(4.6, .1, 2.4, ST2, at(x, y, z + 5.2, rz=.785), n=4, slot="prop"); m.box((.2, 1.8, 2.6), INK, at(x - 2.5, y, z + 1.9), slot="prop", bev=.03); [column(m, x - 2.9, y + s * 1.9, z + .4, 3.4, ST2, s) for s in (-1, 1)]; m.box((.14, .5, .5), rgb("8aff9a"), at(x - 2.6, y, z + 3.6, rx=.785), slot="glow", bev=.03); [solid(x + a, y + b, 1.9) for a in (-1.2, 1.2) for b in (-1.6, 1.6)]; out["luces"].append([*g(x - 4, y, z + 2.6), "8aff9a", 11])
    # Pumpkin field, scarecrows and windmill to the south.
    for i in range(46):
        x, y = r.uniform(-19, 13), r.uniform(-51, -30)
        if cam(x, y) < 1.8 or math.hypot(x + 14, y + 44) < 5.5: continue
        s = r.choice((.55, .7, .9, 1.5)); pumpkin(m, x, y, alto(x, y) - .06, s, i % 4 == 0, i); solid(x, y, .62 * s, 1.0 * s) if s > .8 else None
        if i % 4 == 0 and i % 8 == 0: out["luces"].append([*g(x, y, alto(x, y) + 1.0), "ff9a3a", 6])
    for x, y in ((-6, -36), (9, -47)): z = alto(x, y); m.cyl(.09, .09, 2.6, WD, at(x, y, z + 1.3), n=6, slot="prop"); m.box((2.2, .12, .12), WD, at(x, y, z + 1.8), slot="prop", bev=.02); m.cyl(.45, .3, 1.1, rgb("7a4a3a"), at(x, y, z + 1.45), n=9, slot="prop"); pumpkin(m, x, y, z + 2.0, .75, True, 0); solid(x, y, .4, 2)
    x, y = -14, -44; z = alto(x, y); [m.cyl(3.0 - .22 * i, 2.8 - .22 * i, 1.6, mix(ST, ST3, .4 * (i % 2)), at(x, y, z + .8 + 1.6 * i), n=12, slot="prop", bev=.06, top=ST2) for i in range(5)]; m.cyl(2.5, .1, 2.6, rgb("5a2a3a"), at(x, y, z + 9.3), n=12, slot="prop"); m.box((1.4, .2, 2.4), WD, at(x + 2.0, y + 2.1, z + 1.3, rz=.785), slot="prop", bev=.04); m.cyl(.25, .25, 1.6, WD, at(x + 2.0, y + 2.0, z + 7.2, rx=1.571, rz=-.785 + 3.14), n=8, slot="prop"); solid(x, y, 3.0); m.box((.12, .7, .9), rgb("ffc860"), at(x + 2.55, y - .9, z + 4.6, rz=-.3), slot="glow", bev=.03); out["luces"].append([*g(x + 5, y + 2, z + 4), "ffb860", 11])
    # Pond to the west with a jetty.
    x, y = -41, -7; m.cyl(8.6, 8.6, .16, rgb("2f5a78"), at(x, y, .02, s=(1, .82, 1)), n=36, slot="water"); [m.rock(r.uniform(.4, .9), mix(ST, ST3, r.random()), at(x + 8.8 * math.cos(a), y + 7.3 * math.sin(a), .05), slot="prop", seed=i, top=rgb("8aa88a")) for i, a in enumerate([j * TAU / 34 for j in range(34)]) if abs(a - .15) > .28]; [m.box((.62, 2.2, .14), mix(WD, WD2, r.random()), at(-33.5 - .7 * i, y + 1.2, .32), slot="ground", bev=.03) for i in range(9)]; [m.cyl(.12, .12, 1.6, WD, at(-34 - 2.6 * i, y + 1.2 + s * 1.1, .3), n=6, slot="prop") for i in range(3) for s in (-1, 1)]; [solid(x + 5.2 * math.cos(a), y + 4.0 * math.sin(a), 2.6, .5) for a in (1.2, 2.4, 3.6, 4.8)]; solid(x - 2, y, 4, .5)
    for i in range(16): a = r.uniform(.6, 5.8); q = r.uniform(.98, 1.1); [m.cyl(.03, .01, 1.5, rgb("6a8a4a"), at(x + 8.8 * q * math.cos(a) + .15 * k, y + 7.3 * q * math.sin(a), .7, rx=.12 * (k - 1)), n=3, slot="leaf") for k in range(3)]; m.cyl(.07, .07, .35, rgb("7a4a30"), at(x + 8.8 * q * math.cos(a), y + 7.3 * q * math.sin(a), 1.5), n=5, slot="prop")
    # Village to the north-west.
    house(m, -30, 34, .5, 1.05, "7a3a4a", out, solid); house(m, -38, 23, 1.4, 1.0, "3a4a78", out, solid); house(m, -20, 24, -.5, .95, "5a4a3a", out, solid, True); house(m, -45, 33, .9, .95, "4a5a4a", out, solid, True); x, y = -28, 25; m.cyl(1.3, 1.3, 1.0, ST, at(x, y, .5), n=12, slot="prop", bev=.08, top=ST2); m.cyl(1.0, 1.0, .1, rgb("3aa0d0"), at(x, y, .98), n=12, slot="water"); [m.box((.16, .16, 2.4), WD, at(x + s * 1.1, y, 1.7), slot="prop", bev=.02) for s in (-1, 1)]; m.cyl(1.7, .1, 1.0, rgb("7a3a4a"), at(x, y, 3.3, rz=.785), n=4, slot="prop"); solid(x, y, 1.4, 1.4)
    # Stone circle to the south-east.
    x, y = 33, -31; z = alto(x, y); [m.ring(q, .1, rgb("a86aff"), at(x, y, z + .02), slot="glow", n=30) for q in (3.0, 6.6)]
    for i in range(9): a = i * TAU / 9; h = r.uniform(2.6, 4.2); X, Y = x + 8 * math.cos(a), y + 8 * math.sin(a); m.box((1.5, .9, h), mix(ST, ST3, r.random()), at(X, Y, alto(X, Y) + h / 2 - .2, rz=a + 1.571, rx=r.uniform(-.1, .1)), slot="prop", bev=.14, taper=.8, top=ST2); m.box((.14, .1, 1.0), rgb("c08aff"), at(X, Y, alto(X, Y) + h * .5, rz=a + 1.571) @ at(y=.47), slot="glow", bev=0); solid(X, Y, .85)
    crystal(m, x, y, z, 1.7, "b07aff", 5); solid(x, y, .9, 3); out["luces"].append([*g(x, y, z + 3), "b07aff", 15])
    # Dead trees, bushes, rocks and lanterns between places.
    P = []; free = lambda x, y, c: math.hypot(x, y) < RS - 3 and math.hypot(x, y) > 14 and cam(x, y) > c and lejos_muro(x, y) and not any(math.hypot(x - q[0], y + q[2]) < q[3] + 2.6 for q in out["col"])
    for i in range(700):
        x, y = r.uniform(-58, 58), r.uniform(-58, 58)
        if len(P) > 58: break
        if not free(x, y, 3.4) or any(math.hypot(x - u, y - v) < 5.0 for u, v in P): continue
        P.append((x, y)); z = alto(x, y); k = len(P) % 5
        if k < 3:  # crooked bare tree
            p = at(x, y, z - .2, rz=r.uniform(0, 6), s=r.uniform(.9, 1.5)); T = rgb("4a3a48")
            for s in range(5): m.cyl(.34 - .055 * s, .29 - .055 * s, 1.05, T, p @ at(z=.5), n=7, slot="prop", top=rgb("6a5668")); p = p @ at(z=.95, rx=r.uniform(-.28, .28), ry=r.uniform(-.28, .28)); [(m.cyl(.11, .03, 1.7, T, p @ at(rz=q, ry=.95) @ at(z=.8), n=5, slot="prop"), m.cyl(.05, .01, .9, T, p @ at(rz=q, ry=.95) @ at(z=1.5, ry=-.6) @ at(z=.4), n=4, slot="prop")) for q in ((r.uniform(0, 6), r.uniform(0, 6)) if s > 1 else ())]
            solid(x, y, .5)
        elif k == 3: s = r.uniform(1.0, 2.0); m.rock(s, mix(ST, ST3, r.random()), at(x, y, z + .2 * s, s=(1.2, 1, .8), rz=x), slot="prop", rough=.35, sub=2, seed=i, top=rgb("8aa88a")); solid(x, y, s * 1.05, s)
        else: pine(m, x, y, z - .3, r.uniform(1.1, 1.7), ("233f3a", "3f6a58"), rgb("3a2f36"), i); solid(x, y, .55)
    for (ax, ay), (bx, by) in CAM[:6]:
        for t in (.42, .8): x, y = ax + (bx - ax) * t + 2.4, ay + (by - ay) * t + 2.0; lantern(m, x, y, alto(x, y), "ffc870"); solid(x, y, .25); out["luces"].append([*g(x + .45, y, alto(x, y) + 2.0), "ffb860", 8])
    pts = []; fl = []
    for i in range(60000):
        if len(pts) > 6800: break
        x, y = r.uniform(-60, 60), r.uniform(-60, 60); q = math.hypot(x, y)
        if q > 60 or q < 10 or cam(x, y) < 1.7 or not lejos_muro(x, y, .9) or noise.noise(V((x * .09, y * .09, 4))) < -.28 or any(math.hypot(x - c[0], y + c[2]) < c[3] for c in out["col"]): continue
        pts.append(g(x, y, alto(x, y))); (fl.append(g(x, y, alto(x, y))) if i % 23 == 0 else None)
    out["hierba"], out["flores"] = pts, fl
    finish(m, "sup1", out, math.pi / 2 + 1.0, 6.6, -1.1, 6.6)


_build = Mesh.build
def por_trozos(self, name, **k):
    """Cuts a big mesh into squares, so the game only draws the ones in view."""
    if name != "isla": return _build(self, name, **k)
    z = {}
    for f, c, s in zip(self.f, self.c, self.m): q = sum((self.v[i] for i in f), V((0, 0, 0))) / len(f); z.setdefault((math.floor(q.x / 26), math.floor(q.y / 26), s == "ground"), []).append((f, c, s))
    for (a, b, g_), fs in z.items():
        n = Mesh(1)
        for f, c, s in fs: i = len(n.v); n.v += [self.v[x] for x in f]; n.f.append(tuple(range(i, i + len(f)))); n.c.append(c); n.m.append(s)
        _build(n, f"{'suelo' if g_ else 'isla'}_{a + 9}_{b + 9}", **k)
Mesh.build = por_trozos


def sup_mundo():
    m = Mesh(1); r = random.Random(4); NS, NR = 96, 12; prev = None; h = lambda x, y, t: alto(x, y) * (1 - min(1, t * 4)) + 34 * max(0, t - .05) ** 1.15 * (.9 + 1.2 * noise.noise(V((x * .018, y * .018, 6))) + .35 * noise.noise(V((x * .06, y * .06, 6))))
    for i in range(NR + 1):
        t = i / NR; q = 63 + 150 * t ** 1.5; row = [V((q * math.cos(j * TAU / NS), q * math.sin(j * TAU / NS), h(q * math.cos(j * TAU / NS), q * math.sin(j * TAU / NS), t) - (.1 if i == 0 else 0))) for j in range(NS)]
        if prev:
            for j in range(NS): k = (j + 1) % NS; c = mix(rgb("33504a"), rgb("3c4668"), t + .25 * r.uniform(-1, 1)); m.face((prev[j], row[j], row[k]), c, var=.06); m.face((prev[j], row[k], prev[k]), c, var=.06)
        prev = row
    for i in range(330):
        a = r.uniform(0, TAU); q = 64.5 + 62 * r.random() ** 1.7; t = ((q - 63) / 150) ** (1 / 1.5); x, y = q * math.cos(a), q * math.sin(a); pine(m, x, y, h(x, y, t) - .5, r.uniform(1.3, 2.7), ("1c3434", "31544e"), rgb("2f2632"), i)
    for i in range(70): a = i * TAU / 70 + r.uniform(-.03, .03); q = 62.9; m.rock(r.uniform(1.0, 2.0), mix(ST, ST3, r.random()), at(q * math.cos(a), q * math.sin(a), .3, s=(1, 1.3, r.uniform(.7, 1.3)), rz=a), rough=.35, sub=2, seed=i, top=rgb("7a987a"))
    _build(m, "entorno"); export("sup_mundo.glb"); (ROOT / "models" / "sup_mundo.json").write_text("{}")


def piezas():
    m = Mesh(2); pumpkin(m, 0, 0, -.1, 1.25, True, 0); m.cyl(.035, .035, .4, CRE, at(.05, 0, 1.25, rx=.3), n=5); m.rock(.11, rgb("ffb040"), at(.05, -.1, 1.46), slot="glow"); m.build("cz_cuerpo", ao=.3, dist=.4)
    m = Mesh(3); m.box((1.5, 1.5, 1.1), WD2, at(z=.55), bev=.07); [m.box((1.6, .2, 1.2), GOLD, at(0, s * .5, .55), slot="metal", bev=.03) for s in (-1, 1)]; m.box((.4, 1.62, .4), GOLD, at(z=.75), slot="metal", bev=.04); m.rock(.16, rgb("8ff0ff"), at(0, -.84, .75), slot="glow", rough=0); m.build("caja_cielo", ao=.3, dist=.5)
    m = Mesh(4)
    for i in range(12): a, b = i * TAU / 12, (i + 1) * TAU / 12; f = lambda q, z, t: V((q * math.cos(t), q * math.sin(t), z)); c = RED if i % 2 else CRE; [m.face(z, c) for z in ([f(1.9, 0, a), f(1.9, 0, b), f(1.3, .8, b), f(1.3, .8, a)], [f(1.3, .8, a), f(1.3, .8, b), f(0, 1.15, b)], [f(1.9, 0, a), f(1.3, .8, a), f(1.3, .8, b), f(1.9, 0, b)], [f(1.3, .8, a), f(0, 1.15, b), f(1.3, .8, b)])]
    for i in range(4): a = i * TAU / 4; d = V((1.8 * math.cos(a), 1.8 * math.sin(a), 0)) - V((0, 0, -2.2)); m.cyl(.02, .02, d.length, CRE, Matrix.Translation(V((.9 * math.cos(a), .9 * math.sin(a), -1.1))) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=3)
    m.build("paracaidas")
    m = Mesh(5)  # magnet pickup: a horseshoe with silver tips and a spark between them
    for i in range(9): a = math.pi * i / 8; m.box((.26, .26, .24), rgb("ff4a5a"), at(.32 * math.cos(a), 0, .1 + .32 * math.sin(a), ry=-a), slot="glow", bev=.05)
    for s in (-1, 1): m.box((.26, .26, .3), rgb("ff4a5a"), at(s * .32, 0, -.06), slot="glow", bev=.05); m.box((.27, .27, .2), rgb("f4f8ff"), at(s * .32, 0, -.31), slot="glow", bev=.04)
    for q in (-1, 1): m.box((.05, .05, .2), rgb("8ff0ff"), at(q * .06, 0, -.3 - .06 * q, ry=q * .8), slot="glow", bev=0)
    m.build("bono_iman"); murallas(); sabueso(); export("noche.glb")


def murallas():
    """Survival gates: two wall sections (2.6 wide), the arch, one door leaf and the ring that marks a place where you can pay. Front = -Y."""
    for k in (1, 2):
        m = Mesh(20 + k); r = random.Random(k)
        for j in range(5):
            z = -.9 + .72 * j; n = 3 if j % 2 else 2; xs = [-1.32, 0, 1.32] if n == 2 else [-1.32, -.62, .66, 1.32]
            for a, b in zip(xs, xs[1:]): m.box((b - a - .03, .8 - .05 * j, .7), mix(ST, ST3, r.random() * .8), at((a + b) / 2, r.uniform(-.03, .03), z), slot="prop", bev=.07, var=.07, top=ST2)
        for x in ((-1.0, 0, 1.0) if k == 1 else (-.7, .5)): m.box((.62, .74, .5), mix(ST, ST2, r.random() * .5), at(x, 0, 2.5, rz=r.uniform(-.05, .05)), slot="prop", bev=.08, top=ST2)
        for x in ((-.5, .5) if k == 1 else (-1.1, 0, 1.1)): m.cyl(.045, .045, 1.1, INK, at(x, 0, 2.75), n=5, slot="prop"); m.cyl(.1, .005, .34, INK, at(x, 0, 3.4), n=4, slot="prop")
        if k == 2: m.box((.3, .07, .5), rgb("a86aff"), at(0, -.4, 1.5, ry=.785), slot="glow", bev=.02); m.box((.3, .07, .5), rgb("a86aff"), at(0, .4, 1.5, ry=.785), slot="glow", bev=.02)
        m.build(f"pu_muro{k}", ao=.5, dist=.6)
    m = Mesh(23)
    for s in (-1, 1):
        for j in range(6): m.box((1.25 - .04 * (j % 2), 1.25 - .04 * (j % 2), .8), mix(ST, ST3, .5 * (j % 2)), at(s * 2.75, 0, -.5 + .82 * j), slot="prop", bev=.08, top=ST2)
        m.cyl(.9, .06, 1.1, rgb("3f2f5a"), at(s * 2.75, 0, 4.75, rz=.785), n=4, slot="prop", top=rgb("6a4f9a")); m.rock(.17, rgb("c08aff"), at(s * 2.75, 0, 5.4), slot="glow")
    for i in range(7): a = math.pi * (i + .5) / 7; m.box((.98, 1.0, .62), mix(ST, ST2, .4 * (i % 2)), at(2.32 * math.cos(a), 0, 3.35 + 1.25 * math.sin(a), ry=math.atan2(1.25 * math.cos(a), 2.32 * math.sin(a))), slot="prop", bev=.07, top=ST2)
    m.rock(.3, CRE, at(0, -.55, 4.75, s=(1, .8, 1.05)), slot="prop", rough=.05, sub=2); [m.box((.1, .06, .12), rgb("c08aff"), at(s * .11, -.8, 4.78), slot="glow", bev=0) for s in (-1, 1)]
    m.build("pu_arco", ao=.5, dist=.8)
    m = Mesh(24)      # one leaf, hinge at the origin, 2.1 wide
    for i in range(5): m.box((.4, .16, 3.5 + .1 * i), mix(WD, WD2, (i % 2) * .6), at(.22 + .42 * i, 0, 1.75 + .05 * i), slot="prop", bev=.03, var=.06)
    for z in (.6, 2.9): m.box((2.1, .24, .2), INK, at(1.05, 0, z), slot="prop", bev=.03); [m.rock(.07, GOLD, at(.25 + .4 * i, -.14, z), slot="metal") for i in range(5)]
    m.box((.3, .3, .5), GOLD, at(1.95, -.05, 1.8), slot="metal", bev=.05); m.box((.09, .34, .16), INK, at(1.95, -.05, 1.75), slot="prop", bev=0); m.build("pu_hoja", ao=.4, dist=.4)
    m = Mesh(25); m.ring(1.5, .07, rgb("ffd25a"), at(z=.05), slot="glow", n=36); [m.box((.34, .1, .08), rgb("ffe9a0"), at(1.5 * math.cos(i * TAU / 6), 1.5 * math.sin(i * TAU / 6), .08, rz=i * TAU / 6), slot="glow", bev=.02) for i in range(6)]; m.build("pu_aro")


def sabueso():
    """Hellhound: deep chest, thin waist, ember cracks and a mane of spikes. Faces -Y."""
    P1, P2, BR = rgb("2c2138"), rgb("5a4470"), rgb("ff6a2a")
    m = Mesh(6); m.rock(.4, P1, at(y=-.34, z=.02, s=(.82, 1.05, 1.02)), rough=.1, sub=2, top=P2); m.rock(.3, P1, at(y=.12, z=.06, s=(.78, 1.35, .8)), rough=.08, sub=2, seed=2, top=P2); m.rock(.32, P1, at(y=.52, z=.03, s=(.85, .95, .95)), rough=.1, sub=2, seed=3, top=P2)
    for i in range(7): t = i / 6; m.cyl(.085 - .03 * t, .004, .46 - .22 * t, mix(P2, P1, t), at((-1) ** i * .05, -.58 + 1.15 * t, .36 - .08 * t, rx=-.65), n=4)
    for s in (-1, 1): [m.box((.035, .05, .3 - .05 * i), BR, at(s * (.325 - .035 * i), -.36 + .2 * i, .02, rx=.35, ry=-s * .12), slot="glow", bev=0) for i in range(3)]
    m.build("sb_cuerpo", ao=.3, dist=.4)
    m = Mesh(7); m.rock(.27, P1, at(y=-.12, z=.05, s=(.95, 1.05, .9)), rough=.07, sub=2, top=P2); m.box((.25, .46, .17), P1, at(y=-.46, z=.02), bev=.05, taper=.8, top=P2); m.box((.1, .08, .07), INK, at(y=-.7, z=.08), bev=.02)
    m.box((.2, .4, .07), rgb("1c1426"), at(y=-.4, z=-.16, rx=.28), bev=.02); m.box((.15, .32, .04), BR, at(y=-.4, z=-.1, rx=.14), slot="glow", bev=0)
    for s in (-1, 1):
        [m.cyl(.026, .003, .11, CRE, at(s * .095, -.64 + .13 * i, -.09, rx=math.pi), n=4) for i in range(3)]; m.box((.12, .05, .06), rgb("ffd23a"), at(s * .13, -.345, .13, ry=s * .4, rz=s * .35), slot="glow", bev=0)
        m.cyl(.1, .006, .4, P1, at(s * .16, .08, .34, rx=-.45, ry=s * .28), n=4, top=P2)
    m.build("sb_cabeza", ao=.25, dist=.3)
    for n, g_ in (("sb_mano", 1.0), ("sb_pata", 1.25)):
        m = Mesh(8); q = .07 if g_ > 1 else -.02; m.cyl(.085, .14 * g_, .42, P1, at(y=q * .5, z=-.16, rx=q), n=6, top=P2); m.cyl(.05, .075, .36, P1, at(y=q * 1.4, z=-.48, rx=-q * 2), n=6); m.box((.17, .27, .1), P2, at(y=-.06, z=-.66), bev=.03); [m.cyl(.022, .003, .09, CRE, at(.055 * (i - 1), -.22, -.67, rx=1.75), n=4) for i in range(3)]; m.build(n)
    m = Mesh(9); F = at(rx=-.95)
    for i in range(5): m.cyl(.075 - .012 * i, .063 - .012 * i, .2, P1 if i < 3 else mix(P1, BR, .5), F @ at(z=.09), n=5, slot="solid"); F = F @ at(z=.17, rx=.2)
    m.cyl(.09, .003, .34, BR, F @ at(z=.12), n=5, slot="glow"); m.build("sb_cola")


THEME = "cas"
if __name__ == "__main__": reset(); globals()[sys.argv[1]]()
