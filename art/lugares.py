"""Maps that are not islands. python art/lugares.py cas1|cas2|cas3|cas_mundo|fer1|fer2|fer3|fer_mundo
Same JSON contract as world.py, so the game treats every zone alike."""
import json, math, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
_a = sys.argv; sys.argv = ["x", "nada"]
import importlib.util
src = (Path(__file__).parent / "world.py").read_text(encoding="utf-8").split("\nreset(); A = sys.argv[1]")[0]
exec(compile(src, "world.py", "exec")); sys.argv = _a
from kit import *

# Godot centres; shapes: ("rect", half x, half z) or ("circ", radius)
Z = {
    "cas1": dict(c=(0, 0, 0), s=("rect", 17, 17)), "cas2": dict(c=(0, 0, -46), s=("rect", 13.5, 22)), "cas3": dict(c=(0, 22, -196), s=("circ", 22)),
    "fer1": dict(c=(0, 0, 0), s=("circ", 18.5)), "fer2": dict(c=(10, 0, -47), s=("circ", 19)), "fer3": dict(c=(-29, 0, -191.8), s=("circ", 21.5)),
}
ST, ST2, ST3 = rgb("7f8296"), rgb("a8abba"), rgb("5c5f74")
WD, WD2 = rgb("6d4a35"), rgb("936848")
RED, CRE, GOLD = rgb("c8343f"), rgb("f4ead6"), rgb("e8b13c")
g = lambda x, y, z=0: [round(x, 2), round(z, 2), round(-y, 2)]


THEME = "cas"
def bell(m, x, y, z, a):
    F = at(x, y, z, rz=a)
    if THEME == "cas":
        m.cyl(1.6, 1.5, .28, ST3, F, n=10, slot="prop", bev=.06, top=ST2)
        for s in (-1, 1):
            for k in range(4): m.box((.62, .62, .82), mix(ST, ST3, .3 * (k % 2)), F @ at(s * 1.2, 0, .45 + .82 * k), slot="prop", bev=.07, top=ST2)
            m.box((.8, .8, .22), ST2, F @ at(s * 1.2, 0, 3.4), slot="prop", bev=.05); m.cyl(.36, .02, .8, rgb("7a2540"), F @ at(s * 1.2, 0, 3.9, rz=.785), n=4, slot="prop")
        m.box((3.0, .3, .3), WD, F @ at(z=3.25), slot="prop", bev=.05)
    else:
        m.cyl(1.6, 1.5, .28, rgb("d8406a"), F, n=14, slot="prop", bev=.06, top=GOLD)
        for s in (-1, 1):
            for k in range(8): m.cyl(.2, .2, .43, RED if k % 2 else CRE, F @ at(s * 1.2, 0, .3 + .43 * k), n=9, slot="prop")
        for k in range(9): t = math.pi * k / 8; m.box((.5, .42, .3), RED if k % 2 else rgb("ffd23a"), F @ at(1.2 * math.cos(t), 0, 3.5 + .75 * math.sin(t), ry=-(t - math.pi / 2)), slot="prop", bev=.04); m.rock(.12, rgb("ffe08a"), F @ at(1.2 * math.cos(t), -.27, 3.5 + .75 * math.sin(t)), slot="glow", rough=0)
        m.box((2.4, .16, .16), GOLD, F @ at(z=3.2), slot="prop", bev=.03)


def edge(s, a):
    if s[0] == "circ": return s[1]
    c, q = abs(math.cos(a)), abs(math.sin(a)); return min(s[1] / max(c, 1e-6), s[2] / max(q, 1e-6))


def masonry(m, x0, y0, x1, y1, h, th=1.1, cren=True, col=ST, bw=2.3, bh=1.15, gap=None, z0=0):
    """Wall of big blocks between two points; gap=(from, to, height) leaves an opening."""
    L = math.hypot(x1 - x0, y1 - y0); a = math.atan2(y1 - y0, x1 - x0); F = at(x0, y0, z0, rz=a); rows = max(1, round(h / bh))
    for r in range(rows):
        x = -(r % 2) * bw / 2
        while x < L:
            p, q = max(0, x), min(L, x + bw); x += bw
            if q - p < .15: continue
            if gap and r * bh < gap[2] - .1 and q > gap[0] and p < gap[1]:
                if p < gap[0]: q = gap[0]
                elif q > gap[1]: p = gap[1]
                else: continue
            if q - p < .1: continue
            c = mix(col, ST3 if col is ST else (0, 0, 0), m.r.uniform(0, .35)); m.box((q - p - .03, th, bh - .03), c, F @ at((p + q) / 2, 0, bh * (r + .5)), slot="prop", bev=.06, top=mix(c, (1, 1, 1), .2), var=.06)
    if cren:
        x = .5
        while x < L - .6: m.box((1.0, th * 1.1, .95), col, F @ at(x + .5, 0, rows * bh + .45), slot="prop", bev=.07, top=ST2); x += 1.9


