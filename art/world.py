"""Floating islands: python art/world.py isla1 | isla2 | isla3 | decor. Writes models/<name>.glb and models/<name>.json."""
import json, math, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit import *
TAU = math.tau

ISL = {  # centre in Godot coordinates (x, y, z), radius
    "isla1": dict(c=(0, 0, 0), R=16, seed=3),
    "isla2": dict(c=(11, 3, -50), R=17.5, seed=8),
    "isla3": dict(c=(-34.9, 26, -192.8), R=22, seed=15),
}
ORDER = list(ISL)
for w in (2, 3):  # Same layout, other seeds.
    for i, k in enumerate(ORDER): ISL[f"m{w}_{k}"] = dict(ISL[k], seed=ISL[k]["seed"] + w * 20 + i)
PAL = {
    "isla1": dict(g1="6fbf4b", g2="a9d95f", path="e3c08a", cliff="9a8fa0", cliff2="7a6f88", dirt="a9764f", leaf=("4faa4a", "9ddc62"), leaf2=("f08fb4", "ffd0de"), trunk="7d5640"),
    "isla2": dict(g1="d79a3c", g2="efc65a", path="d9b48e", cliff="a58a86", cliff2="7f6574", dirt="8f5b45", leaf=("d9542f", "ffa64a"), leaf2=("c23a3f", "ff7d56"), trunk="5f4238"),
    "isla3": dict(g1="4a4152", g2="65576a", path="7b6a78", cliff="4e4356", cliff2="352c40", dirt="3b3140", leaf=("6b3fa0", "b478ff"), leaf2=("6b3fa0", "b478ff"), trunk="2e2632"),
    "m2_isla1": dict(g1="c9d9ee", g2="ffffff", path="a9b8d0", cliff="8298c0", cliff2="55689a", dirt="9fb2d2", leaf=("2f6b62", "f4faff"), leaf2=("3b7d78", "ffffff"), trunk="5b4640"),
    "m2_isla2": dict(g1="a9c4e6", g2="e6f1ff", path="8f9dbb", cliff="6f86b8", cliff2="43558c", dirt="7f97c4", leaf=("27566a", "dff0ff"), leaf2=("2f6b7a", "f0f8ff"), trunk="4d3f46"),
    "m2_isla3": dict(g1="7c9ad0", g2="c4dcff", path="6b7ba8", cliff="4c62a0", cliff2="2c3a72", dirt="5b73ae", leaf=("27566a", "dff0ff"), leaf2=("2f6b7a", "f0f8ff"), trunk="3a3650"),
    "m3_isla1": dict(g1="2f7a68", g2="62b083", path="8a7f8c", cliff="5b5585", cliff2="3a3566", dirt="4b4560", leaf=("1f8f8a", "6fe8c0"), leaf2=("5a3fa0", "b58cff"), trunk="4a3a5c"),
    "m3_isla2": dict(g1="5a3f8e", g2="9a62c0", path="8b7aa8", cliff="4d4280", cliff2="2e2760", dirt="43366b", leaf=("b03a8c", "ff8fd0"), leaf2=("5a3fa0", "b58cff"), trunk="3d2f58"),
    "m3_isla3": dict(g1="1f4f66", g2="3a8a92", path="586a88", cliff="35406e", cliff2="1f2650", dirt="2b3560", leaf=("1f8f8a", "6fe8c0"), leaf2=("b03a8c", "ff8fd0"), trunk="2c2748"),
}


def tree(m, x, y, z, s, leaf, trunk, seed):
    r = random.Random(seed)
    a = r.uniform(0, TAU); p = V((x, y, z - .2)); d = V((math.cos(a) * .16, math.sin(a) * .16, 1))
    for i in range(4):
        q = p + d * 1.05 * s; h = (q - p).length
        m.cyl((.34 - .055 * i) * s, (.29 - .055 * i) * s, h * 1.04, trunk, Matrix.Translation((p + q) / 2) @ V((0, 0, 1)).rotation_difference(q - p).to_matrix().to_4x4(), n=7, slot="prop")
        p = q; d = (d + V((r.uniform(-.14, .14), r.uniform(-.14, .14), 0)))
    c1, c2 = map(rgb, leaf)
    blobs = [(0, 0, .5, 1.75)] + [(1.25 * math.cos(a + k * TAU / 4), 1.25 * math.sin(a + k * TAU / 4), r.uniform(-.5, .25), r.uniform(1.0, 1.35)) for k in range(4)] + [(r.uniform(-.4, .4), r.uniform(-.4, .4), 1.6, 1.1)]
    for k, (bx, by, bz, br) in enumerate(blobs):
        m.rock(br * s, c1, at(p.x + bx * s, p.y + by * s, p.z + bz * s, s=(1, 1, .82)), slot="leaf", rough=.28, sub=2, seed=seed + k, top=c2, var=.07)


def column(m, x, y, z, h, col, r, broken=True):
    m.box((1.25, 1.25, .35), col, at(x, y, z + .12, rz=r), slot="prop", bev=.07)
    n = int(h / .75)
    for i in range(n):
        m.cyl(.44, .42, .74, col, at(x, y, z + .3 + .75 * i + .37, rz=i * .3, rx=.02 * (-1) ** i), n=9, slot="prop", bev=.05, top=mix(col, (1, 1, 1), .25))
    if broken: m.cyl(.42, .3, .5, col, at(x, y, z + .45 + .75 * n, rx=.35, rz=r), n=9, slot="prop")
    else: m.box((1.2, 1.2, .3), col, at(x, y, z + .45 + .75 * n, rz=r), slot="prop", bev=.07)