def tower(m, x, y, r, h, roof="2f4a78", z0=0, flag="c8343f", lit=True):
    n = 12; rows = int(h / 1.3)
    for i in range(rows): m.cyl(r * (1.06 if i == 0 else 1), r, 1.28, mix(ST, ST3, m.r.uniform(0, .4)), at(x, y, z0 + 1.3 * (i + .5), rz=(i % 2) * math.pi / n), n=n, slot="prop", bev=.05, top=ST2)
    m.cyl(r * 1.0, r * 1.25, .7, ST, at(x, y, z0 + rows * 1.3 + .3), n=n, slot="prop", top=ST2)
    for i in range(n // 2 * 2):
        if i % 2 == 0: a = i * TAU / n; m.box((.75, .55, .9), ST, at(x + r * 1.12 * math.cos(a), y + r * 1.12 * math.sin(a), z0 + rows * 1.3 + 1.0, rz=a + math.pi / 2), slot="prop", bev=.06, top=ST2)
    top = z0 + rows * 1.3 + .7
    if roof:
        m.cyl(r * 1.0, r * .95, 1.6, ST, at(x, y, top + .6), n=n, slot="prop"); m.cyl(r * 1.35, .05, r * 2.7, rgb(roof), at(x, y, top + 1.3 + r * 1.35), n=n, slot="prop", top=mix(rgb(roof), (1, 1, 1), .25)); z = top + 1.3 + r * 2.7
        m.cyl(.05, .05, 2, GOLD, at(x, y, z + .7), n=5, slot="prop"); m.face([V((x, y, z + 1.7)), V((x + 1.7, y, z + 1.35)), V((x, y, z + 1.0))], rgb(flag), "prop"); m.face([V((x, y, z + 1.0)), V((x + 1.7, y, z + 1.35)), V((x, y, z + 1.7))], rgb(flag), "prop")
    if lit:
        for a in (0, 1.57, 3.14, 4.71): m.box((.12, .5, 1.1), rgb("ffc870"), at(x + r * 1.0 * math.cos(a), y + r * 1.0 * math.sin(a), z0 + h * .62, rz=a), slot="glow", bev=.03)


def torch(m, x, y, z, a, out):
    F = at(x, y, z, rz=a); m.box((.14, .5, .14), rgb("3a3140"), F @ at(y=.2), slot="prop", bev=.02); m.cyl(.11, .16, .5, WD, F @ at(y=.45, z=.15), n=6, slot="prop")
    for i in range(3): m.rock(.17 - .04 * i, rgb(("ff8a2a", "ffb84a", "ffe08a")[i]), F @ at(y=.45, z=.5 + .16 * i), slot="glow", seed=i)
    p = F @ V((0, .7, .6)); out["luces"].append([*g(p.x, p.y, p.z), "ff9a45", 9])


def banner(m, x, y, z, a, col="7a2540", w=1.3, h=3.4, em="e8b13c"):
    F = at(x, y, z, rz=a); m.box((w + .3, .12, .12), WD, F, slot="prop", bev=.02); c = rgb(col)
    for s in (1, -1):
        q = [V((-w / 2, .08 * s, 0)), V((w / 2, .08 * s, 0)), V((w / 2, .08 * s, -h)), V((0, .08 * s, -h + .55)), V((-w / 2, .08 * s, -h))]; m.face([F @ v for v in (q if s < 0 else q[::-1])], c, "prop")
    m.box((.42, .06, .42), rgb(em), F @ at(y=.12, z=-1.2, ry=.785), slot="prop", bev=.02); m.box((w, .05, .1), rgb(em), F @ at(y=.11, z=-.25), slot="prop", bev=0)


def tiles(m, s, col, col2, size=1.7, check=False, keep=lambda x, y: True, z=0):
    R = max(s[1:]); n = int(R / size) + 1
    base = [V((edge(s, i * TAU / 48) * 1.02 * math.cos(i * TAU / 48), edge(s, i * TAU / 48) * 1.02 * math.sin(i * TAU / 48), z)) for i in range(48)]
    for i in range(48): m.face((V((0, 0, z)), base[i], base[(i + 1) % 48]), mix(col, (0, 0, 0), .45), "ground")
    if s[0] == "rect": m.face([V((-s[1], -s[2], z + .002)), V((s[1], -s[2], z + .002)), V((s[1], s[2], z + .002)), V((-s[1], s[2], z + .002))], mix(col, (0, 0, 0), .45), "ground")
    for i in range(-n, n + 1):
        for j in range(-n, n + 1):
            x, y = (i + (.5 * (j % 2) if not check else 0)) * size, j * size; r = math.hypot(x, y)
            if r > .01 and r > edge(s, math.atan2(y, x)) - size * .52 and s[0] == "circ" or s[0] == "rect" and (abs(x) > s[1] - size * .3 or abs(y) > s[2] - size * .3) or not keep(x, y): continue
            c = (col if (i + j) % 2 else col2) if check else mix(col, col2, m.r.random()); m.box((size * .95, size * .95, .12), c, at(x, y, z + .01 + (0 if check else m.r.uniform(-.015, .02))), slot="ground", bev=.035, var=.05)


def coins(m, x, y, z, s, seed):
    r = random.Random(seed); m.rock(1.5 * s, GOLD, at(x, y, z, s=(1, 1, .5)), slot="prop", rough=.25, sub=2, seed=seed, top=rgb("ffe08a"))
    for i in range(16): a = r.uniform(0, TAU); q = r.uniform(.3, 1.9) * s; m.cyl(.16, .16, .05, rgb("ffd860"), at(x + q * math.cos(a), y + q * math.sin(a), z + max(.05, .72 * s * (1 - (q / s / 1.6) ** 2)), rx=r.uniform(-.6, .6), ry=r.uniform(-.6, .6)), n=8, slot="prop")
    for i in range(4): a = r.uniform(0, TAU); q = r.uniform(.2, 1.1) * s; m.rock(.13, rgb(("ff4d6a", "4cc8ff", "7dff9a")[i % 3]), at(x + q * math.cos(a), y + q * math.sin(a), z + .72 * s * (1 - (q / s / 1.8) ** 2) + .06), slot="glow", rough=.1)


def barrel(m, x, y, z):
    m.cyl(.36, .42, .5, WD2, at(x, y, z + .25), n=10, slot="prop"); m.cyl(.42, .36, .5, WD2, at(x, y, z + .75), n=10, slot="prop", top=mix(WD2, (1, 1, 1), .2))
    for h in (.2, .8): m.cyl(.43, .43, .08, rgb("3f4250"), at(x, y, z + h), n=10, slot="prop")


def crate(m, x, y, z, a, s=.95): m.box((s, s, s), WD2, at(x, y, z + s / 2, rz=a), slot="prop", bev=.05); m.box((s * 1.04, s * .14, s * 1.04), WD, at(x, y, z + s / 2, rz=a), slot="prop", bev=.02); m.box((s * .14, s * 1.04, s * 1.04), WD, at(x, y, z + s / 2, rz=a), slot="prop", bev=.02)


def stall(m, x, y, a, c1, c2=CRE, goods=("e8504a", "ffb347", "7fc25a")):
    F = at(x, y, 0, rz=a); m.box((3.0, 1.2, .95), WD2, F @ at(z=.48), slot="prop", bev=.05); m.box((3.2, 1.4, .12), WD, F @ at(z=1.0), slot="prop", bev=.03)
    for s in (-1, 1): m.box((.13, .13, 2.9), WD, F @ at(s * 1.5, .55, 1.45), slot="prop", bev=.02); m.box((.13, .13, 2.5), WD, F @ at(s * 1.5, -.75, 1.25), slot="prop", bev=.02)
    for i in range(8): c = c1 if i % 2 else c2; m.box((.43, 2.1, .09), c, F @ at(-1.5 + .43 * i, -.1, 2.82, rx=.2), slot="prop", bev=.01); m.box((.43, .06, .34), c, F @ at(-1.5 + .43 * i, -1.13, 2.45), slot="prop", bev=.01)
    for i in range(11): m.rock(.16, rgb(goods[i % len(goods)]), F @ at(-1.25 + .25 * i, -.2 + .2 * (i % 3), 1.14), slot="prop", seed=i, rough=.1)


def brazier(m, x, y, z, out, col="ff8a2a", s=1.0, li=11):
    m.cyl(.45 * s, .3 * s, .3, ST3, at(x, y, z + .15), n=8, slot="prop"); m.cyl(.16 * s, .2 * s, 1.0 * s, rgb("3a3140"), at(x, y, z + .7 * s), n=6, slot="prop"); m.cyl(.35 * s, .75 * s, .5 * s, rgb("3a3140"), at(x, y, z + 1.4 * s), n=8, slot="prop")
    for i in range(6): a = i * 2.4; m.cyl(.24 * s, .02, (.9 - .08 * i) * s, mix(rgb(col), rgb("ffe08a"), i / 8), at(x + .3 * s * math.cos(a) * (i > 0), y + .3 * s * math.sin(a) * (i > 0), z + (1.95 - .05 * i) * s, rx=.15 * math.cos(a)), n=5, slot="glow")
    out["luces"].append([*g(x, y, z + 2.4 * s), "ff9a45", li])


def bulb_string(m, a, b, n, sag=.9, cs=("ffd860", "ff6a8a", "6fe0ff", "9dff8a")):
    pr = None
    for i in range(n + 1):
        t = i / n; p = a.lerp(b, t) - V((0, 0, sag * 4 * t * (1 - t)))
        if pr is not None: d = p - pr; m.box((d.length, .03, .03), rgb("2b2438"), Matrix.Translation((p + pr) / 2) @ V((1, 0, 0)).rotation_difference(d).to_matrix().to_4x4(), slot="prop", bev=0)
        if 0 < i < n: m.rock(.13, rgb(cs[i % len(cs)]), at(p.x, p.y, p.z - .12), slot="glow", rough=0)
        pr = p


def lamp(m, x, y, out, col="ffd8a0", h=4.2):
    m.cyl(.16, .1, h, rgb("2f2a44"), at(x, y, h / 2), n=8, slot="prop"); m.cyl(.3, .2, .4, rgb("2f2a44"), at(x, y, .2), n=8, slot="prop"); m.rock(.34, rgb(col), at(x, y, h + .2), slot="glow", rough=0, sub=2); m.cyl(.38, .1, .18, rgb("2f2a44"), at(x, y, h + .55), n=8, slot="prop"); out["luces"].append([*g(x, y, h), col, 9])


def tent(m, x, y, s, c1, c2=CRE, z=0, n=16, peak="ffd860"):
    for i in range(n):
        a, b = i * TAU / n, (i + 1) * TAU / n; c = c1 if i % 2 else c2; f = lambda r, h, q: V((x + r * s * math.cos(q), y + r * s * math.sin(q), z + h * s))
        m.face([f(1, 0, a), f(1, 0, b), f(1.0, .85, b), f(1.0, .85, a)], c, "prop"); m.face([f(1.12, .8, a), f(1.12, .8, b), f(.35, 1.45, b), f(.35, 1.45, a)], c, "prop"); m.face([f(.35, 1.45, a), f(.35, 1.45, b), f(0, 2.15, b)], c, "prop"); m.face([f(1.12, .8, a), f(1.12, .66, (a + b) / 2), f(1.12, .8, b)], c, "prop")
    m.cyl(.05, .05, .5 * s, GOLD, at(x, y, z + 2.3 * s), n=5, slot="prop"); m.rock(.12 * s, rgb(peak), at(x, y, z + 2.5 * s), slot="glow", rough=0)


def finish(m, name, out, fa, fr, ba, br, clear=()):
    s = Z[name]["s"]; out["col"] = out.get("col", [])
    fx, fy, bx, by = fr * math.cos(fa), fr * math.sin(fa), br * math.cos(ba), br * math.sin(ba)
    forge(m, fx, fy, .02, fa + math.pi / 2 + math.pi); q = V((fx, fy)) * (1 + 1.75 / fr); out["col"] += [[*g(fx, fy), .75, 1.6], [*g(q.x, q.y), 1.05, 4]]
    bell(m, bx, by, .02, ba + math.pi / 2)
    for sg in (-1, 1): out["col"].append([*g(bx - sg * 1.15 * math.sin(ba), by + sg * 1.15 * math.cos(ba)), .22, 4])
    out.update(centro=Z[name]["c"], R=max(s[1:]), forja=g(fx, fy, .1), campana=g(bx, by, 2.95), borde=[round(edge(s, -j * TAU / 72), 2) for j in range(72)]); out.setdefault("hierba", []); out.setdefault("flores", [])
    m.build("isla", ao=.75, dist=3.0, rays=14, skip=("glow", "lava", "water")); export(name + ".glb"); (ROOT / "models" / f"{name}.json").write_text(json.dumps(out))


def cas1():
    m = Mesh(5); s = Z["cas1"]["s"]; H = 17; out = dict(luces=[], col=[]); solid = lambda x, y, r, h=4: out["col"].append([*g(x, y), r, h])
    tiles(m, s, rgb("6f7286"), rgb("8d90a2"), 1.75, keep=lambda x, y: math.hypot(x, y) > 3.6)
    for k, nn in ((0, 1), (1, 7), (2, 14), (3, 20)):
        for i in range(nn): a = i * TAU / nn; m.cyl(.56, .5, .13, rgb("b9a98c") if k in (0, 2) else rgb("7a2f3f"), at(k * 1.05 * math.cos(a), k * 1.05 * math.sin(a), .02, rz=a), n=6, slot="ground", bev=.03)
    masonry(m, -H - .5, H + .6, H + .5, H + .6, 6.9, gap=(H + .5 - 2.6, H + .5 + 2.6, 5.2)); masonry(m, -H - .6, -H - .5, -H - .6, H + .5, 5.8); masonry(m, H + .6, -H - .5, H + .6, H + .5, 5.8); masonry(m, -H - .5, -H - .6, H + .5, -H - .6, 5.8)
    for x, y in ((-H - .6, H + .6), (H + .6, H + .6), (-H - .6, -H - .6), (H + .6, -H - .6)): tower(m, x, y, 2.5, 9.1)
    for sx in (-1, 1): tower(m, sx * 4.7, H + 1.2, 2.0, 10.4, roof="7a2540"); banner(m, sx * 9.6, H - .02, 5.8, math.pi); torch(m, sx * 7.4, H, 2.6, math.pi, out); torch(m, sx * (H), -6, 2.8, sx * math.pi / 2, out)
    # A closed main gate behind the hero.
    m.box((5.2, .5, 5.0), WD, at(0, -H - .1, 2.5), slot="prop", bev=.1)
    for i in range(6): m.box((.12, .58, 5.0), rgb("3a3140"), at(-2.2 + .88 * i, -H - .1, 2.5), slot="prop", bev=.02)
    for x, y, a, c in ((-14.6, 3.5, -1.57, RED), (-14.6, 8.6, -1.57, rgb("3f74d0")), (14.6, 9.5, 1.57, rgb("4f9a5a"))): stall(m, x, y, a, c); [solid(x, y + q, .95, 2.5) for q in (-1, 0, 1)]
    r = random.Random(2)
    for x, y in ((14.8, -13), (13.4, -14.6), (15.2, -11.5), (-15, -14.8), (14.9, 13.9)): barrel(m, x, y, 0); solid(x, y, .45, 1.2)
    for x, y in ((-13.6, -14.6), (-15, -13), (12, -15)): crate(m, x, y, 0, r.uniform(0, 1), 1.1); solid(x, y, .7, 1.2)
    crate(m, -14.4, -13.8, 1.1, .4, .9)
    for x, y, q in ((-12.8, 14.2, .3), (-14.9, 13.2, 1.1), (-13.9, 14.0, .8)): m.cyl(.75, .75, 1.3, rgb("e0b04a"), at(x, y, .75 if q != .8 else 2.1, ry=1.571, rz=q), n=12, slot="prop", bev=.08, top=rgb("f4d27a")); solid(x, y, .8, 2)
    wx, wy = 13.2, -4.5; m.cyl(1.3, 1.3, 1.0, ST, at(wx, wy, .5), n=12, slot="prop", bev=.08, top=ST2); m.cyl(1.0, 1.0, .1, rgb("3aa0d0"), at(wx, wy, .98), n=12, slot="water")
    for sg in (-1, 1): m.box((.16, .16, 2.4), WD, at(wx + sg * 1.15, wy, 1.7), slot="prop", bev=.02)
    m.cyl(1.7, .1, 1.0, RED, at(wx, wy, 3.3, rz=.785), n=4, slot="prop"); solid(wx, wy, 1.4, 1.4)
    # Training dummies and a dead tree.
    for x, y in ((-9.5, -14.4), (-6.5, -14.6)): m.cyl(.1, .1, 1.9, WD, at(x, y, .95), n=6, slot="prop"); m.box((1.5, .13, .13), WD, at(x, y, 1.4), slot="prop", bev=.02); m.cyl(.36, .3, .9, rgb("d9b878"), at(x, y, 1.3), n=9, slot="prop"); m.rock(.27, rgb("d9b878"), at(x, y, 2.0), slot="prop", rough=.05); solid(x, y, .4, 2)
    finish(m, "cas1", out, math.pi / 2 + 1.75, 10.0, math.pi / 2 - 1.2, 9.4)


def cas2():
    m = Mesh(6); s = Z["cas2"]["s"]; X, Y = 13.5, 22; out = dict(luces=[], col=[]); solid = lambda x, y, r, h=5: out["col"].append([*g(x, y), r, h])
    tiles(m, s, rgb("4a4560"), rgb("8a86a0"), 1.8, check=True, keep=lambda x, y: abs(x) > 1.9)
    for i in range(24): m.box((3.5, 1.86, .1), rgb("a02a3a"), at(0, -Y + .95 + 1.83 * i, .02), slot="ground", bev=.02, var=.04)
    for sx in (-1, 1): m.box((.2, 2 * Y, .115), GOLD, at(sx * 1.62, 0, .02), slot="ground", bev=.01)
    W = rgb("85809c"); masonry(m, -X - .6, -Y - .5, -X - .6, Y + .5, 9.2, cren=False, col=W); masonry(m, X + .6, -Y - .5, X + .6, Y + .5, 9.2, cren=False, col=W)
    masonry(m, -X - .5, Y + .6, X + .5, Y + .6, 9.2, cren=False, col=W, gap=(X + .5 - 2.4, X + .5 + 2.4, 5.7)); masonry(m, -X - .5, -Y - .6, X + .5, -Y - .6, 9.2, cren=False, col=W, gap=(X + .5 - 2.6, X + .5 + 2.6, 5.2))
    cs = ("ff5a6a", "ffb84a", "5ab8ff", "8aff9a", "c08aff")
    for sx in (-1, 1):
        for i in range(5):
            y = -16 + 8 * i; F = at(sx * (X + .02), y, 5.2, rz=sx * math.pi / 2)  # stained glass
            for a in range(4):
                for b in range(7):
                    if b == 6 and a in (0, 3): continue
                    m.box((.44, .1, .52), rgb(cs[(a * 2 + b * 3 + i) % 5]), F @ at(-.72 + .48 * a, 0, -1.7 + .56 * b), slot="glow", bev=.02)
            m.box((2.3, .3, .25), ST2, F @ at(z=-2.15), slot="prop", bev=.04)
        for i in range(5):
            y, x = -18 + 9 * i, sx * 7.4; m.box((1.7, 1.7, .5), W, at(x, y, .2), slot="prop", bev=.1); solid(x, y, .85, 9)
            for k in range(6): m.cyl(.62, .6, 1.2, mix(W, ST2, .2), at(x, y, 1.0 + 1.2 * k, rz=k * .2), n=10, slot="prop", bev=.05, top=ST2)
            m.box((1.8, 1.8, .55), W, at(x, y, 7.9), slot="prop", bev=.1)
            banner(m, x - sx * .72, y, 6.6, -sx * math.pi / 2, "5a2a78" if i % 2 else "7a2540", .95, 2.6)
            # Arch rib to the next column line.
            for k in range(9): t = math.pi / 2 * (k + .5) / 9; dx, dz = -7.4 * math.sin(t), 3.4 * math.cos(t); m.box((math.hypot(dx, dz) * math.pi / 2 / 9 * 1.04, .7, .62), mix(W, ST2, .25 * (k % 2)), at(sx * 7.4 * math.cos(t), y, 8.2 + 3.4 * math.sin(t), ry=-sx * math.atan2(dz, dx)), slot="prop", bev=.05)
        for y in (-12.5, 12.5):  # tables
            x = sx * 11.4; m.box((1.5, 5.4, .16), WD2, at(x, y, 1.0), slot="prop", bev=.04); [m.box((1.2, .2, .95), WD, at(x, y + q, .48), slot="prop", bev=.03) for q in (-2, 2)]; [solid(x, y + q, .8, 1.2) for q in (-2, -.7, .7, 2)]
            for q in range(5): m.cyl(.2, .2, .05, GOLD, at(x + .3 * (-1) ** q, y - 2 + q, 1.1), n=9, slot="prop"); m.rock(.13, rgb(("e8504a", "d8b070", "7fc25a")[q % 3]), at(x + .3 * (-1) ** q, y - 2 + q, 1.2), slot="prop", rough=.1)
            m.cyl(.05, .05, .5, GOLD, at(x, y, 1.35), n=6, slot="prop"); m.rock(.1, rgb("ffd27a"), at(x, y, 1.68), slot="glow", rough=0)
    for y in (-13.5, 0, 13.5):  # chandeliers
        m.ring(1.5, .09, rgb("3a3140"), at(0, y, 7.0), slot="prop", n=18); m.cyl(.04, .04, 4.4, rgb("3a3140"), at(0, y, 9.2), n=4, slot="prop")
        for i in range(8): a = i * TAU / 8; m.cyl(.07, .07, .3, CRE, at(1.5 * math.cos(a), y + 1.5 * math.sin(a), 7.2), n=6, slot="prop"); m.rock(.13, rgb("ffd27a"), at(1.5 * math.cos(a), y + 1.5 * math.sin(a), 7.48), slot="glow", rough=0)
        out["luces"].append([*g(0, y, 6.2), "ffbe78", 15])
    # Fireplace.
    m.box((1.2, 4.2, 4.2), ST3, at(X - .3, 0, 2.1), slot="prop", bev=.12); m.box((1.0, 2.6, 2.2), rgb("1c1420"), at(X - .6, 0, 1.2), slot="prop", bev=.04)
    for i in range(7): m.cyl(.3, .02, 1.5 - .2 * abs(i - 3), rgb("ff9a3a" if i % 2 else "ff6a2a"), at(X - 1.15, -.9 + .3 * i, .8), n=5, slot="glow")
    out["luces"].append([*g(X - 2.2, 0, 1.6), "ff8a3a", 10]); solid(X - .4, 0, 1.6, 4); solid(X - .4, 1.5, .9, 4); solid(X - .4, -1.5, .9, 4)
    finish(m, "cas2", out, math.pi / 2 + 2.05, 9.8, math.pi / 2 - .62, 11.2)


def cas3():
    m = Mesh(7); s = Z["cas3"]["s"]; R = 22; out = dict(luces=[], col=[]); solid = lambda x, y, r, h=5: out["col"].append([*g(x, y), r, h])
    m.cyl(R + .05, R + .05, .5, ST3, at(z=-.26), n=48, slot="ground"); m.cyl(R + 1.2, R + 1.2, .5, ST3, at(z=-.3), n=48, slot="cliff")
    for k in range(1, 13):
        r0 = k * 1.72; nn = max(6, int(TAU * r0 / 2.2))
        for i in range(nn):
            a = (i + .5 * (k % 2)) * TAU / nn; w = TAU * r0 / nn * .95; c = rgb("5a5468") if k % 4 else rgb("8a3040"); m.box((1.62, w, .16), mix(c, rgb("77708a") if k % 4 else c, m.r.random()), at(r0 * math.cos(a), r0 * math.sin(a), .0, rz=a), slot="ground", bev=.035)
    m.cyl(.9, .9, .18, GOLD, at(z=.01), n=12, slot="ground", bev=.03)
    ent = -math.pi / 2
    for i in range(44):
        a = i * TAU / 44
        if abs((a - ent + math.pi) % TAU - math.pi) < .15: continue
        m.box((1.0, 3.1, 1.3), mix(ST, ST3, m.r.random() * .5), at((R + .5) * math.cos(a), (R + .5) * math.sin(a), .6, rz=a), slot="prop", bev=.08, top=ST2)
        if i % 2: m.box((1.1, 1.5, 1.1), ST, at((R + .5) * math.cos(a), (R + .5) * math.sin(a), 1.75, rz=a), slot="prop", bev=.08, top=ST2)
    for i in range(6): a = ent + (i + .5) * TAU / 6 * 1.0; brazier(m, (R - 1.6) * math.cos(a), (R - 1.6) * math.sin(a), .05, out, s=1.25); solid((R - 1.6) * math.cos(a), (R - 1.6) * math.sin(a), .8)
    for i, (a, q, z) in enumerate(((1.1, 17.6, 1.35), (1.45, 18.6, 1.0), (1.95, 18.0, 1.5), (2.5, 18.8, .9), (.55, 18.8, .9))): coins(m, q * math.cos(a), q * math.sin(a), 0, z, i); solid(q * math.cos(a), q * math.sin(a), 1.3 * z, 1.5)
    # Ribs of something the dragon ate, and broken pillars.
    B = rgb("e6dcc4")
    for sg in (-1, 1):
        for i in range(5):
            x, y = -13 + 1.5 * i, 13.2 - .9 * i * 0; p = at(-15.5 + 1.25 * i, 11 + 1.1 * i, 0, rz=.72)
            for k in range(4): t = k * .5; m.cyl(.17 - .03 * k, .14 - .03 * k, .85, B, p @ at(0, sg * (1.5 - .38 * k * k * .5), .4 + .72 * k, rx=sg * (.1 + .36 * k)), n=6, slot="prop")
    solid(-13, 13, 1.8, 2)
    for a, h in ((.05, 3.4), (3.0, 4.8), (3.6, 2.0), (-.55, 4.6)): x, y = 18.7 * math.cos(a), 18.7 * math.sin(a); column(m, x, y, 0, h, ST2, a); solid(x, y, .7)
    finish(m, "cas3", out, ent + .62, 15.6, math.pi / 2 - 1.0, 12.0)


def ring_terrain(m, cy, r0, r1, col, col2, amp, seed, z=-1.6, ys=1.6):
    NS, NR = 96, 13; prev = None
    for i in range(NR + 1):
        t = i / NR; r = r0 + (r1 - r0) * t ** 1.5; row = []
        for j in range(NS): a = j * TAU / NS; x, y = r * math.cos(a), cy + r * ys * math.sin(a); row.append(V((x, y, z + amp * max(0, t - .18) ** 1.2 * (1.1 + 1.5 * noise.noise(V((x * .021, y * .021, seed))) + .4 * noise.noise(V((x * .07, y * .07, seed)))))))
        if prev:
            for j in range(NS): k = (j + 1) % NS; c = mix(col, col2, t + .25 * m.r.uniform(-1, 1)); m.face((prev[j], row[j], row[k]), c, "solid", .06); m.face((prev[j], row[k], prev[k]), c, "solid", .06)
        prev = row


def cas_mundo():
    out = {}; m = Mesh(1); ring_terrain(m, 70, 95, 265, rgb("2f4a4a"), rgb("4a5878"), 46, 4, -6.6)
    m.cyl(112, 112, .2, rgb("26405e"), at(0, 70, -6.0, s=(1, 1.6, 1)), n=56, slot="lago"); r = random.Random(4)
    for i in range(150):
        a = r.uniform(0, TAU); q = r.uniform(121, 175); x, y = q * math.cos(a), 70 + 1.6 * q * math.sin(a); t = ((q - 95) / 170) ** (1 / 1.5); z = -6.6 + 46 * max(0, t - .18) ** 1.2 * (1.1 + 1.5 * noise.noise(V((x * .021, y * .021, 4)))); pine(m, x, y, z - .5, r.uniform(1.3, 2.4), ("22433f", "3a6a60"), rgb("3a2f36"), i)
    for i in range(16):  # village
        a = -.75 + .1 * i; q = 66 + 7 * (i % 3); x, y = q * math.cos(a), 20 + 1.1 * q * math.sin(a); z = -4.9; m.cyl(5.2, 6.5, 2.4, rgb("3f5a4a"), at(x, y, z - 1.1), n=9); F = at(x, y, z, rz=a + .3 * (i % 4)); m.box((3.6, 3.0, 2.6), rgb("b9a88c"), F @ at(z=1.3), bev=.08); m.cyl(2.9, .1, 2.2, rgb(("7a3a3a", "3f5078")[i % 2]), F @ at(z=3.6, rz=.785), n=4); [m.box((.08, .6, .7), rgb("ffcf70"), F @ at(-1.82, q2, 1.4), slot="glow", bev=.02) for q2 in (-.7, .7)]
    # Body of the castle: skirts under every zone, side towers, great tower under the arena.
    for (cx, cy, hx, hy) in ((0, 0, 18.4, 18.4), (0, 46, 14.8, 23.4)): masonry(m, cx - hx, cy - hy, cx - hx, cy + hy, 7, cren=False, z0=-7.1, bw=4, bh=2.3); masonry(m, cx + hx, cy - hy, cx + hx, cy + hy, 7, cren=False, z0=-7.1, bw=4, bh=2.3); masonry(m, cx - hx, cy - hy, cx + hx, cy - hy, 7, cren=False, z0=-7.1, bw=4, bh=2.3)
    for i in range(12): m.cyl(25.6 - .12 * i - (1.2 if i % 4 else 0), 25.5 - .12 * i - (1.2 if i % 4 else 0), 2.5, mix(ST, ST3, .2 * (i % 3)), at(0, 196, -6.9 + 2.5 * i, rz=.1 * i), n=32, bev=.08, top=ST2)
    for i in range(36): a = i * 2.399; m.box((.3, 1.0, 2.0), rgb("ffc870"), at(24.4 * math.cos(a), 24.4 * math.sin(a) + 196, -2 + 20 * (i / 36), rz=a), slot="glow", bev=.05)
    for x, y, rr, h in ((-19.5, 30, 3.0, 17), (19.5, 30, 3.0, 17), (-19.5, 62, 3.6, 24), (19.5, 62, 3.6, 24), (-31, 182, 4.2, 44), (32, 190, 4.2, 38), (-26, 216, 3.6, 34), (27, 218, 4.4, 50), (-48, 120, 3.4, 26), (-62, 158, 3.8, 32), (-44, 84, 3.0, 20)): tower(m, x, y, rr, h, z0=-7, roof=("2f4a78", "7a2540")[int(x > 0)])
    m.build("entorno", ao=.5, dist=4, rays=8)
    # Passage 1: gatehouse tunnel (z -18..-24 in Godot). Passage 2: stairs to the terrace.
    m = Mesh(2)
    for sx in (-1, 1): masonry(m, sx * 3.0, 17.2, sx * 3.0, 24, 5.2, th=.9, cren=False)
    for i in range(4): m.box((5.2, 1.6, .12), rgb("6f7286"), at(0, 18 + 1.65 * i, .0), slot="ground", bev=.03)
    m.box((7.4, 6.8, .8), ST3, at(0, 20.6, 5.7), slot="prop", bev=.1); m.build("paso1", ao=.6, dist=3, rays=12)
    m = Mesh(3); y1 = 196 - 21.5  # landing bridge at the foot of the dragon's terrace
    for i in range(6): m.box((5.6, 1.66, .5), mix(rgb("6f7286"), ST2, .3 * (i % 2)), at(0, y1 - .8 - 1.7 * i, 21.76), slot="ground", bev=.06, top=ST2); m.box((1.5, 1.66, .1), rgb("a02a3a"), at(0, y1 - .8 - 1.7 * i, 22.0), slot="ground", bev=.02)
    for sx in (-1, 1):
        for i in range(4): m.box((.7, .7, 1.5), ST, at(sx * 2.7, y1 - 1.4 - 2.7 * i, 22.5), slot="prop", bev=.08, top=ST2)
        for i in range(7): m.cyl(1.2, 1.2, 4.0, mix(ST, ST3, .3 * (i % 2)), at(sx * 1.4, y1 - 8.0, 19.4 - 4.0 * i), n=10, bev=.06)
    m.build("paso2", ao=.6, dist=3, rays=12)
    m = Mesh(4)
    for i in range(7): m.box((.16, .16, 5.2), rgb("4a4a5c"), at(-2.4 + .8 * i, 0, 2.6), bev=.02); m.cyl(.02, .12, .35, rgb("4a4a5c"), at(-2.4 + .8 * i, 0, -.1), n=4)
    for i in range(6): m.box((5.1, .2, .16), rgb("4a4a5c"), at(0, 0, .5 + .85 * i), bev=.02)
    m.build("reja", ao=.4, dist=.6)
    for n2, sx in (("puerta_i", 1), ("puerta_d", -1)):
        m = Mesh(5); m.box((2.35, .35, 5.6), WD, at(sx * 1.175, 0, 2.8), bev=.06)
        for i in range(3): m.box((2.3, .46, .3), rgb("3a3140"), at(sx * 1.175, 0, .9 + 1.9 * i), bev=.04)
        m.ring(.3, .06, GOLD, at(sx * 2.0, -.28, 2.7, rx=1.571), n=12); m.ring(.3, .06, GOLD, at(sx * 2.0, .28, 2.7, rx=1.571), n=12); m.build(n2, ao=.4, dist=.6)
    export("cas_mundo.glb"); (ROOT / "models" / "cas_mundo.json").write_text(json.dumps(out))


def fence(m, s, gates, cols, seed=0):
    n = 46
    for i in range(n):
        a = i * TAU / n
        if min([9] + [abs((a - q + math.pi) % TAU - math.pi) for q in gates]) < .17: continue
        R = edge(s, a) + .45; x, y = R * math.cos(a), R * math.sin(a); m.cyl(.13, .11, 1.7, rgb(cols[i % 2]), at(x, y, .85), n=7, slot="prop"); m.rock(.17, rgb("ffd860" if i % 2 else "6fe0ff"), at(x, y, 1.8), slot="glow", rough=0)
        b = (i + 1) * TAU / n
        if min([9] + [abs((b - q + math.pi) % TAU - math.pi) for q in gates]) < .17: continue
        q = V(((edge(s, b) + .45) * math.cos(b), (edge(s, b) + .45) * math.sin(b), 0)); d = q - V((x, y, 0))
        for z in (.6, 1.25): m.box((d.length, .09, .15), rgb("f4ead6"), at((x + q.x) / 2, (y + q.y) / 2, z, rz=math.atan2(d.y, d.x)), slot="prop", bev=.02)


def fair_floor(m, s, c1, c2, star, seed):
    R = s[1]; NS = 64; NR = 11; rd = random.Random(seed)
    for i in range(NR):
        for j in range(NS):
            r0, r1 = R * 1.04 * i / NR, R * 1.04 * (i + 1) / NR; a, b = j * TAU / NS, (j + 1) * TAU / NS; f = lambda r, q: V((r * math.cos(q), r * math.sin(q), 0)); c = mix(c1, c2, .5 + .6 * noise.noise(V((r1 * math.cos(a) * .2, r1 * math.sin(a) * .2, seed))) + rd.uniform(-.12, .12))
            m.face((f(r0, a), f(r1, a), f(r1, b), f(r0, b)) if i else (f(0, 0), f(r1, a), f(r1, b)), c, "ground", .04)
    for i in range(10): a0 = i * TAU / 10 + .1; f = lambda r, q: V((r * math.cos(q), r * math.sin(q), .03)); m.face((f(0, 0), f(3.6 if i % 2 else 1.6, a0), f(1.6 if i % 2 else 3.6, a0 + TAU / 10)), rgb(star), "ground", .03)
    m.ring(3.9, .08, CRE, at(z=.0), slot="ground", n=30)
    for i in range(170): a, q = rd.uniform(0, TAU), R * .97 * math.sqrt(rd.random()); m.box((.16, .1, .02), rgb(("ff6a8a", "ffd860", "6fe0ff", "9dff8a", "c08aff")[i % 5]), at(q * math.cos(a), q * math.sin(a), .03, rz=a * 3), slot="ground", bev=0)


def fer1():
    m = Mesh(11); s = Z["fer1"]["s"]; out = dict(luces=[], col=[]); solid = lambda x, y, r, h=5: out["col"].append([*g(x, y), r, h]); d = math.atan2(47, 10)
    fair_floor(m, s, rgb("5a4a6a"), rgb("8a6f80"), "e8b13c", 1); fence(m, s, [d, -math.pi / 2], ("e0506a", "f4ead6"))
    P = lambda a, r: (r * math.cos(a), r * math.sin(a))
    for a, c in ((2.3, RED), (2.75, rgb("3f8fd0")), (.55, rgb("8a4fc8")), (.1, rgb("e8803a"))): x, y = P(a, 15.6); stall(m, x, y, a - math.pi / 2, c, goods=("ffd23a", "ff8ab0", "6fc8ff")); [solid(x - q * math.sin(a), y + q * math.cos(a), .95, 2.5) for q in (-1, 0, 1)]
    for a in (-2.1, -1.05):  # ticket booths
        x, y = P(a, 15.4); F = at(x, y, 0, rz=a + math.pi / 2); m.box((2.2, 2.0, 2.7), rgb("d8406a"), F @ at(z=1.35), slot="prop", bev=.1); m.box((1.5, .2, 1.0), rgb("ffe08a"), F @ at(y=.98, z=1.7), slot="glow", bev=.04); m.cyl(2.0, .15, 1.5, rgb("ffd23a"), F @ at(z=3.4, rz=.785), n=4, slot="prop"); m.rock(.22, rgb("ffd860"), F @ at(z=4.2), slot="glow", rough=0); solid(x, y, 1.4)
    # Popcorn cart, balloons, bench of giant plushies.
    x, y = P(3.4, 14.8); m.box((1.7, 1.1, 1.0), RED, at(x, y, .9), slot="prop", bev=.06); m.box((1.5, .9, 1.1), rgb("ffe9b0"), at(x, y, 1.95), slot="glow", bev=.05); m.box((1.8, 1.2, .2), RED, at(x, y, 2.6), slot="prop", bev=.05); [m.ring(.4, .06, GOLD, at(x + q, y - .6, .42, rx=1.571), slot="prop", n=12) for q in (-.6, .6)]; solid(x, y, 1.1, 3)
    for k, (a, r) in enumerate(((3.9, 14.5), (-.45, 15.0))):
        x, y = P(a, r); m.cyl(.3, .3, .3, ST3, at(x, y, .15), n=8, slot="prop"); solid(x, y, .5, 2)
        for i in range(9): p = V((x + .9 * math.cos(i * 2.4) * (.4 + .07 * i), y + .9 * math.sin(i * 2.4) * (.4 + .07 * i), 3.3 + .28 * (i % 4))); q = V((x, y, .3)); dv = p - q; m.box((dv.length, .02, .02), CRE, Matrix.Translation((p + q) / 2) @ V((1, 0, 0)).rotation_difference(dv).to_matrix().to_4x4(), slot="prop", bev=0); m.rock(.42, rgb(("ff5a7a", "ffd23a", "5ac8ff", "8aff8a", "c08aff")[i % 5]), at(p.x, p.y, p.z, s=(1, 1, 1.15)), slot="prop", rough=0, sub=2, top=(1, 1, 1))
    ps = [P(a, 13.4) for a in (.95, 2.0, 3.15, 4.25, 5.6)]
    for x, y in ps: lamp(m, x, y, out); solid(x, y, .3)
    for i in range(5): a, b = ps[i], ps[(i + 1) % 5]; bulb_string(m, V((*a, 4.1)), V((*b, 4.1)), 12, .5)
    # Entrance arch behind the hero.
    for sx in (-1, 1): m.box((1.0, 1.0, 6.2), rgb("5a2a78"), at(sx * 3.4, -18.6, 3.1), slot="prop", bev=.12); [m.rock(.16, rgb(("ffd860", "ff6a8a")[i % 2]), at(sx * 3.4, -18.05, .7 + .7 * i), slot="glow", rough=0) for i in range(8)]
    m.box((8.6, .8, 1.9), rgb("d8406a"), at(0, -18.6, 6.6), slot="prop", bev=.15); out["cartel"] = g(0, -18.1, 6.6)
    finish(m, "fer1", out, d + 1.75, 9.6, d - 1.2, 9.4)


def fer2():
    m = Mesh(12); s = Z["fer2"]["s"]; out = dict(luces=[], col=[]); solid = lambda x, y, r, h=5: out["col"].append([*g(x, y), r, h]); d0 = math.atan2(-47, -10); d1 = math.atan2(52, -14); P = lambda a, r: (r * math.cos(a), r * math.sin(a))
    fair_floor(m, s, rgb("3f4a6e"), rgb("6a6f94"), "ff6a8a", 2); fence(m, s, [d0, d1], ("4fb0e0", "f4ead6"))
    for i, a in enumerate((.35, .95, 2.75, 3.4)): x, y = P(a, 15.4); tent(m, x, y, 2.1, (RED, rgb("3f8fd0"), rgb("8a4fc8"), rgb("4fae6a"))[i]); solid(x, y, 2.3)
    # Bumper cars, some crashed.
    for i, (x, y, a) in enumerate(((-5.5, 13.8, .4), (-9.5, -11.5, 2.0), (4.5, -14.2, 1.1), (14.5, -5.0, .2), (12.6, -7.8, 2.6))):
        F = at(x, y, .1, rz=a); c = rgb(("ff5a5a", "ffd23a", "5ac8ff", "8a5aff", "6fd08a")[i]); m.cyl(1.15, 1.15, .35, rgb("2b2438"), F @ at(z=.2, s=(1.25, .9, 1)), n=14, slot="prop", bev=.08); m.cyl(1.05, .85, .55, c, F @ at(z=.6, s=(1.25, .9, 1)), n=14, slot="prop", bev=.08, top=mix(c, (1, 1, 1), .4)); m.box((.9, .9, .4), rgb("3a3140"), F @ at(-.35, 0, .95), slot="prop", bev=.1); m.box((.2, .95, .7), rgb("3a3140"), F @ at(-.85, 0, 1.2), slot="prop", bev=.08); m.cyl(.04, .04, 2.6, GOLD, F @ at(-1.1, 0, 2.0), n=5, slot="prop"); m.rock(.13, rgb("ffd860"), F @ at(1.35, .4, .65), slot="glow", rough=0); m.rock(.13, rgb("ffd860"), F @ at(1.35, -.4, .65), slot="glow", rough=0); solid(x, y, 1.35, 1.3)
    # High striker.
    x, y = P(-.2, 15.2); m.box((1.2, .5, 7.0), rgb("d8406a"), at(x, y, 3.5), slot="prop", bev=.08); [m.box((.8, .56, .3), rgb(("9dff8a", "ffd860", "ff6a5a")[min(2, i // 4)]), at(x, y, 1.2 + .5 * i), slot="glow", bev=.03) for i in range(10)]; m.cyl(.6, .6, .35, GOLD, at(x, y, 7.3, rx=1.571), n=14, slot="prop"); solid(x, y, .9)
    # Giant candy.
    for i, a in enumerate((2.2, 4.1, 5.4, .65)): x, y = P(a, 13.0 + i % 2); m.cyl(.12, .12, 3.0, CRE, at(x, y, 1.5), n=7, slot="prop"); [m.ring(.95 - .24 * k, .13, rgb("ff5a8a") if k % 2 == 0 else CRE, at(x, y, 3.6, rx=1.571, rz=0), slot="prop", n=20) for k in range(4)]; solid(x, y, .35)
    ps = [P(a, 13.8) for a in (.05, 1.25, 2.45, 3.7, 5.1)]
    for x, y in ps: lamp(m, x, y, out, "ffc0e0"); solid(x, y, .3)
    for i in range(5): a, b = ps[i], ps[(i + 1) % 5]; bulb_string(m, V((*a, 4.1)), V((*b, 4.1)), 13, .5)
    finish(m, "fer2", out, d1 + 1.75, 9.8, d1 - 1.25, 9.6)


def fer3():
    m = Mesh(13); s = Z["fer3"]["s"]; R = 21.5; out = dict(luces=[], col=[]); solid = lambda x, y, r, h=5: out["col"].append([*g(x, y), r, h]); d0 = math.atan2(-52, 14)
    fair_floor(m, s, rgb("c89a5a"), rgb("e8c07a"), "d8343f", 3)
    for i in range(40):
        a = i * TAU / 40
        if abs((a - d0 + math.pi) % TAU - math.pi) < .16: continue
        m.box((1.0, 3.35, 1.0), RED if i % 2 else CRE, at((R + .6) * math.cos(a), (R + .6) * math.sin(a), .5, rz=a), slot="prop", bev=.1); m.rock(.2, rgb("ffd860"), at((R + .1) * math.cos(a), (R + .1) * math.sin(a), 1.05), slot="glow", rough=0)
        for k in range(4): r = R + 2.6 + 1.7 * k; m.box((1.7, TAU * r / 40 * .98, .9 + .8 * k), mix(rgb("5a2a48"), rgb("7a3a60"), k / 3), at(r * math.cos(a), r * math.sin(a), .45 + .4 * k, rz=a), slot="prop", bev=.05)
    cols = (RED, CRE)
    for i in range(32):  # open canvas roof: every other strip, high above the ring
        a, b = i * TAU / 32, (i + 1) * TAU / 32; f = lambda r, h, q: V((r * math.cos(q), r * math.sin(q), h)); c = cols[i % 2]
        for (r0, h0, r1, h1) in ((31, 17, 22, 24), (22, 24, 11, 32)):
            m.face([f(r0, h0, a), f(r1, h1, a), f(r1, h1, b), f(r0, h0, b)], c, "solid", .03); m.face([f(r0, h0, b), f(r1, h1, b), f(r1, h1, a), f(r0, h0, a)], mix(c, (0, 0, 0), .25), "solid", .03)
        m.face([f(31, 17, a), f(31, 15, (a + b) / 2), f(31, 17, b)], c, "solid"); m.face([f(31, 17, b), f(31, 15, (a + b) / 2), f(31, 17, a)], c, "solid")
    m.ring(11, .3, GOLD, at(z=32), n=32); m.ring(22, .14, GOLD, at(z=23.9), n=32)
    for i in range(8):
        a = d0 + (i + .5) * TAU / 8; x, y = 24.6 * math.cos(a), 24.6 * math.sin(a); m.cyl(.35, .28, 22, CRE, at(x, y, 11), n=8, slot="solid")
        for k in range(12): m.cyl(.37, .37, .75, RED, at(x, y, .9 + 1.7 * k), n=8, slot="solid")
        bulb_string(m, V((x, y, 20.8)), V((11 * math.cos(a), 11 * math.sin(a), 31.2)), 9, .3); 
        if i % 2 == 0: out["luces"].append([*g(.78 * x, .78 * y, 6.5), ("ffd8a0", "ff9ac0", "a0d8ff", "ffe0a0")[i // 2], 17])
    for i, a in enumerate((d0 + 1.9, d0 - 1.9, d0 + 2.7)):  # ball stands and fire hoop
        x, y = 18 * math.cos(a), 18 * math.sin(a)
        if i < 2: m.cyl(1.0, .75, .9, rgb("3f74d0"), at(x, y, .45), n=12, slot="prop", top=GOLD); m.rock(.95, rgb("ff5a7a") if i else rgb("ffd23a"), at(x, y, 1.8), slot="prop", rough=0, sub=2); solid(x, y, 1.05, 3)
        else: m.ring(1.6, .13, rgb("3a3140"), at(x, y, 2.6, rx=1.571, rz=a + 1.571), slot="prop", n=24); [m.cyl(.2, .02, .7, rgb("ffa03a"), at(x, y, 2.6, rz=a + 1.571) @ at(1.6 * math.cos(q * TAU / 14), 0, 1.6 * math.sin(q * TAU / 14) + .25), n=5, slot="glow") for q in range(14)]; m.cyl(.12, .3, 1.1, rgb("3a3140"), at(x, y, .5), n=6, slot="prop"); solid(x, y, 1.0, 4)
    finish(m, "fer3", out, d0 + .62, 15.6, d0 + math.pi - 1.0, 12.0)


def fer_mundo():
    out = {}; m = Mesh(1); ring_terrain(m, 75, 108, 285, rgb("2a3f5a"), rgb("3a3468"), 34, 9, -.6); NG = 30; C2 = [[V((-126 + 252 * i / NG + (3 * noise.noise(V((i * .7, j * .7, 1))) if 0 < i < NG else 0), 75 + 1.6 * (-126 + 252 * j / NG) + (4 * noise.noise(V((i * .7, j * .7, 5))) if 0 < j < NG else 0), -.58)) for i in range(NG + 1)] for j in range(NG + 1)]
    for j in range(NG):
        for i in range(NG):
            a, b, c, d = C2[j][i], C2[j][i + 1], C2[j + 1][i + 1], C2[j + 1][i]; f = lambda p: mix(rgb("2c3f63"), rgb("4a5a86"), .5 + .9 * noise.noise(V((p.x * .03, p.y * .03, 3)))); m.face((a, b, c), f(b), "solid", .07); m.face((a, c, d), f(d), "solid", .07); r = random.Random(4)
    for i in range(190):
        a = r.uniform(0, TAU); q = r.uniform(118, 185); x, y = q * math.cos(a), 75 + 1.6 * q * math.sin(a); t = ((q - 108) / 177) ** (1 / 1.5); z = -.6 + 34 * max(0, t - .18) ** 1.2 * (1.1 + 1.5 * noise.noise(V((x * .021, y * .021, 9)))); pine(m, x, y, z - .4, r.uniform(1.4, 2.6), ("1f3050", "2f4a78"), rgb("241f38"), i)
    for i, (x, y, s) in enumerate(((-34, -26, 5), (-78, 108, 7), (40, 70, 5), (44, 4, 4), (62, 34, 5.5), (36, 112, 6), (-66, 150, 8), (30, 160, 7), (-70, -42, 7))): tent(m, x, y, s, (RED, rgb("3f8fd0"), rgb("8a4fc8"), rgb("e8803a"))[i % 4], z=-.6)
    # Rollercoaster: closed curve round the first two zones, with its rails, ties and supports.
    P = [V(p) for p in ((30, -20, 5), (36, 6, 14), (45, 30, 6), (50, 54, 17), (38, 82, 8), (10, 90 - 14, 13) if False else (36, 88, 9), (28, 78, 5), (31, 60, 9), (31, 30, 4), (27, 6, 9), (22, -24, 15), (4, -36, 8), (-14, -48, 14), (0, -58, 6), (24, -50, 12), (38, -38, 6), (28, -28, 9))]
    pts = []
    for i in range(len(P)):
        a, b, c, d = P[i - 1], P[i], P[(i + 1) % len(P)], P[(i + 2) % len(P)]
        for k in range(12): t = k / 12; pts.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    N = len(pts); out["via"] = [g(p.x, p.y, p.z + .35) for p in pts]
    for i in range(N):
        p, q = pts[i], pts[(i + 1) % N]; d = q - p; M = Matrix.Translation((p + q) / 2) @ d.to_track_quat("X", "Z").to_matrix().to_4x4()
        for sg in (-1, 1): m.box((d.length * 1.03, .16, .16), rgb("ff5a7a"), M @ at(0, sg * .62, 0), bev=0)
        m.box((.22, 1.5, .12), rgb("ffd23a"), M @ at(z=-.12), bev=0); m.box((d.length * 1.03, .3, .3), rgb("6a4fb0"), M @ at(z=-.45), bev=0)
        if i % 5 == 0: h = p.z + .4; m.cyl(.2, .16, h, rgb("6a4fb0"), at(p.x, p.y, h / 2 - .6), n=6); m.cyl(.11, .11, h * 1.04, rgb("6a4fb0"), at(p.x + h * .1, p.y, h / 2 - .6, ry=-.2), n=5)
        if i % 3 == 0: m.rock(.15, rgb(("ffd860", "6fe0ff")[(i // 3) % 2]), M @ at(0, .85, .1), slot="glow", rough=0)
    m.build("entorno", ao=0)
    for k, nm in ((1, "paso1"), (2, "paso2")):
        c0, c1 = Z[f"fer{k}"]["c"], Z[f"fer{k + 1}"]["c"]; a, b = V((c0[0], -c0[2], 0)), V((c1[0], -c1[2], 0)); d = (b - a).normalized(); r0, r1 = Z[f"fer{k}"]["s"][1], Z[f"fer{k + 1}"]["s"][1]; p, q = (a + d * (r0 - .5)) if k == 1 else b - d * (r1 + 14), b - d * (r1 - .5); aw, ah = (2.9, 4.0) if k == 1 else (4.6, 8.5); L = (q - p).length; F = Matrix.Translation(p) @ Matrix.Rotation(math.atan2(d.y, d.x), 4, "Z"); m = Mesh(20 + k)
        for i in range(int(L / 1.1)): m.box((1.04, 4.6, .14), mix(WD2, WD, m.r.random()), F @ at(.55 + 1.1 * i, 0, -.03), slot="ground", bev=.03)
        for i in range(4):  # tunnel of lit arches
            x = 1.2 + i * (L - 2.4) / 3
            for j in range(9): t = math.pi * j / 8; m.box((.3, .9 if k == 1 else 1.9, .3), rgb(("d8406a", "6a4fb0")[i % 2]), F @ at(x, aw * math.cos(t), .4 + ah * math.sin(t) ** .8, rx=t - math.pi / 2 + (math.pi / 2)), slot="prop", bev=.05); m.rock(.17, rgb(("ffd860", "ff8ab0", "6fe0ff")[(i + j) % 3]), F @ at(x - .25, (aw - .2) * math.cos(t), .4 + (ah - .2) * math.sin(t) ** .8), slot="glow", rough=0)
        m.build(nm, ao=.4, dist=2, rays=10)
    m = Mesh(4)  # turnstile gate: candy bars that sink
    for i in range(7): m.cyl(.16, .16, 3.4, RED if i % 2 else CRE, at(-2.4 + .8 * i, 0, 1.7), n=8, bev=.03); m.rock(.24, rgb("ffd860"), at(-2.4 + .8 * i, 0, 3.5), slot="glow", rough=0)
    m.build("reja", ao=.3, dist=.5)
    for k, n2 in enumerate(("puerta_i", "puerta_d")):  # circus curtains
        sx = 1 if k == 0 else -1; m = Mesh(5)
        for i in range(6): m.cyl(.24, .24, 5.0, RED if i % 2 else rgb("a02a3a"), at(sx * (.2 + .4 * i), .1 * (-1) ** i, 2.5), n=8, slot="solid")
        m.box((2.5, .5, .5), GOLD, at(sx * 1.2, 0, 5.1), bev=.1); m.build(n2, ao=.3, dist=.5)
    # Ferris wheel (turns) and stand, carousel (turns), train car.
    m = Mesh(6); W = 15
    for sy in (-1, 1):
        m.ring(W, .22, rgb("ff5a7a"), at(0, sy * 1.3, 0, rx=1.571), n=36); m.ring(W * .62, .14, rgb("ffd23a"), at(0, sy * 1.3, 0, rx=1.571), n=30)
        for i in range(12): a = i * TAU / 12; m.box((W, .16, .16), rgb("f4ead6"), at(W / 2 * math.cos(a), sy * 1.3, W / 2 * math.sin(a), ry=-a), bev=0)
        for i in range(48): a = i * TAU / 48; m.rock(.2, rgb(("ffd860", "6fe0ff", "ff8ab0")[i % 3]), at(W * math.cos(a), sy * 1.6, W * math.sin(a)), slot="glow", rough=0)
    m.cyl(1.4, 1.4, 3.6, GOLD, at(rx=1.571), n=14, bev=.1); m.build("noria")
    m = Mesh(7)
    for sy in (-1, 1):
        for sx in (-1, 1): m.box((.55, .55, 18.5), rgb("6a4fb0"), at(sx * 4.2, sy * 2.3, 8.4, ry=-sx * .47), bev=.06)
    m.box((13, 8, 1.0), rgb("d8406a"), at(z=.3), bev=.12); m.build("noria_pie")
    m = Mesh(8); m.cyl(1.25, 1.0, 1.0, (1, 1, 1), at(z=-1.6), n=10, bev=.06); m.cyl(1.35, 1.55, .35, (1, 1, 1), at(z=.24), n=12, bev=.05); m.cyl(1.2, 1.2, .06, CRE, at(z=.44), n=12); m.cyl(.5, .5, .06, GOLD, at(z=.48), n=5); [m.box((.07, .07, 1.5), CRE, at(1.05 * math.cos(q), 1.05 * math.sin(q), -.6), bev=0) for q in (0, 1.57, 3.14, 4.71)]; m.build("cabina")
    m = Mesh(9); m.cyl(6.4, 6.4, .5, rgb("d8406a"), at(z=.4), n=24, bev=.1, top=rgb("e8b13c")); m.cyl(1.2, 1.2, 4.6, rgb("ffe9b0"), at(z=2.8), n=12)
    for i in range(24): a, b = i * TAU / 24, (i + 1) * TAU / 24; f = lambda r, h, q: V((r * math.cos(q), r * math.sin(q), h)); c = RED if i % 2 else CRE; m.face([f(6.9, 5.2, a), f(6.9, 5.2, b), f(0, 8.4, a)], c, "solid"); m.face([f(6.9, 5.2, b), f(6.9, 5.2, a), f(0, 5.4, a)], mix(c, (0, 0, 0), .3), "solid"); m.face([f(6.9, 5.2, a), f(6.9, 4.5, (a + b) / 2), f(6.9, 5.2, b)], c, "solid"); m.rock(.16, rgb("ffd860"), at(6.9 * math.cos(a), 6.9 * math.sin(a), 5.1), slot="glow", rough=0)
    for i in range(8):
        a = i * TAU / 8; F = at(4.6 * math.cos(a), 4.6 * math.sin(a), 1.9 + .35 * (i % 2), rz=a + math.pi / 2); c = rgb(("f4ead6", "8a6a50", "ff9ac0", "9ad0ff")[i % 4]); m.cyl(.06, .06, 4.4, GOLD, at(4.6 * math.cos(a), 4.6 * math.sin(a), 2.9), n=6); m.box((1.5, .55, .65), c, F, bev=.15); m.box((.4, .4, .95), c, F @ at(.75, 0, .5, ry=.4), bev=.1); m.box((.75, .36, .38), c, F @ at(1.1, 0, .95, ry=.35), bev=.1); [m.box((.17, .15, .8), c, F @ at(qx, qy, -.6, ry=.4 * (1 if qx > 0 else -1)), bev=.03) for qx in (-.55, .55) for qy in (-.18, .18)]; m.box((.5, .62, .2), RED, F @ at(-.05, 0, .38), bev=.05); m.box((.16, .12, .9), GOLD, F @ at(-.85, 0, .1, ry=-.5), bev=.03)
    m.build("carrusel", ao=.4, dist=2, rays=10)
    m = Mesh(10); m.box((2.3, 1.5, .8), (1, 1, 1), at(z=.5), bev=.18); m.box((.8, 1.1, .5), rgb("2b2438"), at(-.45, 0, .95), bev=.05); m.box((.8, 1.1, .5), rgb("2b2438"), at(.5, 0, .95), bev=.05); m.rock(.17, rgb("ffe08a"), at(1.2, .45, .5), slot="glow", rough=0); m.rock(.17, rgb("ffe08a"), at(1.2, -.45, .5), slot="glow", rough=0); m.build("vagon")
    export("fer_mundo.glb"); (ROOT / "models" / "fer_mundo.json").write_text(json.dumps(out))


THEME = sys.argv[1][:3]
reset(); globals()[sys.argv[1]]()