def lantern(m, x, y, z, glow="ffd27a"):
    m.cyl(.09, .07, 2.3, rgb("4c3a35"), at(x, y, z + 1.1), n=6, slot="prop")
    m.box((.6, .08, .08), rgb("4c3a35"), at(x + .2, y, z + 2.2), slot="prop", bev=.02)
    m.box((.26, .26, .34), rgb(glow), at(x + .45, y, z + 1.88), slot="glow", bev=.04); m.cyl(.24, .03, .2, rgb("4c3a35"), at(x + .45, y, z + 2.14), n=4, slot="prop")


def crystal(m, x, y, z, s, col, seed):
    r = random.Random(seed)
    for i in range(6):
        l = r.uniform(.7, 1.7) * s; a = i * TAU / 5
        m.cyl(.2 * s, .24 * s, l, rgb(col), at(x, y, z, rz=a) @ at(x=.22 * s * (i > 0), ry=.5 * (i > 0)) @ at(z=l / 2), n=6, slot="glow")
        m.cyl(.24 * s, .01, .35 * s, mix(rgb(col), (1, 1, 1), .5), at(x, y, z, rz=a) @ at(x=.22 * s * (i > 0), ry=.5 * (i > 0)) @ at(z=l + .17 * s), n=6, slot="glow")


def pine(m, x, y, z, s, leaf, trunk, seed):
    r = random.Random(seed); c1, c2 = map(rgb, leaf); m.cyl(.28 * s, .2 * s, 1.8 * s, trunk, at(x, y, z + .7 * s), n=7, slot="prop")
    for i in range(4): m.cyl((1.75 - .38 * i) * s, .12 * s, (1.9 - .18 * i) * s, c1, at(x, y, z + (2.1 + 1.05 * i) * s, rx=r.uniform(-.05, .05), ry=r.uniform(-.05, .05), rz=i), n=9, slot="leaf", top=c2, var=.05)


def shroom_big(m, x, y, z, s, cap, seed, glow="7dffe0"):
    r = random.Random(seed); p = V((x, y, z - .2)); d = V((r.uniform(-.16, .16), r.uniform(-.16, .16), 1)); c = rgb(cap)
    for i in range(4):
        q = p + d * .95 * s; m.cyl((.46 - .05 * i) * s, (.41 - .05 * i) * s, (q - p).length * 1.05, rgb("e6dcee"), Matrix.Translation((p + q) / 2) @ V((0, 0, 1)).rotation_difference(q - p).to_matrix().to_4x4(), n=9, slot="prop"); p = q; d = d + V((r.uniform(-.1, .1), r.uniform(-.1, .1), 0))
    T = at(p.x, p.y, p.z, rx=r.uniform(-.12, .12), ry=r.uniform(-.12, .12))
    for (r1, r2, h, z0) in ((1.75, 1.9, .3, .0), (1.9, 1.45, .55, .42), (1.45, .5, .55, .95)): m.cyl(r1 * s, r2 * s, h * s, c, T @ at(z=z0 * s), n=12, slot="leaf", top=mix(c, (1, 1, 1), .35), var=.06)
    m.cyl(1.55 * s, 1.55 * s, .06 * s, rgb(glow), T @ at(z=-.16 * s), n=12, slot="glow")
    for i in range(7): a = i * 2.4; q = .55 + .75 * ((i * .37) % 1); m.rock((.16 + .1 * r.random()) * s, rgb(glow), T @ at(q * s * math.cos(a), q * s * math.sin(a), (1.12 - .42 * q) * s, s=(1, 1, .5)), slot="glow", rough=.1)


def icicle(m, x, y, z, s, seed, col="8fd8ff"):
    r = random.Random(seed)
    for i in range(5):
        h = r.uniform(1.4, 3.4) * s * (1.25 if i == 0 else .8); a = i * 1.6; m.cyl(.42 * s, .03, h, rgb(col), at(x, y, z - .1, rz=a) @ at(x=.4 * s * (i > 0), ry=.34 * (i > 0)) @ at(z=h / 2), n=6, slot="crystal", top=(1, 1, 1))


def rune(m, x, y, z, a, s, seed, glow="6fe8ff"):
    F = at(x, y, z, rz=a, rx=.05); S = rgb("7f8fb4"); m.box((1.25 * s, .5 * s, 2.9 * s), S, F @ at(z=1.2 * s), slot="prop", bev=.14 * s, taper=.72, top=(1, 1, 1)); r = random.Random(seed)
    for sd in (-1, 1):
        for i in range(4):
            for k in range(2): m.box((.09 * s, .06, .34 * s), rgb(glow), F @ at(x=r.uniform(-.2, .2) * s, y=sd * .25 * s, z=(.65 + .5 * i) * s, ry=r.choice((-.7, 0, .7, 1.57))), slot="glow", bev=0)


def ship(m, x, y, z, a):
    """Longship wrecked in the ice."""
    F = at(x, y, z + .3, rz=a, rx=.22, ry=.1); W, W2 = rgb("7a4f3a"), rgb("a06a48"); N = 11
    sec = lambda t: (1.35 * math.sin(math.pi * min(1, max(0, .04 + t * .92))) ** .7, .1 + 2.6 * abs(2 * t - 1) ** 3.2)
    for i in range(N):
        t1, t2 = i / N, (i + 1) / N; (w1, h1), (w2, h2) = sec(t1), sec(t2); x1, x2 = (t1 - .5) * 9, (t2 - .5) * 9
        for s in (-1, 1):
            for k in range(3):
                f = lambda w, h, q: V((0, s * w * math.sin(q * 1.35), h + 1.25 * (1 - math.cos(q * 1.35)) * 1.1))
                a1, a2, b1, b2 = f(w1, h1, k / 3), f(w1, h1, (k + 1) / 3), f(w2, h2, k / 3), f(w2, h2, (k + 1) / 3)
                for q in (a1, a2): q.x = x1
                for q in (b1, b2): q.x = x2
                pts = [F @ q for q in (a1, b1, b2, a2)]; c = W2 if (k + i) % 2 else W; m.face(pts, c, "prop"); m.face(pts[::-1], mix(c, (0, 0, 0), .3), "prop")
            if 2 <= i <= 8: (w, h) = sec((i + .5) / N); m.cyl(.42, .42, .1, rgb(("d8443c", "f0e6d8", "3f7fc0")[i % 3]), F @ at((((i + .5) / N) - .5) * 9, s * (w + .08), h + 1.15, rx=1.571), n=10, slot="prop", bev=.03); m.rock(.12, rgb("e8b13c"), F @ at((((i + .5) / N) - .5) * 9, s * (w + .16), h + 1.15), slot="prop")
    m.cyl(.16, .1, 5.4, W, F @ at(z=2.7), n=7, slot="prop"); m.box((.16, 3.6, .16), W, F @ at(z=4.7), slot="prop", bev=.03)
    for i in range(5): m.box((.06, .66, 2.1 - .35 * abs(i - 1.5)), rgb("d8443c") if i % 2 else rgb("f3ead8"), F @ at(x=.12, y=-1.4 + .7 * i, z=3.65), slot="prop", bev=.02)
    H = F @ at(4.55, 0, 3.0); m.box((.4, .34, 1.3), W2, H @ at(z=.1, ry=.3), slot="prop", bev=.08); m.box((.85, .4, .42), W2, H @ at(x=.45, z=.85), slot="prop", bev=.1); m.cyl(.1, .01, .5, rgb("e8b13c"), H @ at(x=.05, z=1.2, ry=-.5), n=5, slot="prop"); m.rock(.07, rgb("ffd27a"), H @ at(x=.55, y=-.21, z=.92), slot="glow"); m.rock(.07, rgb("ffd27a"), H @ at(x=.55, y=.21, z=.92), slot="glow")


def forge(m, x, y, z, a):
    F = at(x, y, z, rz=a); S, S2, I = rgb("7d7683"), rgb("a39baa"), rgb("4d525c")
    m.cyl(2.5, 2.35, .3, S, F @ at(z=.0), n=12, slot="prop", bev=.08, top=S2)
    m.box((.75, .75, .7), rgb("76513a"), F @ at(z=.45), slot="prop", bev=.08)
    m.box((.62, .42, .22), I, F @ at(z=.9), slot="prop", bev=.05); m.box((1.15, .5, .28), I, F @ at(z=1.13), slot="prop", bev=.05, top=rgb("9aa3b0")); m.cyl(.2, .02, .55, I, F @ at(x=.8, z=1.16, ry=1.571), n=6, slot="prop")
    m.box((1.7, 1.2, 1.1), S, F @ at(y=1.75, z=.65), slot="prop", bev=.12, top=S2); m.box((1.1, .3, .55), rgb("ff8a2a"), F @ at(y=1.12, z=.75), slot="glow", bev=.05)
    m.box((1.1, .9, 1.4), S, F @ at(y=1.85, z=1.85), slot="prop", bev=.1, taper=.65, top=S2); m.box((.62, .6, 1.0), S, F @ at(y=1.85, z=2.95), slot="prop", bev=.08, top=S2)
    for i in range(5): m.rock(.16, rgb("ffb347") if i % 2 else rgb("ff6a2a"), F @ at(x=-.4 + .2 * i, y=1.05, z=.6), slot="glow", seed=i)
    for s in (-1, 1):
        for k in range(3): m.blade([(.08, .08, 0), (.07, .07, .9), (.005, .005, 1.1)], .025, rgb("aab4c0"), rgb("e4ebf2"), F @ at(x=s * (1.55 + .14 * k), y=1.2 - .2 * k, z=.15, ry=s * .12), slot="prop")


def bell(m, x, y, z, a):
    F = at(x, y, z, rz=a); W = rgb("8a4a3a")
    m.cyl(1.5, 1.4, .25, rgb("7d7683"), F, n=10, slot="prop", bev=.06, top=rgb("a39baa"))
    for s in (-1, 1): m.box((.26, .26, 3.3), W, F @ at(x=s * 1.15, z=1.7, ry=-s * .05), slot="prop", bev=.05)
    m.box((3.3, .34, .26), W, F @ at(z=3.4), slot="prop", bev=.06); m.box((2.5, .24, .2), W, F @ at(z=2.9), slot="prop", bev=.05)
    for s in (-1, 1): m.box((.5, .38, .2), W, F @ at(x=s * 1.75, z=3.5, ry=-s * .35), slot="prop", bev=.05)


def bell_body():
    m = Mesh(5); G = rgb("e2a93a")
    for z, r1, r2, h in ((-.95, .62, .5, .2), (-.62, .5, .42, .5), (-.25, .42, .3, .3), (-.06, .3, .1, .14)): m.cyl(r1, r2, h, G, at(z=z), n=14, top=rgb("ffe08a"))
    m.ring(.52, .045, rgb("b57a22"), at(z=-.78), n=14); m.rock(.13, rgb("6b5030"), at(z=-1.08))
    m.build("campana", ao=.5, dist=.6)


def island(name):
    D, P = ISL[name], {k: (rgb(v) if isinstance(v, str) else v) for k, v in PAL[name].items()}
    R, seed = D["R"], D["seed"]; m = Mesh(seed); rd = random.Random(seed); k = ORDER.index(name[-5:]); cold = name.startswith("m2"); glowy = name.startswith("m3")
    gates = {}
    for nm, j in (("entrada", k - 1), ("salida", k + 1)):
        if 0 <= j < 3:
            o = ISL[ORDER[j]]["c"]; gates[nm] = math.atan2(-(o[2] - D["c"][2]), o[0] - D["c"][0])
    main = gates.get("salida", gates.get("entrada", 0) + math.pi)
    fa, fr, ba, br = main + 1.75, .6 * R, main - 1.25, .55 * R
    if k == 2: fa, fr = gates["entrada"] + .55, .74 * R
    fx, fy, bx, by = fr * math.cos(fa), fr * math.sin(fa), br * math.cos(ba), br * math.sin(ba)
    da = lambda a, b: abs((a - b + math.pi) % TAU - math.pi)
    def rad(a):
        w = min([1] + [da(a, g) / .32 for g in gates.values()]); w = w * w * (3 - 2 * w)
        return R * (1 + w * (.17 * noise.noise(V((1.6 * math.cos(a), 1.6 * math.sin(a), seed))) + .05 * noise.noise(V((6 * math.cos(a), 6 * math.sin(a), seed)))))
    def height(x, y):
        t = math.hypot(x, y) / rad(math.atan2(y, x))
        flat = min([1] + [math.hypot(x - q, y - w) / 5 for q, w in ((fx, fy), (bx, by))] + [max(0, da(math.atan2(y, x), g) * math.hypot(x, y) - 1.6) / 4 for g in gates.values() if t > .5])
        return flat * (.32 * noise.noise(V((x * .13, y * .13, seed))) + .9 * max(0, t - .72) * (1 + noise.noise(V((x * .2, y * .2, seed + 4))))) - .5 * max(0, t - .95) / .05 * .4 * flat
    def path(x, y):
        d = max(0, math.hypot(x, y) - 2.6)
        for tx, ty in [(R * math.cos(g), R * math.sin(g)) for g in gates.values()] + [(fx, fy)] + [(bx, by)]:
            t = max(0, min(1, (x * tx + y * ty) / (tx * tx + ty * ty))); d = min(d, math.hypot(x - tx * t, y - ty * t) - .75)
        return d + .5 * noise.noise(V((x * .6, y * .6, 2)))
    NS, NR = 88, 24
    ang = lambda i, j: (j + .5 * (i % 2)) * TAU / NS
    top = [[V((0, 0, height(0, 0)))] * NS]
    for i in range(1, NR + 1):
        row = []
        for j in range(NS):
            a = ang(i, j); q = (i / NR) ** .8; r = rad(a) * q; j1 = .14 * (i < NR); x = r * math.cos(a) + rd.uniform(-j1, j1); y = r * math.sin(a) + rd.uniform(-j1, j1); row.append(V((x, y, height(x, y))))
        top.append(row)
    def ground(a, b, c):
        q = (a + b + c) / 3; n = noise.noise(V((q.x * .22, q.y * .22, seed + 9))); p = path(q.x, q.y)
        col = mix(P["g1"], P["g2"], .5 + .9 * n + .12 * rd.uniform(-1, 1))
        if p < .35: col = mix(P["path"], col, max(0, p) / .35 * .6)
        slot = "ground"
        if (k == 2 or glowy) and math.hypot(q.x, q.y) > 7:
            c0 = abs(noise.noise(V((q.x * .19, q.y * .19, 31))))
            if c0 < (.035 if k == 2 else .016) and p > .8: col, slot = rgb("ff7a22"), "lava"
        m.face((a, b, c), col, slot, .035)
    for j in range(NS): ground(top[0][0], top[1][j], top[1][(j + 1) % NS])
    for i in range(1, NR):
        for j in range(NS):
            j2 = (j + 1) % NS; a, b, c, d = top[i][j], top[i][j2], top[i + 1][j], top[i + 1][j2]
            if i % 2 == 0: ground(a, c, b); ground(b, c, d)
            else: ground(a, d, b); ground(a, c, d)
    # Underside: grass lip, dirt, then strata tapering to a point.
    prev = top[NR]; NB = 15; depth = R * 1.25
    for i in range(1, NB + 1):
        t = i / NB; row = []
        for j in range(NS):
            a = ang(NR, j); base = rad(a); n = noise.noise(V((2.4 * math.cos(a), 2.4 * math.sin(a), t * 4 + seed))); n2 = noise.noise(V((7 * math.cos(a), 7 * math.sin(a), t * 9)))
            r = base * (1.015 if i == 1 else max(.015, (1 - t ** 1.25) ** .8 * (1 + .30 * n + .10 * n2) * (.97 + .035 * (-1) ** i)))
            z = -.45 if i == 1 else -.45 - depth * ((i - 1) / (NB - 1)) ** 1.25 * (1 + .35 * n)
            row.append(V((r * math.cos(a), r * math.sin(a), z)))
        for j in range(NS):
            j2 = (j + 1) % NS; a, b, c, d = prev[j], prev[j2], row[j], row[j2]
            col = mix(P["g1"], (0, 0, 0), .12) if i == 1 else P["dirt"] if i <= 3 else mix(P["cliff"], P["cliff2"], (i % 3) / 2 * .7 + t * .5)
            slot = "lava" if (k == 2 or glowy) and 3 < i < 13 and abs(noise.noise(V((2.2 * math.cos(ang(0, j)), 2.2 * math.sin(ang(0, j)), t * 3 + 7)))) < .045 else "cliff"
            if slot == "lava": col = rgb("ff6a1c")
            m.face((a, c, b), col, slot, .07); m.face((b, c, d), col, slot, .07)
        prev = row
    out = dict(centro=D["c"], R=R, col=[], hierba=[], flores=[])
    g = lambda x, y, z=0: [round(x, 2), round(z, 2), round(-y, 2)]
    def solid(x, y, r, h=4): out["col"].append([*g(x, y), r, h])
    forge(m, fx, fy, height(fx, fy), fa + math.pi / 2 + math.pi); out["forja"] = g(fx, fy, height(fx, fy)); out["forja_ang"] = fa
    solid(fx, fy, .75, 1.6); q = V((fx, fy)) * (1 + 1.75 / fr); solid(q.x, q.y, 1.05)
    if True:
        bell(m, bx, by, height(bx, by), ba + math.pi / 2); out["campana"] = g(bx, by, height(bx, by) + 2.85); out["campana_ang"] = ba
        for s in (-1, 1): solid(bx - s * 1.15 * math.sin(ba), by + s * 1.15 * math.cos(ba), .22)
    used = [(fx, fy, 4.2), (bx, by, 2.8)]
    def place(t0, t1, clear, gap=.34, tries=60):
        for _ in range(tries):
            a = rd.uniform(0, TAU); r = rad(a) * rd.uniform(t0, t1); x, y = r * math.cos(a), r * math.sin(a)
            if min([9] + [da(a, q) for q in gates.values()]) < gap: continue
            if all(math.hypot(x - u, y - w) > clear + c for u, w, c in used): used.append((x, y, clear)); return x, y, height(x, y), a
        return None
    def put(n, t0, t1, clear, fn, gap=.34):
        for i in range(n):
            q = place(t0, t1, clear, gap)
            if q: fn(i, *q)
    if name == "isla1":
        # Spring feeding a waterfall.
        a = main + math.pi * .93 if da(main + math.pi * .93, main) > 1 else main + 2.6
        px, py = .74 * R * math.cos(a), .74 * R * math.sin(a); e = rad(a); used.append((px, py, 3)); d = V((math.cos(a), math.sin(a), 0)); s = V((-d.y, d.x, 0))
        for i in range(14):
            t1, t2 = i * TAU / 14, (i + 1) * TAU / 14
            m.face((V((px, py, .27)), V((px + 1.9 * math.cos(t1), py + 1.9 * math.sin(t1), .27)), V((px + 1.9 * math.cos(t2), py + 1.9 * math.sin(t2), .27))), rgb("4cc4e8"), "water", 0)
            q = V((px + 2.05 * math.cos(t1), py + 2.05 * math.sin(t1), 0))
            if (q - V((px, py, 0))).normalized().dot(d) < .85: m.rock(rd.uniform(.35, .6), P["cliff"], at(q.x, q.y, .15), slot="prop", seed=i, top=rgb("c9c3cf"))
        p0 = V((px, py, .3)) + d * 1.5; p1 = d * (e + .15) + V((0, 0, .22))
        pts = [p0, p1, p1 + d * .5 + V((0, 0, -.5)), p1 + d * .9 + V((0, 0, -2.4))] + [p1 + d * (1.05 + .02 * i) + V((0, 0, -2.4 - 2.6 * i)) for i in range(1, 11)]
        for i in range(len(pts) - 1): m.face((pts[i] - s * .8, pts[i + 1] - s * (.8 + .06 * i), pts[i + 1] + s * (.8 + .06 * i), pts[i] + s * .8), rgb("4cc4e8"), "water", 0)
        for sgn in (-1, 1):
            for i in range(4): q = p0.lerp(p1, i / 3.4) + s * sgn * 1.05; m.rock(.36, P["cliff"], at(q.x, q.y, .15), slot="prop", seed=i + 20, top=rgb("c9c3cf"))
        solid(px, py, 2.1, .9)
        def tr(i, x, y, z, a): tree(m, x, y, z, rd.uniform(.85, 1.15), PAL[name]["leaf2" if i % 3 == 0 else "leaf"], P["trunk"], i); solid(x, y, .4)
        put(11, .8, .92, 1.9, tr); put(3, .74, .86, 1.0, lambda i, x, y, z, a: (column(m, x, y, z, 1.6 + i, rgb("d9d2c5"), a), solid(x, y, .6)))
        put(3, .7, .9, .5, lambda i, x, y, z, a: lantern(m, x, y, z))
        def shroom(i, x, y, z, a):
            for q in range(3): h = .22 + .12 * q; m.cyl(.06, .05, h, rgb("f3ead8"), at(x + .25 * q, y + .2 * (q % 2), z + h / 2), n=6, slot="prop"); m.cyl(.2, .05, .16, rgb("e8504a"), at(x + .25 * q, y + .2 * (q % 2), z + h + .05), n=8, slot="prop")
        put(8, .55, .9, .3, shroom)
    elif name == "isla2":
        def tr(i, x, y, z, a): tree(m, x, y, z, rd.uniform(.9, 1.25), PAL[name]["leaf2" if i % 2 else "leaf"], P["trunk"], i + 40); solid(x, y, .42)
        St = rgb("d2bfae")
        # Broken arch around the exit, and a ring of ruined columns.
        ga = gates["salida"]; c = V((.86 * R * math.cos(ga), .86 * R * math.sin(ga), 0)); s = V((-math.sin(ga), math.cos(ga), 0))
        for sg in (-1, 1):
            q = c + s * sg * 2.7; column(m, q.x, q.y, height(q.x, q.y), 4.6, St, ga, False); solid(q.x, q.y, .62); used.append((q.x, q.y, 1))
        for i in range(9):
            if i in (6,): continue
            t = math.pi * (i + .5) / 9; q = c + s * 2.7 * math.cos(t); m.box((.95, 1.0, .75), St, Matrix.Translation(V((q.x, q.y, 5.35 + 2.4 * math.sin(t)))) @ Matrix.Rotation(ga + math.pi / 2, 4, "Z") @ Matrix.Rotation(math.pi / 2 - t, 4, "Y"), slot="prop", bev=.08, top=mix(St, (1, 1, 1), .3))
        put(7, .76, .88, 1.1, lambda i, x, y, z, a: (column(m, x, y, z, 1.2 + 1.1 * (i % 4), St, a, i % 2 == 0), solid(x, y, .62)))
        put(9, .82, .93, 1.8, tr); put(5, .7, .9, .5, lambda i, x, y, z, a: lantern(m, x, y, z))
        put(6, .5, .9, .7, lambda i, x, y, z, a: m.box((1.0, .8, .6), St, at(x, y, z + .15, rx=.2, rz=a), slot="prop", bev=.08, top=mix(St, (1, 1, 1), .3)))
    elif cold or glowy:
        lf = PAL[name]
        def pin(i, x, y, z, a): pine(m, x, y, z, rd.uniform(.85, 1.3), lf["leaf" if i % 2 else "leaf2"], P["trunk"], i); solid(x, y, .4)
        def ice(i, x, y, z, a): icicle(m, x, y, z, rd.uniform(.7, 1.15) * (1.25 if k == 2 else 1), i, "8fd8ff" if i % 3 else "b9a8ff"); solid(x, y, .85)
        def run(i, x, y, z, a): rune(m, x, y, z, a + 1.57, rd.uniform(.9, 1.35), i); solid(x, y, .75)
        def bigs(i, x, y, z, a): shroom_big(m, x, y, z, rd.uniform(.8, 1.3), ("d84a8c", "7a5cff", "2fb0a0", "f08a4a")[(i + k) % 4], i, "7dffe0" if i % 2 else "ffd0ff"); solid(x, y, .55)
        def smalls(i, x, y, z, a):
            for q in range(4): h = .25 + .16 * q; X, Y = x + .3 * math.cos(q * 2.1), y + .3 * math.sin(q * 2.1); m.cyl(.06, .05, h, rgb("e6dcee"), at(X, Y, z + h / 2), n=6, slot="prop"); m.cyl(.2, .04, .18, rgb(("7dffe0", "ff9ae0", "b9a0ff")[(i + q) % 3]), at(X, Y, z + h + .05), n=8, slot="glow")
        def glowtree(i, x, y, z, a): tree(m, x, y, z, rd.uniform(.9, 1.2), lf["leaf" if i % 2 else "leaf2"], P["trunk"], i + 80); solid(x, y, .42)
        lamp = lambda i, x, y, z, a: lantern(m, x, y, z, "ffb45a" if cold else "7dffe0")
        if cold and k == 0:
            put(13, .8, .92, 1.7, pin); put(3, .8, .9, 1.2, ice); put(4, .7, .9, .5, lamp); put(2, .78, .88, 1.0, run)
        elif cold and k == 1:
            put(1, .66, .72, 4.6, lambda i, x, y, z, a: (ship(m, x, y, z, a + 1.57), [solid(x + q * math.cos(a + 1.57), y + q * math.sin(a + 1.57), 1.35, 3) for q in (-3, -1, 1, 3)]))
            put(7, .78, .9, 1.1, run); put(8, .82, .93, 1.7, pin); put(4, .8, .92, 1.2, ice); put(4, .7, .9, .5, lamp)
        elif cold:
            put(16, .83, .94, 1.4, ice); put(6, .76, .9, 1.1, run); put(6, .75, .9, .8, lambda i, x, y, z, a: crystal(m, x, y, z, rd.uniform(.6, 1.0), "6fe8ff" if i % 2 else "a88bff", i))
        elif k == 0:
            put(9, .8, .92, 1.9, glowtree); put(5, .78, .9, 1.7, bigs); put(12, .5, .92, .4, smalls); put(4, .7, .9, .5, lamp)
        elif k == 1:
            put(13, .79, .92, 1.9, bigs); put(3, .84, .92, 1.8, glowtree); put(16, .45, .92, .4, smalls); put(4, .75, .9, .8, lambda i, x, y, z, a: crystal(m, x, y, z, .7, "ff7ad8", i))
        else:
            put(9, .82, .92, 1.8, bigs); put(11, .77, .93, .9, lambda i, x, y, z, a: crystal(m, x, y, z, rd.uniform(.7, 1.3), ("7dffe0", "ff7ad8", "a88bff")[i % 3], i)); put(14, .5, .92, .4, smalls)
    else:
        def spike(i, x, y, z, a):
            for q in range(4): h = rd.uniform(1.4, 4.2) * (1 if q else 1.3); m.cyl(.55, .08, h, rgb("3a3142"), at(x + .55 * math.cos(q * 1.9) * (q > 0), y + .55 * math.sin(q * 1.9) * (q > 0), z + h / 2 - .2, rx=.16 * math.sin(q * 2 + i), ry=.16 * math.cos(q + i)), n=6, slot="prop", top=rgb("6b5a70"))
            solid(x, y, .95)
        put(15, .84, .94, 1.3, spike); put(9, .78, .92, .8, lambda i, x, y, z, a: crystal(m, x, y, z, rd.uniform(.6, 1.1), "b06bff" if i % 3 else "ff8a3a", i))
        put(10, .5, .92, .8, lambda i, x, y, z, a: m.rock(rd.uniform(.25, .6), rgb("3f3547"), at(x, y, z), slot="prop", seed=i, top=rgb("6b5a70")))
        # Dead trees.
        def dead(i, x, y, z, a):
            m.cyl(.3, .16, 3, P["trunk"], at(x, y, z + 1.4, rx=.1), n=6, slot="prop")
            for q in range(4): m.cyl(.12, .02, 1.7, P["trunk"], at(x, y, z + 1.6 + .4 * q, rz=q * 1.9) @ at(ry=.9) @ at(z=.8), n=5, slot="prop")
            solid(x, y, .35)
        put(5, .74, .9, 1.2, dead)
    put(12, .72, .95, .7, lambda i, x, y, z, a: m.rock(rd.uniform(.3, .75), P["cliff"], at(x, y, z + .05), slot="prop", seed=i + 3, top=mix(P["cliff"], (1, 1, 1), .35)))
    # Paved plaza.
    z0 = height(0, 0); m.cyl(3.3, 3.15, .3, mix(P["cliff"], P["path"], .35), at(z=z0 - .08), n=20, slot="ground", bev=.05, top=mix(P["path"], P["cliff"], .25))
    for k2, nn in ((0, 1), (1, 6), (2, 13), (3, 19)):
        for i in range(nn):
            a = i * TAU / nn + k2 * .3; r = k2 * .93; m.cyl(.5, .44, .1, mix(P["path"], P["cliff"], rd.uniform(.35, .7)), at(r * math.cos(a), r * math.sin(a), z0 + .1, rz=a + rd.uniform(-.1, .1), s=(.92, .92, 1)), n=6, slot="ground", bev=.02)
    n = {"isla1": 2600, "isla2": 2300, "isla3": 0, "m2_isla1": 700, "m2_isla2": 500, "m2_isla3": 0, "m3_isla1": 2400, "m3_isla2": 2200, "m3_isla3": 1500}[name]
    while len(out["hierba"]) < n:
        a = rd.uniform(0, TAU); r = rad(a) * math.sqrt(rd.random()) * .97; x, y = r * math.cos(a), r * math.sin(a)
        if path(x, y) < .55 or rd.random() > .35 + .9 * (noise.noise(V((x * .3, y * .3, 5))) + .5): continue
        if any(math.hypot(x - u, y - w) < min(c, 2.4) * (1 if c > 2.5 else .3) for u, w, c in used): continue
        out["hierba"].append(g(x, y, height(x, y)))
        if len(out["hierba"]) % 14 == 0: out["flores"].append(g(x + .2, y, height(x + .2, y)))
    out["borde"] = [round(rad(-j * TAU / 72), 2) for j in range(72)]  # Godot angle: atan2(z, x)
    m.build("isla", ao=.75, dist=3.2, rays=18, skip=("glow", "lava", "water"))
    if name == "isla1": bell_body()
    export(name + ".glb"); (ROOT / "models" / f"{name}.json").write_text(json.dumps(out))


def decor():
    def mini(name, R, seed, P, trees):
        m = Mesh(seed); NS = 26; prev = None
        for i in range(10):
            t = i / 9; row = []
            for j in range(NS):
                a = j * TAU / NS; n = noise.noise(V((1.8 * math.cos(a), 1.8 * math.sin(a), t * 3 + seed))); r = R * (1 + .25 * n) * (1 if i < 2 else (1 - t ** 1.2) ** .8 + .02); row.append(V((r * math.cos(a), r * math.sin(a), 0 if i == 0 else -.4 - R * 1.5 * t ** 1.4)))
            if prev is None:
                for j in range(NS): m.face((V((0, 0, .3)), row[j], row[(j + 1) % NS]), rgb(P["g2"]), "solid")
            else:
                for j in range(NS): m.face((prev[j], row[j], row[(j + 1) % NS], prev[(j + 1) % NS]), rgb(P["g1"]) if i == 1 else mix(rgb(P["cliff"]), rgb(P["cliff2"]), t + .3 * (i % 2)), "solid", .08)
            prev = row
        for i in range(trees): a = i * 2.4; tree(m, R * .6 * math.cos(a), R * .6 * math.sin(a), 0, R * .13, P["leaf2" if i % 2 else "leaf"], rgb(P["trunk"]), seed + i)
        return m
    mini("mini1", 7, 2, PAL["isla1"], 5).build("mini1", ao=.6, dist=3, rays=12)
    mini("mini2", 5, 5, PAL["isla2"], 3).build("mini2", ao=.6, dist=3, rays=12)
    m = mini("mini3", 6, 9, PAL["isla1"], 2); [column(m, 3 * math.cos(i * 1.3), 3 * math.sin(i * 1.3), 0, 2 + i, rgb("d9d2c5"), i) for i in range(4)]; m.build("mini3", ao=.6, dist=3, rays=12)
    # A colossal sword driven through a far island.
    m = mini("coloso", 26, 12, PAL["isla1"], 6); F = at(2, 0, 62, rx=math.pi + .1, ry=.16)
    St = rgb("8f97ab"); m.blade([(4.2, 4.2, 8), (3.7, 3.7, 25), (4.1, 3.2, 40), (3.8, 3.9, 60), (3.6, 3.6, 92), (.1, .1, 118)], 1.3, St, rgb("cdd6e6"), F)
    m.box((22, 4, 3.4), rgb("b98a3c"), F @ at(z=6.5), bev=.9); m.cyl(1.7, 1.5, 16, rgb("5a4152"), F @ at(z=-3), n=10); m.rock(3, rgb("b98a3c"), F @ at(z=-12)); m.rock(1.9, rgb("6fe3ff"), F @ at(z=6.5, y=2), slot="glow"); m.rock(1.9, rgb("6fe3ff"), F @ at(z=6.5, y=-2), slot="glow")
    for i in range(9): a = i * .7; m.rock(3.4, rgb("8d8794"), at(6 * math.cos(a), 6 * math.sin(a), 0), seed=i, top=rgb("a9d95f"))
    m.build("coloso", ao=.6, dist=8, rays=12)
    m = Mesh(3); m.cyl(1.55, 1.15, .7, rgb("a79dab"), at(z=-.35, s=(1, .62, 1)), n=9, bev=.1, top=rgb("cfc6cf")); m.cyl(1.1, .1, 1.3, rgb("7f7488"), at(z=-1.3, s=(1, .62, 1)), n=8); m.build("losa", ao=.4, dist=1)
    m = Mesh(4)
    for i, (x, y, z, r) in enumerate(((0, 0, 0, 3), (3.2, .5, -.4, 2.3), (-3.1, -.3, -.5, 2.2), (1.4, 1.6, .9, 2), (-1.4, -1.2, 1, 1.9), (5.4, 0, -.9, 1.5), (-5.2, .4, -.9, 1.4))): m.rock(r, (1, 1, 1), at(x, y, z, s=(1.15, 1, .72)), sub=2, rough=.18, seed=i, var=0, slot="nube")
    m.build("nube")
    m = Mesh(6)
    for i in range(5): a = i * TAU / 5; m.face((V((0, 0, .32)), V((.13 * math.cos(a - .5), .13 * math.sin(a - .5), .36)), V((.17 * math.cos(a), .17 * math.sin(a), .38)), V((.13 * math.cos(a + .5), .13 * math.sin(a + .5), .36))), (1, 1, 1), "flor", 0)
    m.rock(.045, rgb("ffd23f"), at(z=.36), slot="flor", rough=0, var=0); m.build("flor")
    export("decor.glb")


def decor2(w):
    def mini(name, R, seed, P, fn):
        m = Mesh(seed); NS = 26; prev = None
        for i in range(10):
            t = i / 9; row = []
            for j in range(NS):
                a = j * TAU / NS; n = noise.noise(V((1.8 * math.cos(a), 1.8 * math.sin(a), t * 3 + seed))); r = R * (1 + .25 * n) * (1 if i < 2 else (1 - t ** 1.2) ** .8 + .02); row.append(V((r * math.cos(a), r * math.sin(a), 0 if i == 0 else -.4 - R * 1.5 * t ** 1.4)))
            for j in range(NS):
                j2 = (j + 1) % NS
                if prev is None: m.face((V((0, 0, .3)), row[j], row[j2]), rgb(P["g2"]), "solid")
                else: m.face((prev[j], row[j], row[j2], prev[j2]), rgb(P["g1"]) if i == 1 else mix(rgb(P["cliff"]), rgb(P["cliff2"]), t + .3 * (i % 2)), "solid", .08)
            prev = row
        fn(m, R); m.build(name, ao=.6, dist=3, rays=12)
    P1, P2 = PAL[f"m{w}_isla1"], PAL[f"m{w}_isla2"]; ps = lambda R, n: [(R * .6 * math.cos(i * 2.4), R * .6 * math.sin(i * 2.4), 0) for i in range(n)]
    if w == 2:
        mini("mini1", 7, 2, P1, lambda m, R: [pine(m, *q, .85, P1["leaf"], rgb(P1["trunk"]), i) for i, q in enumerate(ps(R, 5))]); mini("mini2", 5, 5, P2, lambda m, R: [icicle(m, *q, 1.0, i) for i, q in enumerate(ps(R, 3))]); mini("mini3", 6, 9, P2, lambda m, R: [rune(m, *q, i, 1.3, i) for i, q in enumerate(ps(R, 4))])
        def big(m, R):
            for i in range(9): h = (95 if i == 0 else 58 - 4 * i); a = i * 2.4; m.cyl(9 if i == 0 else 6, .3, h, rgb("8fc8ff"), at(0, 0, -4, rz=a) @ at(x=9 * (i > 0), ry=.33 * (i > 0) + .05) @ at(z=h / 2), n=6, slot="crystal", top=(1, 1, 1))
    else:
        mini("mini1", 7, 2, P1, lambda m, R: [shroom_big(m, *q, .9, "7a5cff" if i % 2 else "d84a8c", i) for i, q in enumerate(ps(R, 4))]); mini("mini2", 5, 5, P2, lambda m, R: [shroom_big(m, *q, 1.0, "2fb0a0", i) for i, q in enumerate(ps(R, 2))]); mini("mini3", 6, 9, P2, lambda m, R: [crystal(m, *q, 1.5, "7dffe0" if i % 2 else "ff7ad8", i) for i, q in enumerate(ps(R, 4))])
        def big(m, R): shroom_big(m, 0, 0, 0, 17, "d84a8c", 3); shroom_big(m, 15, 6, 0, 7, "7a5cff", 5); shroom_big(m, -13, -8, 0, 8, "2fb0a0", 7)
    mini("coloso", 26, 12, P1, big); export(f"decor{w}.glb")


reset(); A = sys.argv[1]
decor() if A == "decor" else decor2(int(A[-1])) if A.startswith("decor") else island(A)
