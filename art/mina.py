"""Map 4, the mine: python art/mina.py min1..min6 | min_mundo | piezas
Closed caves (floor and props in "isla", rock shell in "techo"), a lava cavern for the parkour, and every creature that lives there."""
import sys
from pathlib import Path
_b = sys.argv; sys.argv = ["x", "nada_"]
exec(compile((Path(__file__).parent / "lugares.py").read_text(encoding="utf-8").rsplit("\nTHEME = sys.argv", 1)[0], str(Path(__file__).parent / "lugares.py"), "exec")); sys.argv = _b
Z.update({
    "min1": dict(c=(0, 0, 0), s=("circ", 17)), "min2": dict(c=(14, -3, -50), s=("circ", 18)), "min3": dict(c=(-8, -6, -101), s=("circ", 19)),
    "min4": dict(c=(10, -9, -153), s=("circ", 18)), "min5": dict(c=(0, -4, -290), s=("circ", 19)), "min6": dict(c=(-20, -9, -348), s=("circ", 23)),
})
R1, R2, R3 = rgb("4a4260"), rgb("6d6284"), rgb("2f2a42")
IR, IR2, INK, W = rgb("4a4a5c"), rgb("7c8092"), rgb("241d33"), (1, 1, 1)
CR = {"min1": "ffb84a", "min2": "5ce0ff", "min3": "ffa03a", "min4": "8dff9a", "min5": "c58aff", "min6": "ff6a8a"}
B = lambda n: V((Z[n]["c"][0], -Z[n]["c"][2], Z[n]["c"][1]))


class Suave:
    """Smooth-shaded skins with shared vertices and a colour per vertex; the rock shader adds the relief."""
    def __init__(self): self.v, self.f, self.c = [], [], []

    def grid(self, rows, col, flip=False, closed=True, skip=None):
        n = len(self.v); M = len(rows[0]); self.v += [p for q in rows for p in q]; self.c += [col(p) for q in rows for p in q]
        for i in range(len(rows) - 1):
            for j in range(M if closed else M - 1):
                k = (j + 1) % M; q = (n + i * M + j, n + i * M + k, n + (i + 1) * M + k, n + (i + 1) * M + j)
                if skip and skip(sum((self.v[x] for x in q), V((0, 0, 0))) / 4): continue
                self.f.append(q[::-1] if flip else q)

    def bola(self, r, xf, col, seed=0, rough=.35, sub=3):
        b = bmesh.new(); bmesh.ops.create_icosphere(b, subdivisions=sub, radius=r); n = len(self.v); o = V((seed * 7.3, seed * 3.1, seed * 1.7)); b.verts.ensure_lookup_table()
        for v in b.verts: d = v.co / r; self.v.append(xf @ (v.co * (1 + rough * noise.noise(d * 1.1 + o) + rough * .45 * noise.noise(d * 2.6 + o)))); self.c.append(col(self.v[-1]))
        self.f += [tuple(n + v.index for v in f.verts) for f in b.faces]; b.free()

    def torno(self, x, y, prof, col, N=22, rough=.12, seed=0):
        """A pillar turned on a lathe: prof = [(radius, z)...]."""
        rows = []
        for (r0, z0), (r1, z1) in zip(prof, prof[1:]):
            K = max(2, int(abs(z1 - z0) / 1.6))
            for i in range(K): t = i / K; u = t * t * (3 - 2 * t); rows.append((r0 + (r1 - r0) * u, z0 + (z1 - z0) * t))
        rows.append(prof[-1]); self.grid([[V((x + q * k * math.cos(j * TAU / N), y + q * k * math.sin(j * TAU / N), z)) for j in range(N) for k in [1 + rough * noise.noise(V((math.cos(j * TAU / N) * 1.4, math.sin(j * TAU / N) * 1.4, z * .16 + seed * 3.3))) * 2]] for q, z in rows], col); n = len(self.v); self.v.append(V((x, y, prof[-1][1] + .1))); self.c.append(col(self.v[-1])); self.f += [(n - N + j, n - N + (j + 1) % N, n) for j in range(N)]

    def build(self, name, slot="roca"):
        me = bpy.data.meshes.new(name); me.from_pydata(self.v, [], self.f); me.materials.append(bpy.data.materials.get(slot) or bpy.data.materials.new(slot)); me.polygons.foreach_set("use_smooth", [True] * len(me.polygons)); me.update(); a = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        for l in me.loops: a.data[l.index].color = (*self.c[l.vertex_index], 1)
        me.color_attributes.active_color = a; o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); return o


def way(a, b):
    d = B(b) - B(a); return math.atan2(d.y, d.x)


def near(a, gs, w): return any(abs((a - q + math.pi) % TAU - math.pi) < w for q in gs)


def bell(m, x, y, z, a):
    F = at(x, y, z, rz=a); m.cyl(1.55, 1.45, .28, R1, F, n=9, slot="prop", bev=.06, top=R2)
    for s in (-1, 1): m.box((.34, .34, 3.5), WD, F @ at(s * 1.2, 0, 1.75, ry=-s * .06), slot="prop", bev=.05); m.box((.42, .42, .16), IR2, F @ at(s * 1.17, 0, 2.6, ry=-s * .06), slot="prop", bev=.03)
    m.box((3.5, .4, .34), WD2, F @ at(z=3.45), slot="prop", bev=.06); m.box((2.5, .24, .22), WD, F @ at(z=2.95), slot="prop", bev=.05); m.rock(.18, rgb("ffd27a"), F @ at(1.75, -.1, 3.1), slot="glow", rough=0)


def frame(m, F, w=2.75, h=4.9, lamp=None, out=None, slot="prop"):
    """Pit props: two posts, a beam, a lantern."""
    for s in (-1, 1): m.box((.42, .42, h), WD, F @ at(s * w, 0, h / 2, ry=-s * .05), slot=slot, bev=.06, top=WD2); m.box((.2, .3, 1.3), WD2, F @ at(s * (w - .45), 0, h - .55, ry=s * .75), slot=slot, bev=.03); m.box((.5, .5, .18), IR2, F @ at(s * w, 0, .7), slot=slot, bev=.03)
    m.box((w * 2 + 1.1, .5, .46), WD2, F @ at(z=h + .1), slot=slot, bev=.07)
    if lamp: m.cyl(.02, .02, .5, IR, F @ at(z=h - .35), n=4, slot=slot); m.box((.3, .3, .4), rgb(lamp), F @ at(z=h - .75), slot="glow", bev=.05); m.cyl(.3, .04, .2, IR, F @ at(z=h - .47), n=4, slot=slot)


def rails(m, a, b, z=0, slot="ground"):
    d = b - a; L = d.length; F = Matrix.Translation((a.x, a.y, a.z + z)) @ d.to_track_quat("X", "Z").to_matrix().to_4x4()
    for i in range(int(L / .85)): m.box((.3, 2.1, .1), mix(WD, WD2, m.r.random()), F @ at(.4 + .85 * i, 0, .03, rz=m.r.uniform(-.05, .05)), slot=slot, bev=.02)
    for s in (-1, 1): m.box((L, .13, .14), IR2, F @ at(L / 2, s * .72, .13), slot=slot, bev=.02, top=rgb("b8bccc"))


def gem(m, x, y, z, s, col, seed): crystal(m, x, y, z, s, col, seed)


def cart(m, F, load="e8b13c", slot="prop"):
    m.box((2.0, 1.3, .9), IR, F @ at(z=.85), slot=slot, bev=.08, taper=1.18, top=IR2); m.box((2.5, 1.65, .14), IR2, F @ at(z=1.32), slot=slot, bev=.04); m.box((2.1, 1.3, .1), INK, F @ at(z=1.36), slot=slot, bev=.02)
    for sx in (-1, 1):
        for sy in (-1, 1): m.cyl(.34, .34, .16, INK, F @ at(sx * .65, sy * .74, .34, rx=1.571), n=10, slot=slot); m.cyl(.13, .13, .22, IR2, F @ at(sx * .65, sy * .74, .34, rx=1.571), n=6, slot=slot)
    if load:
        for i in range(7): a = i * 2.4; m.rock(.36, rgb(load) if i % 2 else R2, F @ at(.6 * math.cos(a) * (i > 0), .32 * math.sin(a) * (i > 0), 1.5 + .1 * (i % 3)), slot=slot, seed=i, rough=.3)


def room(name, seed, gates, floor, props, forge_at, bell_at, H=13.2):
    s = Z[name]["s"]; R = s[1]; out = dict(luces=[], col=[]); m = Mesh(seed); col = CR[name]; r = random.Random(seed)
    solid = lambda x, y, q, h=4: out["col"].append([*g(x, y), q, h]); P = lambda a, q: (q * math.cos(a), q * math.sin(a))
    # Floor: beaten earth with slabs and pebbles.
    NS, NR = 60, 11; c1, c2 = rgb(floor[0]), rgb(floor[1])
    for i in range(NR):
        for j in range(NS):
            r0, r1 = R * 1.05 * i / NR, R * 1.05 * (i + 1) / NR; a, b = j * TAU / NS, (j + 1) * TAU / NS; f = lambda q, t: V((q * math.cos(t), q * math.sin(t), 0)); c = mix(c1, c2, .5 + .8 * noise.noise(V((r1 * math.cos(a) * .16, r1 * math.sin(a) * .16, seed))) + r.uniform(-.1, .1)); m.face((f(r0, a), f(r1, a), f(r1, b), f(r0, b)) if i else (f(0, 0), f(r1, a), f(r1, b)), c, "ground", .04)
    for i in range(46): a, q = r.uniform(0, TAU), R * .93 * math.sqrt(r.random()); m.cyl(r.uniform(.4, 1.1), r.uniform(.35, .9), .1, mix(c2, R2, r.random()), at(q * math.cos(a), q * math.sin(a), .0, rz=a), n=r.choice((5, 6, 7)), slot="ground", bev=.03, top=mix(c2, W, .18))
    for i in range(40): a, q = r.uniform(0, TAU), R * .97 * math.sqrt(r.uniform(.4, 1)); m.rock(r.uniform(.08, .22), mix(R1, R2, r.random()), at(q * math.cos(a), q * math.sin(a), .04), slot="ground", seed=i)
    props(m, out, solid, P, r)
    for q in gates: x, y = P(q, R - .1); frame(m, at(x, y, 0, rz=q + math.pi / 2), 2.85, 5.0, "ffd27a"); out["luces"].append([*g(*P(q, R - 1.4), 3.6), "ffc070", 9])
    # Rock shell and roof: no collision and no shadow of their own.
    t = Mesh(seed + 50); sv = Suave(); hw = 3.05 / R; N = 128; tc = rgb(col)
    K = [(.35, -.5), (.45, 1.0), (.9, 2.6), (1.5, 4.4), (1.75, 6.2), (1.3, 7.8), (.1, H - 3.4), (-R * .16, H - 2.0), (-R * .42, H - .8), (-R * .72, H - .15), (-R + .01, H)]
    def perfil(z0):  # smooth curve through K, by index
        x = z0 * (len(K) - 1); k = min(int(x), len(K) - 2); f = x - k; p = [K[max(0, min(len(K) - 1, k + d))] for d in (-1, 0, 1, 2)]; h = lambda a, b, c, d: .5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f ** 3); return h(*[q[0] for q in p]), h(*[q[1] for q in p])
    rows = []
    for i in range(37):
        o, z = perfil(i / 36); pared = max(0, 1 - max(0, i - 24) / 12) * min(1, .25 + i / 8); row = []
        for jj in range(N): a = jj * TAU / N; n = V((math.cos(a) * 2.6, math.sin(a) * 2.6, z * .22 + seed)); b = max(0, 1.9 * noise.noise(n)) + .7 * max(0, noise.noise(n * 2.3)) + .28 * abs(noise.noise(n * 5)); q = max(0, R + o + b * pared); row.append(V((q * math.cos(a), q * math.sin(a), z + (.5 * noise.noise(n * 1.7) if 3 < i < 34 else 0))))
        rows.append(row)
    pc = lambda p: mix(mix(mix(R1, R2, .35), tc, .12), R3, max(0, min(1, p.z / H)) ** 1.4 * .85); sv.grid(rows, pc, flip=True, skip=lambda c: c.z < 5.15 and near(math.atan2(c.y, c.x), gates, hw))
    for i in range(26): a, q = r.uniform(0, TAU), R * .85 * math.sqrt(r.random()); h = r.uniform(1, 3.4); t.cyl(.03, r.uniform(.25, .6), h, mix(R1, R3, r.random()), at(q * math.cos(a), q * math.sin(a), H - .4 - 2.2 * (q / R) ** 2 - h / 2 + .4), n=6, top=R2)
    for i in range(9):  # crystals growing out of the wall
        a = i * TAU / 9 + r.uniform(-.2, .2)
        if near(a, gates, hw * 1.5): continue
        x, y = P(a, R + 2.1); z = r.uniform(3.4, 7); F = at(x, y, z, rz=a) @ at(ry=-1.0 + r.uniform(-.25, .25), s=1.7); [(t.cyl(.2 * q, .24 * q, 2.0 * q, rgb(col), F @ at(rz=k * 2.3) @ at(x=.14 * (k > 0), ry=.42 * (k > 0)) @ at(z=.45 * q), n=6, slot="glow"), t.cyl(.24 * q, .01, .4 * q, mix(rgb(col), W, .5), F @ at(rz=k * 2.3) @ at(x=.14 * (k > 0), ry=.42 * (k > 0)) @ at(z=1.65 * q), n=6, slot="glow")) for k, q in enumerate((1.2, .8, .65))]
    for i in range(30):  # boulders and buttresses break the wall
        a = i * TAU / 30 + r.uniform(-.06, .06)
        if near(a, gates, hw * 1.45): continue
        if i % 5 == 2: F = at(*P(a, R + .75), 0, rz=a + math.pi / 2); t.box((.55, .5, 11), WD, F @ at(z=5.4, rx=.05), slot="prop", bev=.07, top=WD2); t.box((.8, .3, .3), IR2, F @ at(y=-.1, z=2.3), slot="prop", bev=.04); t.box((.8, .3, .3), IR2, F @ at(y=-.25, z=5.6), slot="prop", bev=.04); t.box((.4, .4, 4.2), WD2, F @ at(y=1.0, z=8.6, rx=.8), slot="prop", bev=.06)
        else: q = r.uniform(1.0, 2.1); c = mix(mix(R1, R2, r.random()), tc, .15); sv.bola(q, at(*P(a, R + .75 + q * .55), r.uniform(-.2, .5), rz=a, s=(.8, 1.1, r.uniform(.8, 1.9))), lambda p, c=c: c, seed=i)
    for i in range(3): a = gates[0] + 1.2 + i * 1.75; x, y = P(a, R * .72); out["luces"].append([*g(x, y, 5.2), "%02x%02x%02x" % tuple(int(int(col[k:k + 2], 16) * .62 + v * .38) for k, v in ((0, 255), (2, 236), (4, 214))), 17])
    if name in ("min4", "min5"):  # seen from the lava cavern
        PR = [(4.6, -36), (4.8, -22), (4.5, -9), (4.3, -.6), (4.3, 5.4), (5.2, 11), (3.0, 15.0), (-3, 17.6), (-R + .01, 19.5)]; rows = []
        for (o0, z0), (o1, z1) in zip(PR, PR[1:]):
            for i in range(5): t0 = i / 5; z = z0 + (z1 - z0) * t0; o = o0 + (o1 - o0) * t0 * t0 * (3 - 2 * t0); rows.append([V(((R + o + g1) * math.cos(jj * TAU / N), (R + o + g1) * math.sin(jj * TAU / N), z)) for jj in range(N) for n in [V((math.cos(jj * TAU / N) * 3, math.sin(jj * TAU / N) * 3, z * .1 + seed + 9))] for g1 in [max(-.1, 2.6 * noise.noise(n) + .8 * noise.noise(n * 2.7)) * (0.15 if -2 < z < 6 else 1)]])
        rows.append([V((.01 * math.cos(jj * TAU / N), .01 * math.sin(jj * TAU / N), 19.5)) for jj in range(N)]); fu = Suave(); fu.grid(rows, lambda p: mix(rgb("6a4a5c"), R3, .3 + .02 * p.z), skip=lambda c: -.8 < c.z < 5.6 and near(math.atan2(c.y, c.x), gates, hw * 1.15)); fu.build("techo_fuera")
    sv.build("techo_roca")
    t.build("techo", ao=.55, dist=4.5, rays=12)
    finish(m, name, out, forge_at[0], forge_at[1], bell_at[0], bell_at[1])


def pile(m, x, y, s, col, seed):
    r = random.Random(seed)
    for i in range(11): a, q = i * 2.4, .28 * s * math.sqrt(i); m.rock(.5 * s, mix(R1, R2, r.random()) if i % 3 else rgb(col), at(x + q * 1.6 * math.cos(a), y + q * 1.6 * math.sin(a), max(.1, .8 * s - .23 * s * math.sqrt(i))), slot="prop", seed=seed + i, rough=.3, top=R2 if i % 3 else mix(rgb(col), W, .3))


def tnt(m, x, y, z, a):
    F = at(x, y, z, rz=a); [m.cyl(.13, .13, .75, rgb("e0343f"), F @ at(-.27 + .27 * (i % 3), .13 * (-1) ** i, .16 + .24 * (i // 3), ry=1.571, rz=1.571), n=8, slot="prop", top=rgb("ff7a70")) for i in range(6)]; m.box((.95, .5, .1), INK, F @ at(z=.3), slot="prop", bev=.02)


def min1():
    q0 = way("min1", "min2")
    def props(m, out, solid, P, r):
        rails(m, V((*P(q0, 1.0), 0)), V((*P(q0, 17.2), 0))); rails(m, V((*P(q0 + 2.6, 15.5), 0)), V((*P(q0, 1.2), 0)))
        F = at(*P(q0 + 2.6, 13.2), 0, rz=q0 + 2.6); cart(m, F); solid(*P(q0 + 2.6, 13.2), 1.3, 2)
        for a, z in ((q0 + 1.0, 1.2), (q0 - 1.9, 1.5), (q0 + 3.5, 1.1)): pile(m, *P(a, 14.6), z, "ffb84a", int(a * 9)); solid(*P(a, 14.6), 1.35 * z, 2)
        for a, k in ((q0 - 2.4, 14.2), (q0 - 2.55, 15.2), (q0 + 1.35, 15.3)): barrel(m, *P(a, k), 0); solid(*P(a, k), .5, 1.2)
        for a in (q0 - 2.7, q0 + 2.05): crate(m, *P(a, 14.8), 0, a, 1.15); tnt(m, *P(a, 14.8), 1.18, a); solid(*P(a, 14.8), .8, 1.6)
        # The way in caved in: boulders under a broken arch.
        a = q0 + math.pi; frame(m, at(*P(a, 16.2), 0, rz=a + math.pi / 2), 2.7, 4.8)
        for i in range(13): m.rock(1.1, mix(R1, R2, r.random()), at(*P(a + r.uniform(-.17, .17), 16.4 + r.uniform(0, .8)), .4 + .33 * i), slot="prop", seed=i, rough=.35, top=R2)
        solid(*P(a, 16.2), 2.6)
        for a in (q0 + .55, q0 - .75, q0 + 3.0): gem(m, *P(a, 15.6), 0, 1.2, "ffb84a", int(a * 5)); solid(*P(a, 15.6), .9, 2)
    room("min1", 21, [q0], ("5a4a50", "8a7068"), props, (q0 + 1.75, 9.6), (q0 - 1.2, 9.4))


def min2():
    a0, q0 = way("min2", "min1"), way("min2", "min3")
    def props(m, out, solid, P, r):
        for i, a in enumerate((a0 + .7, a0 + 1.35, a0 - 1.0, q0 + .6, q0 - .65, a0 - 1.9)): s = 1.5 + .9 * ((i * 7) % 3) / 2; gem(m, *P(a, 15.6), 0, s * 1.35, ("5ce0ff", "ff8ae0", "8dffb0")[i % 3], i); solid(*P(a, 15.6), .75 * s, 5)
        # Underground pool with glowing caps.
        x, y = P(a0 + 2.3, 13.4); m.cyl(3.0, 3.0, .12, rgb("2fb0d8"), at(x, y, .05), n=22, slot="water"); [m.rock(.45, R2, at(x + 3.05 * math.cos(i * TAU / 15), y + 3.05 * math.sin(i * TAU / 15), .12), slot="prop", seed=i, top=rgb("a8e8ff")) for i in range(15)]; solid(x, y, 2.9, .4)
        for i in range(9): a = a0 + 2.3 + .5 * math.cos(i * 2.4); q = 13.4 + 3.6 * math.sin(i * 2.4); shroom_big(m, *P(a, min(16.4, q)), 0, .32 + .1 * (i % 3), ("5ce0ff", "c58aff")[i % 2], i, "eafcff") if q > 14.8 else None
        cart(m, at(*P(a0 - 1.45, 14.4), 0, rz=1.0), "5ce0ff"); solid(*P(a0 - 1.45, 14.4), 1.3, 2)
    room("min2", 22, [a0, q0], ("3f4a6a", "6a7a9c"), props, (q0 + 1.62, 9.8), (q0 - 1.15, 9.6))


def min3():
    a0, q0 = way("min3", "min2"), way("min3", "min4")
    def props(m, out, solid, P, r):
        # A great hoist, scaffolds and machine parts round a wide open pit floor.
        for i, a in enumerate((a0 + .75, a0 - .85, q0 + .7, q0 - .7)):
            F = at(*P(a, 17.0), 0, rz=a + math.pi / 2)
            for s in (-1, 1): m.box((.3, .3, 5.4), WD, F @ at(s * 1.6, 0, 2.7), slot="prop", bev=.04); m.box((.24, .24, 4.2), WD2, F @ at(0, 0, 2.6, ry=s * .75), slot="prop", bev=.03)
            for z in (2.6, 5.3): m.box((4.0, 1.5, .18), WD2, F @ at(z=z), slot="prop", bev=.04)
            barrel(m, *(F @ V((.8, 0, 0))).xy, 2.7); tnt(m, *(F @ V((-.7, 0, 0))).xy, 2.72, a); solid(*P(a, 17.0), 1.7, 6)
        x, y = P(a0 + 2.0, 16.4); [m.cyl(1.9 - .3 * k, 1.9 - .3 * k, .5, IR if k % 2 else IR2, at(x, y, 1.9, rx=1.571, rz=a0 + 2.0 + 1.571) @ at(z=-.3 + .3 * k), n=20, slot="prop", bev=.05) for k in range(3)]; [m.box((.6, .5, .6), IR2, at(x, y, 1.9, rz=a0 + 2.0 + 1.571) @ at(2.0 * math.cos(k * TAU / 10), -.0, 2.0 * math.sin(k * TAU / 10), ry=-k * TAU / 10), slot="prop", bev=.06) for k in range(10)]; solid(x, y, 2.1)
        x, y = P(a0 - 2.0, 16.6); m.cyl(1.1, 1.1, 3.6, rgb("b8863a"), at(x, y, 1.8), n=14, slot="prop", bev=.1, top=GOLD); m.cyl(.3, .3, 3.0, IR, at(x, y, 5.0), n=8, slot="prop"); m.rock(.4, rgb("ff8a3a"), at(*P(a0 - 2.0, 15.5), 1.4), slot="glow", rough=0); solid(x, y, 1.3)
        for a in (a0 + 1.45, q0 + 1.2, q0 - 1.25): pile(m, *P(a, 16.8), 1.5, "ffa03a", int(a * 7)); solid(*P(a, 16.8), 1.9, 2)
        m.ring(9.0, .12, rgb("ffb84a"), at(z=.0), slot="ground", n=44)
        for i in range(22): a = i * TAU / 22; m.box((.9, .35, .06), rgb("ffc83a") if i % 2 else INK, at(9.6 * math.cos(a), 9.6 * math.sin(a), .03, rz=a + .8), slot="ground", bev=0)
    room("min3", 23, [a0, q0], ("6a4a44", "9a6e58"), props, (q0 + 1.72, 12.6), (q0 - 1.3, 12.2), 14.5)


def min4():
    a0, q0 = way("min4", "min3"), way("min4", "min5"); VIA = [(.35, 5.5), (.35, -5.5), (1.92, 0.0)]
    def props(m, out, solid, P, r):
        out["vias"] = []
        for a, o in VIA:
            d, l = V((math.cos(a), math.sin(a), 0)), V((-math.sin(a), math.cos(a), 0)); k = math.sqrt(17.6 ** 2 - o * o); A, C = l * o - d * k, l * o + d * k; rails(m, A, C, .0); out["vias"].append([g(A.x, A.y), g(C.x, C.y)])
            for E, s in ((A, -1), (C, 1)):  # dark mouths the carts come out of
                F = at(E.x, E.y, 0, rz=a + math.pi / 2); frame(m, F, 1.55, 2.9); m.cyl(1.5, 1.5, .3, INK, F @ at(y=-s * .55, z=1.5, rx=1.571, s=(1, 1.05, 1)), n=14, slot="prop"); m.rock(.2, rgb("ff4a4a"), F @ at(1.9, 0, 3.2), slot="glow", rough=0)
        for a in (a0 + .62, q0 + .75, a0 - .6): barrel(m, *P(a, 16.4), 0); solid(*P(a, 16.4), .5, 1.2)
        for a in (a0 + 1.0, q0 - .62): gem(m, *P(a, 16.3), 0, 1.4, "8dff9a", int(a * 5)); solid(*P(a, 16.3), .9, 3)
    room("min4", 24, [a0, q0], ("4a5a50", "74846c"), props, (q0 + 1.0, 12.4), (q0 - 1.12, 12.0))


def min5():
    a0, q0 = way("min5", "min4"), way("min5", "min6")
    def props(m, out, solid, P, r):
        S = rgb("eae6fa")
        for i in range(8):  # webs in the corners
            a = a0 + .55 + i * .72
            if near(a, [a0, q0], .3): continue
            F = at(*P(a, 18.7), 3.4 + (i % 3), rz=a + math.pi / 2)
            for k in range(8): t = k * TAU / 8; m.box((2.7, .045, .045), S, F @ at(1.35 * math.cos(t), 0, 1.35 * math.sin(t), ry=-t), slot="prop", bev=0)
            for q in (.8, 1.5, 2.2): [m.box((q * .78, .04, .04), S, F @ at(q * .93 * math.cos((k + .5) * TAU / 8), 0, q * .93 * math.sin((k + .5) * TAU / 8), ry=-(k + .5) * TAU / 8 + math.pi / 2), slot="prop", bev=0) for k in range(8)]
        for i, a in enumerate((a0 + 1.0, a0 - .9, q0 + .7, q0 - .8, a0 + 2.3)):  # cocoons and eggs
            x, y = P(a, 16.6); m.rock(.95, S, at(x, y, 1.0, s=(1, 1, 1.35)), slot="prop", rough=.12, sub=2, top=W); [m.rock(.42, rgb("e6ccff"), at(x + 1.2 * math.cos(k * 2.1), y + 1.2 * math.sin(k * 2.1), .35), slot="glow" if k == 0 else "prop", rough=.05, sub=2) for k in range(3)]; solid(x, y, 1.3, 2)
        for i, a in enumerate((a0 + 1.6, a0 - 1.55, q0 + 1.35)): gem(m, *P(a, 17.0), 0, 2.0, "c58aff", i); solid(*P(a, 17.0), 1.3, 4)
        for k in range(12): t = k * TAU / 12; m.box((8.6, .07, .05), S, at(4.3 * math.cos(t), 4.3 * math.sin(t), .03, rz=t), slot="ground", bev=0)
        for q in (2.2, 4.2, 6.2, 8.2): m.ring(q, .04, S, at(z=.0), slot="ground", n=12)
    room("min5", 25, [a0, q0], ("4a3a68", "76609a"), props, (q0 + 1.65, 12.4), (q0 - 1.3, 12.2), 14)


def min6():
    a0 = way("min6", "min5")
    def props(m, out, solid, P, r):
        BO = rgb("e6dcc4")
        for i in range(5):  # burrows it has already eaten
            a = a0 + .8 + i * 1.12; x, y = P(a, 20.6); m.cyl(2.0, 2.0, .3, INK, at(x, y, 1.9, rz=a) @ at(ry=1.571), n=16, slot="prop")
            for k in range(13): t = math.pi * k / 12; m.rock(.7, mix(R1, R2, r.random()), at(x, y, .1, rz=a + math.pi / 2) @ at(2.3 * math.cos(t), 0, 2.7 * math.sin(t)), slot="prop", seed=k, top=R2)
            solid(x, y, 2.4)
        for i, a in enumerate((a0 + 1.35, a0 - .75, a0 + 3.6)):  # ribs and a skull-sized tooth or two
            for s in (-1, 1): [m.cyl(.2 - .03 * k, .16 - .03 * k, .95, BO, at(*P(a, 19.4), 0, rz=a) @ at(.0, s * (1.4 - .22 * k * k), .4 + .8 * k, rx=s * (.12 + .4 * k)), n=6, slot="prop") for k in range(4)]
            solid(*P(a, 19.4), 1.3, 2)
        for i, a in enumerate((a0 + 2.5, a0 - 1.45, a0 + 4.2)): coins(m, *P(a, 19.6), 0, 1.3, i); solid(*P(a, 19.6), 1.7, 1.5)
        for i, a in enumerate((a0 + .45, a0 - .45, a0 + 3.0)): gem(m, *P(a, 21.2), 0, 2.3, "ff6a8a", i); solid(*P(a, 21.2), 1.5, 5)
        for q in (5, 10.5, 16): m.ring(q, .22, rgb("5a3444"), at(z=-.1), slot="ground", n=40)
    room("min6", 26, [a0], ("5a3a48", "8a5a62"), props, (a0 + .62, 16.4), (a0 + math.pi - 1.0, 13.0), 17)


RUTA = [(8, 174), (11, 180), (18, 181), (25, 180), (40, 181), (55, 186), (61, 184), (65, 190), (70, 194), (73, 201), (76, 211), (76, 222), (71, 228), (65, 232), (62, 238), (52, 250), (40, 260), (32, 264), (27, 260), (21, 262), (14, 264), (9, 261), (2, 258), (50, 190), (43, 191), (83, 217), (89, 223), (94, 229), (98, 223)]
CX, CY, RX, RY, L = 8, 221, 92, 74, -35.0
GY, GZ, GX = 223.5, -4.2, 103.6          # secret grotto: axis, floor and mouth, behind a lava fall


def muro_r(a, z):
    """Radius factor of the cavern wall: big bays, ledges and lumps, and a fixed distance round the grotto mouth."""
    d = V((math.cos(a) * 2.3, math.sin(a) * 2.3, z * .035)); q = 1 + .12 * noise.noise(d) + .045 * noise.noise(d * 2.9) + .014 * noise.noise(d * 7) + .020 * math.sin(z * .62 + 5 * noise.noise(d * 1.3)) * (.6 + noise.noise(d * 2))
    y = CY + RY * q * math.sin(a); k = max(0, 1 - max(0, abs(y - GY) - 7) / 13) * max(0, 1 - max(0, abs(z - GZ - 3) - 9) / 14) if math.cos(a) > 0 else 0; k = k * k * (3 - 2 * k); return q * (1 - k) + ((GX - CX) / (RX * max(.2, math.cos(a)))) * k


def min_mundo():
    m = Mesh(1); r = random.Random(5); cx, cy, rx, ry = CX, CY, RX, RY; ro = [(B("min4"), 25), (B("min5"), 26)]; N = 256; w = Suave(); rows = []
    K = [(1.0, L - 3), (1.0, L + 40), (.985, L + 50), (.93, L + 57), (.83, L + 63), (.68, L + 68), (.5, L + 71.5), (.3, L + 73.4), (.12, L + 74), (.0005, L + 74)]
    for (k0, z0), (k1, z1) in zip(K, K[1:]):
        n = 30 if z1 - z0 > 20 else 4
        for i in range(n): t = i / n; z = z0 + (z1 - z0) * t; k = k0 + (k1 - k0) * t; rows.append([V((cx + rx * k * q * math.cos(a), cy + ry * k * q * math.sin(a), z + (2.2 * noise.noise(V((math.cos(a) * k * 5, math.sin(a) * k * 5, 3))) if z > L + 44 else 0))) for a in [j * TAU / N for j in range(N)] for q in [muro_r(a, z)]])
    low, mid, top = rgb("7a4644"), rgb("5c4358"), rgb("2c2438"); pc = lambda p: mix(mix(low, mid, (p.z - L) / 34), top, max(0, (p.z - L - 30) / 40)); hueco = lambda c: c.x > 90 and abs(c.y - GY) < 5.0 - max(0, c.z - GZ - 3.4) * .9 and GZ - .3 < c.z < GZ + 7.2
    w.grid(rows, pc, flip=True, skip=lambda c: c.z < L + 58 and any((c.xy - q.xy).length < d for q, d in ro) or hueco(c))
    for (c, d), other in zip(ro, ("min3", "min6")):  # rock behind the two rooms, so no sky shows round them
        ga = math.atan2(B(other).y - c.y, B(other).x - c.x); q = d + 1.5; M = 72; zs = [L - 3 + i * 3.2 for i in range(26)]; w.grid([[V((c.x + (q + 1.6 * noise.noise(V((math.cos(a) * 3, math.sin(a) * 3, z * .1)))) * math.cos(a), c.y + (q + 1.6 * noise.noise(V((math.cos(a) * 3, math.sin(a) * 3, z * .1)))) * math.sin(a), z)) for a in [j * TAU / M for j in range(M)]] for z in zs], pc, flip=True, skip=lambda p, c=c, ga=ga: ((p.x - cx) / rx) ** 2 + ((p.y - cy) / ry) ** 2 < .80 or (c.z - 2 < p.z < c.z + 8 and near(math.atan2(p.y - c.y, p.x - c.x), [ga], .2)))
    n = 0
    for i in range(90):  # pillars and islets, clear of every step
        if n > 30: break
        a, q = r.uniform(0, TAU), r.uniform(.45, .93); x, y = cx + rx * q * math.cos(a), cy + ry * q * math.sin(a); s = r.uniform(2, 4.4); alto = n % 4 == 0
        if any((V((x, y)) - c.xy).length < d + 4 for c, d in ro) or any(math.hypot(x - u, y - v) < s * (1.5 if alto else 1.3) + 4.2 for u, v in RUTA): continue
        h = r.uniform(7, 24); n += 1
        if alto: w.torno(x, y, [(s * 1.9, L - 2), (s * 1.15, L + 9), (s * .8, L + 28), (s * 1.0, L + 48), (s * 2.0, L + 62), (s * 3.4, L + 73)], pc, seed=i, rough=.16)
        else: w.torno(x, y, [(s * 1.35, L - 2), (s * 1.0, L + h * .3), (s * .72, L + h * .75), (s * .5, L + h), (.05, L + h + .7)], pc, seed=i, rough=.2)
        if n % 3 == 1 and not alto: [m.cyl(.5, .02, 4.4 + k, rgb("ff9a5a"), at(x, y, L + h + 1.0, rx=.35 * (k - 1), ry=.3 * (k % 2)), n=6, slot="glow") for k in range(3)]
    for i in range(70):  # stalactites
        a, q = r.uniform(0, TAU), math.sqrt(r.random()) * .84; h = r.uniform(4, 16); x, y = cx + rx * q * math.cos(a), cy + ry * q * math.sin(a); z = L + 74 - 24 * q ** 3; w.torno(x, y, [(r.uniform(1.2, 2.8), z), (.9, z - h * .35), (.4, z - h * .75), (.04, z - h)], pc, N=10, seed=i); 
    # Fallen blocks along the shore.
    for i in range(46): a = i * TAU / 46 + r.uniform(-.05, .05); q = muro_r(a, L + 2) - .015; x, y = cx + rx * q * math.cos(a), cy + ry * q * math.sin(a); (w.bola(r.uniform(2, 4.6), at(x, y, L + r.uniform(-.5, 1.5), rz=a, s=(1, 1.2, r.uniform(.6, 1.2))), pc, seed=i, sub=3) if not any((V((x, y)) - c.xy).length < d for c, d in ro) else None)
    # The falls: where they leave the wall. The first one hides the grotto.
    caidas = [[*g(GX - .4, GY, GZ + 13.5), 0.0, 11.0, 1]]
    for a, z1, an in ((1.02, 9, 7), (2.45, 15, 9), (3.3, 4, 6), (4.05, 13, 8), (5.55, 11, 8), (.55, 17, 6)): q = muro_r(a, z1); caidas.append([*g(cx + rx * q * math.cos(a), cy + ry * q * math.sin(a), z1), a, an, 0])
    for x, z, y, a, an, _ in caidas:  # a lip of rock and boulders hugging each spring
        F = at(x, -y, z, rz=a)
        for k in (-1, 1): [w.bola(1.5 + .5 * q, F @ at(-.6 - .2 * q, k * (an / 2 + .1 + .45 * q), .5 - 2.0 * q, s=(1.35, .85, 1.15)), pc, seed=int(an * 7 + q + k * 3), sub=3) for q in range(3)]
        w.bola(1.7, F @ at(-.9, 0, 1.75, s=(1.5, an * .36, .72)), pc, seed=int(an * 3), sub=3)
    # Grotto: a short cave lit by crystals, with a proper floor.
    A = 26; rows = []
    for i in range(23):
        t = i / 22; x = GX - 1.6 + 19.5 * t; ab = 1 if t < .72 else math.sqrt(max(0, 1 - ((t - .72) / .28) ** 2)); W = (4.6 + 1.5 * math.sin(min(1, t * 1.6) * math.pi * .5)) * (.02 + .98 * ab); hh = (6.4 + 2.2 * math.sin(min(1, t * 1.5) * math.pi * .5)) * (.05 + .95 * ab)
        rows.append([V((x, GY + W * c * k, GZ - .5 + (hh + .5) * max(0, sn) ** .75 * k)) for j in range(A) for c, sn in [(math.cos(math.pi * j / (A - 1)), math.sin(math.pi * j / (A - 1)))] for k in [1 + .10 * noise.noise(V((x * .35, c * 2.2, sn * 2.2 + 7)))]])
    gc = lambda p: mix(rgb("6a4a72"), rgb("3a2c4c"), (p.z - GZ) / 9); w.grid(rows, gc, closed=False, flip=True)
    for i in range(26): x = GX - 1.2 + .75 * i; an = 4.4 if x < GX + 2 else 5.6; m.box((.80, 2 * an * (1 if x < GX + 12.5 else max(.2, 1 - ((x - GX - 12.5) / 6.5) ** 2) ** .5), .5), mix(rgb("6e5a78"), rgb("8a7490"), r.random()), at(x, GY, GZ - .26 + r.uniform(-.02, .02)), slot="ground", bev=.05, var=.08)
    for x, y, s, c in ((GX + 6, GY + 4.6, 1.5, "c58aff"), (GX + 9.5, GY - 4.9, 1.8, "5ce0ff"), (GX + 15.4, GY + 2.6, 1.6, "ff8ae0"), (GX + 3.4, GY - 4.3, 1.0, "ffb84a")): gem(m, x, y, GZ, s, c, int(x))
    for i in range(3): coins(m, GX + 11.5 + 1.4 * i, GY + (3.6, -3.4, 3.2)[i], GZ, .8 + .15 * i, i + 4)
    w.build("muro"); m.build("entorno")
    out = dict(caidas=caidas, lago=[cx, L, -cy, rx * 1.14, ry * 1.14], muro=[round(min(muro_r(j * TAU / 72, z) for z in (-22, -16, -10, -5, 0, 5)), 4) for j in range(72)], elipse=[cx, -cy, rx, ry], gruta=[GX, GZ, -GY, 4.1, 16.4], luces=[[GX + 5, GZ + 3.4, -GY, "d8a0ff", 12], [GX + 13, GZ + 3.4, -GY, "9adcff", 12]])
    def tunnel(k, a, b):
        p, q = B(a), B(b); d = q - p; h = V((d.x, d.y, 0)).normalized(); A = p + h * (Z[a]["s"][1] - .7); C = q - h * (Z[b]["s"][1] - .7); m = Mesh(30 + k); F0 = Matrix.Translation(A) @ (C - A).to_track_quat("X", "Z").to_matrix().to_4x4(); L = (C - A).length; pr = None; n = int(L / 1.7)
        for i in range(n + 1):
            x = L * i / n; row = [F0 @ V((x, -(2.85 + r.uniform(0, .5)) * math.cos(math.pi * j / 9) if 0 < j < 9 else (-3.0 if j == 0 else 3.0), -.4 if j in (0, 9) else 5.4 * math.sin(math.pi * j / 9) ** .62 + r.uniform(0, .4))) for j in range(10)]
            if pr: [m.face((pr[j], pr[j + 1], row[j + 1], row[j]), mix(R1, R3, r.uniform(0, .6)), "prop", .08) for j in range(9)]
            pr = row
        for i in range(int(L / .95)): m.box((.9, 5.6, .16), mix(WD, WD2, m.r.random()), F0 @ at(.5 + .95 * i, 0, -.05), slot="ground", bev=.03)
        rails(m, A, C, .04)
        for i in range(3): frame(m, F0 @ at(L * (i + .6) / 3.2, rz=math.pi / 2), 2.5, 4.4, "ffd27a")
        m.build(f"paso{k}", ao=.5, dist=2.5, rays=10)
    for k, a, b in ((1, "min1", "min2"), (2, "min2", "min3"), (3, "min3", "min4"), (5, "min5", "min6")): tunnel(k, a, b)
    p, q = B("min4"), B("min5"); d = V((q.x - p.x, q.y - p.y, 0)).normalized(); E = q - d * (19 - .3); m = Mesh(40); F = Matrix.Translation(E) @ at(rz=math.atan2(-d.y, -d.x))
    for i in range(12): m.box((.86, 5.2, .22), mix(WD, WD2, m.r.random()), F @ at(.3 + .9 * i, 0, -.11, rz=m.r.uniform(-.03, .03)), slot="ground", bev=.03)
    for s in (-1, 1): m.box((10.6, .3, .34), WD, F @ at(5.2, s * 2.3, -.35), slot="prop", bev=.05); [(m.box((.24, .24, 1.5), WD, F @ at(1.0 + 3.0 * i, s * 2.6, .6), slot="prop", bev=.03), m.cyl(.3, .3, 30, WD, F @ at(1.5 + 3.4 * i, s * 1.9, -15.4), n=6, slot="prop") if i < 3 else None) for i in range(4)]; m.box((9.4, .1, .14), WD2, F @ at(5.4, s * 2.6, 1.2), slot="prop", bev=.02)
    m.build("paso4", ao=.4, dist=2)
    m = Mesh(41)  # gate of planks and iron that lifts
    for i in range(6): m.box((.86, .26, 4.9), mix(WD, WD2, m.r.random()), at(-2.2 + .88 * i, 0, 2.45), bev=.05)
    for z in (.8, 2.5, 4.2): m.box((5.4, .42, .34), IR2, at(z=z), bev=.05); [m.rock(.12, IR, at(-2.2 + .88 * i, s * .22, z), rough=0) for i in range(6) for s in (-1, 1)]
    m.cyl(.9, .9, .5, rgb("ffc83a"), at(z=2.5, rx=1.571), n=12, bev=.05); m.box((.9, .56, .2), INK, at(z=2.5, ry=.785), bev=.02); m.box((.9, .56, .2), INK, at(z=2.5, ry=-.785), bev=.02); m.build("reja", ao=.4, dist=.6)
    export("min_mundo.glb"); (ROOT / "models" / "min_mundo.json").write_text(json.dumps(out))


def ala(name, L, bone, skin, n=3):
    """Right-hand wing along +X with a scalloped membrane, both faces."""
    m = Mesh(20); tips = [V((L * math.cos(.35 - i * .42), L * .06 * i, L * math.sin(.35 - i * .42) * (.9 if i else 1))) for i in range(n + 1)]
    for i, t in enumerate(tips): d = t; m.cyl(.055 * L * .5, .012 * L, d.length, bone, Matrix.Translation(d / 2) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=5)
    for i in range(n):
        a, b = tips[i], tips[i + 1]; mid = (a + b) / 2 * .8; o = V((0, 0, 0))
        for q in ((o, a, mid), (o, mid, b)): m.face(q, skin, var=.08); m.face(q[::-1], skin, var=.08)
    m.cyl(.03 * L, .002, .16 * L, CRE, at(tips[0].x * .98, tips[0].y, tips[0].z + .06 * L), n=4); m.build(name)


def eye2(m, x, y, z, s, glow="ffe08a"): m.rock(.17 * s, INK, at(x, y, z), rough=0, sub=2); m.rock(.09 * s, rgb(glow), at(x, y - .12 * s, z + .02), slot="glow", rough=0)


def mole(cab, helmet, lamp):
    F, F2, PI_ = rgb("5a4a5c"), rgb("80708a"), rgb("ff9ab0"); m = Mesh(1); m.rock(.5, F, at(z=.36, s=(1.08, .98, 1)), rough=.05, sub=2, top=F2); m.rock(.2, PI_, at(y=-.62, z=.26, s=(1, .8, .8)), rough=0, sub=2); m.rock(.26, F2, at(y=-.42, z=.26, s=(1.2, .9, .8)), rough=.03, sub=2); [eye2(m, s * .22, -.43, .48, .75) for s in (-1, 1)]; m.box((.24, .1, .2), W, at(y=-.5, z=.02), bev=.02); m.box((.02, .12, .2), INK, at(y=-.51, z=.02), bev=0)
    [m.cyl(.012, .012, .5, W, at(s * .42, -.5, .24 + .08 * k, ry=1.571 + s * .2 * (k - .5)), n=3) for s in (-1, 1) for k in range(2)]
    c = rgb(helmet); m.rock(.5, c, at(y=.02, z=.66, s=(1.12, 1.12, .66)), rough=0, sub=2, top=mix(c, W, .3)); m.cyl(.68, .64, .08, c, at(z=.6, y=-.03), n=14); m.cyl(.15, .15, .14, IR2, at(y=-.52, z=.82, rx=1.4), n=10); m.rock(.13, rgb(lamp), at(y=-.6, z=.84), slot="glow", rough=0); m.build(cab, ao=.4, dist=.4)


def piezas():
    F, F2, PI_ = rgb("5a4a5c"), rgb("80708a"), rgb("ff9ab0"); Y = rgb("ffc22e")
    # Mole miner and its bomber cousin.
    m = Mesh(2); m.rock(.54, F, at(z=.42, s=(1, .92, 1.1)), rough=.06, sub=2, top=F2); m.cyl(.53, .5, .42, rgb("3f5a94"), at(z=.24), n=12, bev=.05); [m.box((.13, .06, .62), rgb("3f5a94"), at(s * .24, -.47, .62), bev=.02) for s in (-1, 1)]; [m.rock(.055, GOLD, at(s * .24, -.52, .42), rough=0) for s in (-1, 1)]; m.build("tp_cuerpo", ao=.4, dist=.4)
    mole("tp_cabeza", "ffb82e", "fff0b0"); mole("dn_cabeza", "e0404a", "ff9a5a")
    def arm(name, tool):
        m = Mesh(3); m.cyl(.16, .15, .5, F, at(z=-.26), n=8, bev=.03, top=F2); m.rock(.24, PI_, at(z=-.58, y=-.05, s=(1.1, 1, .8)), rough=.05, sub=2); [m.cyl(.05, .005, .24, W, at(q, -.22, -.64, rx=1.571 + .5), n=4) for q in (-.13, 0, .13)]
        if tool: m.cyl(.045, .045, 1.35, WD2, at(y=-.45, z=-.58, rx=1.571), n=6); m.box((.14, .2, .2), IR, at(y=-1.05, z=-.58), bev=.03); [m.cyl(.1, .01, .62, IR2, at(0, -1.05, -.58, rx=0 if s > 0 else math.pi) @ at(y=.0, z=.34), n=5) for s in (-1, 1)]
        m.build(name, ao=.3, dist=.3)
    arm("tp_brazo", False); arm("tp_pico", True); m = Mesh(4); m.cyl(.2, .18, .4, rgb("3f5a94"), at(z=-.18), n=8, bev=.03); m.box((.36, .56, .2), INK, at(y=-.1, z=-.42), bev=.06); m.build("tp_pierna", ao=.3, dist=.3)
    m = Mesh(5); [m.cyl(.07, .07, .5, rgb("e0343f"), at(-.14 + .14 * i, .04 * (i % 2), 0), n=7, top=rgb("ff8a80")) for i in range(3)]; m.box((.46, .2, .1), INK, bev=.02); m.rock(.07, rgb("ffd23a"), at(z=.36), slot="glow"); m.build("dn_tnt")
    # Bat.
    m = Mesh(6); m.rock(.42, rgb("5a3f88"), at(z=.1, s=(1, .9, 1.05)), rough=.06, sub=2, top=rgb("8a68c0")); [m.cyl(.17, .01, .5, rgb("5a3f88"), at(s * .24, .02, .6, ry=s * .35), n=4, top=rgb("ff9ad0")) for s in (-1, 1)]; [eye2(m, s * .16, -.34, .2, .95, "ffe45a") for s in (-1, 1)]; [m.cyl(.045, .003, .17, W, at(s * .09, -.37, -.06, rx=math.pi), n=4) for s in (-1, 1)]; [m.cyl(.04, .01, .2, INK, at(s * .14, 0, -.38, rx=math.pi), n=4) for s in (-1, 1)]; m.build("mu_cuerpo", ao=.3, dist=.4); ala("mu_ala", 1.35, rgb("3f2c66"), rgb("8a5ac0"))
    # Crystal crab.
    m = Mesh(7); C, C2 = rgb("e8643f"), rgb("ffa070"); m.rock(.72, C, at(z=.12, s=(1.25, .95, .6)), rough=.05, sub=2, top=C2); [m.cyl(.05, .05, .4, C, at(s * .22, -.52, .5, rx=.3), n=5) for s in (-1, 1)]; [eye2(m, s * .22, -.62, .72, .9, "ffffff") for s in (-1, 1)]; m.box((.34, .08, .07), INK, at(y=-.72, z=.12), bev=.01)
    for i, (x, y, h, rx, ry) in enumerate(((0, .1, 1.2, 0, 0), (.42, .05, .9, 0, .45), (-.42, .05, .95, 0, -.45), (.12, .42, .8, -.5, .1), (-.2, -.2, .7, .4, -.1))): F0 = at(x, y, .4, rx=rx, ry=ry); m.cyl(.2, .24, h, rgb("5ce0ff"), F0 @ at(z=h / 2), n=6, slot="glow" if i % 2 else "crystal"); m.cyl(.24, .01, .3, rgb("c8f6ff"), F0 @ at(z=h + .15), n=6, slot="glow")
    m.build("cg_cuerpo", ao=.35, dist=.4); m = Mesh(8); m.cyl(.1, .1, .5, C, at(y=-.2, rx=1.571), n=6); m.rock(.34, C, at(y=-.62, s=(.85, 1.1, .7)), rough=.05, sub=2, top=C2); [m.cyl(.14, .01, .5, C2, at(s * .13, -.98, .0, rx=1.571, rz=-s * .3), n=5) for s in (-1, 1)]; m.build("cg_pinza", ao=.3, dist=.3)
    m = Mesh(9); [(m.cyl(.07, .06, .5, C, at(s * .85, -.3 + .3 * k, .0, ry=s * 1.0), n=5), m.cyl(.06, .015, .5, C2, at(s * 1.12, -.3 + .3 * k, -.28, ry=s * 2.7), n=5)) for s in (-1, 1) for k in range(3)]; m.build("cg_patas")
    # Nest: a cracked geode with a heart.
    m = Mesh(10); m.rock(1.0, R1, at(z=.45, s=(1.3, 1.3, .8)), rough=.25, sub=2, top=R2); [m.cyl(.16, .02, 1.3 + .4 * (i % 3), rgb("ff5ab8" if i % 2 else "ff9ae0"), at(.62 * math.cos(i * TAU / 8), .62 * math.sin(i * TAU / 8), 1.25, rz=i * TAU / 8) @ at(ry=.45), n=5, slot="glow") for i in range(8)]; m.build("ni_base", ao=.4, dist=.6); m = Mesh(11); m.rock(.55, rgb("ff4a9a"), at(s=(1, 1, 1.25)), rough=.12, sub=2, slot="glow", top=rgb("ffc0e8")); m.build("ni_corazon")
    # Foreman Drillbert's machine.
    m = Mesh(12); m.cyl(.95, .85, 1.0, Y, at(z=.4), n=12, bev=.12, top=rgb("ffe07a")); m.cyl(.98, .98, .2, INK, at(z=.86), n=12, bev=.03); [m.box((.34, .08, .22), INK if i % 2 else Y, at(-.6 + .24 * i, -.88, .18, ry=.5), bev=0) for i in range(6)]; m.cyl(.2, .2, .9, IR, at(.45, .62, 1.2), n=8); m.cyl(.26, .2, .2, IR2, at(.45, .62, 1.7), n=8); m.cyl(.3, .3, .2, W, at(-.3, -.82, .55, rx=1.571), n=12); m.box((.03, .06, .22), rgb("ff3a3a"), at(-.3, -.94, .6, ry=.6), bev=0); [m.box((.5, .5, .5), IR, at(s * .85, 0, .5), bev=.1) for s in (-1, 1)]; m.build("dr2_cuerpo", ao=.45, dist=.6)
    m = Mesh(13); bpy_o = "tp_cabeza"; m.rock(.62, F, at(z=.3, s=(1.08, .98, .95)), rough=.05, sub=2, top=F2); m.rock(.27, PI_, at(y=-.8, z=.22, s=(1.1, .8, .8)), rough=0, sub=2); m.rock(.34, F2, at(y=-.52, z=.2, s=(1.25, .9, .75)), rough=.03, sub=2); [m.cyl(.24, .24, .16, IR, at(s * .27, -.52, .5, rx=1.571), n=12) for s in (-1, 1)]; [m.cyl(.18, .18, .18, rgb("7dffb0"), at(s * .27, -.54, .5, rx=1.571), n=12, slot="glow") for s in (-1, 1)]; m.box((.5, .12, .12), W, at(y=-.66, z=-.06), bev=.03); [m.rock(.2, W, at(s * .3, -.62, .04, s=(1.4, .6, .55)), rough=.15, sub=2) for s in (-1, 1)]
    m.rock(.62, W, at(y=.02, z=.6, s=(1.12, 1.12, .66)), rough=0, sub=2); m.cyl(.86, .8, .1, W, at(z=.54, y=-.04), n=14); m.box((.2, 1.3, .1), RED, at(z=1.0, y=0), bev=.03); m.rock(.18, rgb("fff0b0"), at(y=-.72, z=.82), slot="glow", rough=0); m.build("dr2_cabeza", ao=.4, dist=.5)
    m = Mesh(14); m.cyl(.3, .26, .7, IR, at(z=-.3), n=10, bev=.05); m.box((.62, .9, .34), Y, at(y=-.12, z=-.72), bev=.1, top=rgb("ffe07a")); m.build("dr2_pierna", ao=.4, dist=.4)
    m = Mesh(15); m.rock(.4, IR, rough=0, sub=2, top=IR2); m.cyl(.26, .3, .8, Y, at(y=-.4, z=-.18, rx=1.2), n=10, bev=.05); m.build("dr2_hombro", ao=.3, dist=.3)
    m = Mesh(16); m.cyl(.56, .5, .4, IR, at(y=.0, rx=1.571), n=12, bev=.05); n = 9
    for i in range(n): t = i / n; m.cyl(.5 * (1 - t) + .03, .5 * (1 - t) - .02, .17, IR2 if i % 2 else rgb("c8ccd8"), at(y=-.28 - .16 * i, rx=1.571), n=9); m.box((.14, .2, .14), rgb("ffe08a"), at(y=-.28 - .16 * i, ry=i * .8) @ at(x=.5 * (1 - t)), bev=.02)
    m.build("dr2_broca", ao=.2, dist=.3)
    m = Mesh(17); m.rock(.4, IR, rough=0, sub=2, top=IR2); m.cyl(.2, .22, .8, Y, at(z=-.45), n=10, bev=.05); m.cyl(.32, .3, .3, IR, at(z=-.9), n=10); [m.box((.14, .2, .5), IR2, at(.24 * math.cos(q), .24 * math.sin(q), -1.2, rz=q) @ at(ry=-.25), bev=.04) for q in (0, 2.1, 4.2)]; m.build("dr2_garra", ao=.3, dist=.4)
    # Itsy and Bitsy.
    for nm, c1, c2, cr in (("a", "3f3a78", "6a64b8", "5ce0ff"), ("b", "6a2f6a", "a85aa8", "ff8ae0")):
        m = Mesh(18); m.rock(.5, rgb(c1), at(y=-.3, s=(1, 1.1, .8)), rough=.08, sub=2, top=rgb(c2)); m.rock(.82, rgb(c1), at(y=.72, z=.28, s=(1, 1.1, .9)), rough=.08, sub=2, top=rgb(c2))
        for i in range(7): a = i * 2.4; q = .16 * i ** .8; h = 1.1 - .09 * i; F0 = at(q * math.cos(a), .75 + q * math.sin(a), .75, rz=a) @ at(ry=q * 1.2); m.cyl(.13, .17, h, rgb(cr), F0 @ at(z=h / 2), n=6, slot="glow" if i % 2 else "crystal"); m.cyl(.17, .01, .26, mix(rgb(cr), W, .6), F0 @ at(z=h + .13), n=6, slot="glow")
        m.build("ar_cuerpo_" + nm, ao=.4, dist=.5)
    m = Mesh(19); m.rock(.42, rgb("4a4488"), at(y=-.02, s=(1.1, .95, .85)), rough=.05, sub=2, top=rgb("7a74c8")); [m.rock(q, rgb("ffe45a"), at(s * x, -.36 + .08 * (z > .2), z), slot="glow", rough=0) for s in (-1, 1) for x, z, q in ((.14, .06, .11), (.32, .1, .08), (.1, .27, .06), (.24, .29, .05))]; [m.cyl(.09, .005, .42, W, at(s * .15, -.42, -.28, rx=math.pi - .3), n=5) for s in (-1, 1)]; m.build("ar_cabeza", ao=.3, dist=.3)
    m = Mesh(20); L1, L2 = V((.95, 0, .75)), V((1.75, 0, -.95)); LC = rgb("4a4488")
    for a, b, q0, q1 in ((V((0, 0, 0)), L1, .13, .11), (L1, L2, .11, .02)): d = b - a; m.cyl(q0, q1, d.length, LC, Matrix.Translation((a + b) / 2) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=6, top=rgb("7a74c8"))
    m.rock(.17, rgb("5ce0ff"), at(L1.x, 0, L1.z), slot="glow", rough=0); m.build("ar_pata")
    # Gulpworm: rings, a head that opens in four, a stinger.
    G1, G2, G3 = rgb("c84a78"), rgb("f08aa8"), rgb("ffd0b8")
    m = Mesh(21); m.cyl(1.2, 1.55, .55, G1, at(z=-.42), n=16, bev=.05, top=G2); m.cyl(1.55, 1.25, .55, G1, at(z=.13), n=16, bev=.05, top=G2); m.cyl(1.25, 1.1, .3, rgb("8a2f58"), at(z=.5), n=16)
    for i in range(6): m.box((.75, .12, .7), G3, at(rz=(i - 2.5) * .3) @ at(y=-1.42, z=-.1), bev=.04)
    [m.cyl(.16, .02, .6, rgb("fff0dc"), at(rz=a) @ at(x=1.5, z=.05, ry=1.2) @ at(z=.2), n=5) for a in (.5, 1.571, 2.64)]; m.build("gu_seg", ao=.35, dist=.6)
    m = Mesh(22); m.cyl(1.15, 1.75, 1.0, G1, at(z=0), n=16, bev=.06, top=G2); m.cyl(1.75, 1.6, .5, G2, at(z=.75), n=16, bev=.05); m.cyl(1.45, 1.45, .1, rgb("3a0f28"), at(z=1.0), n=16); m.cyl(1.1, 1.1, .12, rgb("ff5a4a"), at(z=1.02), n=14, slot="glow")
    for q, n, h in ((1.4, 14, .75), (1.0, 10, .6)): [m.cyl(.14, .005, h, rgb("fff6e4"), at(rz=i * TAU / n + q) @ at(x=q, z=1.05) @ at(ry=-.35) @ at(z=h / 2), n=5) for i in range(n)]
    for a in (-.9, -.35, .35, .9): m.rock(.3, INK, at(rz=a - 1.571) @ at(x=1.62, z=.35), rough=0, sub=2); m.rock(.17, rgb("ffe45a"), at(rz=a - 1.571) @ at(x=1.82, z=.42), slot="glow", rough=0)
    m.build("gu_cabeza", ao=.35, dist=.6)
    m = Mesh(23)  # jaw petal, hinge at 0, points up (+Z), inside faces -X
    pr = [(0, .95), (.9, 1.05), (1.7, .7), (2.3, .08)]
    for (z0, w0), (z1, w1) in zip(pr, pr[1:]): m.face([V((.14, -w0, z0)), V((.14, w0, z0)), V((.14, w1, z1)), V((.14, -w1, z1))], G1); m.face([V((-.06, -w0, z0)), V((-.06, -w1, z1)), V((-.06, w1, z1)), V((-.06, w0, z0))], rgb("ff6a78")); [m.face(q, G2) for q in ([V((-.06, w0, z0)), V((-.06, w1, z1)), V((.14, w1, z1)), V((.14, w0, z0))], [V((-.06, -w0, z0)), V((.14, -w0, z0)), V((.14, -w1, z1)), V((-.06, -w1, z1))])]
    [m.cyl(.1, .005, .5, rgb("fff6e4"), at(-.1, s * w, z, ry=-1.2) @ at(z=.2), n=4) for s in (-1, 1) for z, w in ((.4, .8), (.95, .8), (1.5, .6))]; m.build("gu_petalo", ao=.2, dist=.4)
    m = Mesh(24); [m.cyl(1.2 - .27 * i, .95 - .27 * i, .95, G1 if i % 2 else G2, at(z=.45 + .9 * i), n=12, bev=.05) for i in range(4)]; m.cyl(.3, .01, 1.5, rgb("fff0dc"), at(z=4.4), n=6); m.build("gu_cola", ao=.3, dist=.5)
    # Steps of the lava crossing.
    def slab(name, Rr, seed):
        m = Mesh(seed); r = random.Random(seed); n = 11; rad = [Rr * r.uniform(.93, 1.05) for _ in range(n)]; top = [V((rad[j] * math.cos(j * TAU / n), rad[j] * math.sin(j * TAU / n), 0)) for j in range(n)]; mid = [V((p.x * 1.02, p.y * 1.02, -.45)) for p in top]; low = [V((p.x * .55, p.y * .55, -.9 - .3 * Rr)) for p in top]
        for j in range(n): k = (j + 1) % n; m.face((V((0, 0, 0)), top[j], top[k]), mix(rgb("9a8aa8"), rgb("7a6a8c"), r.random())); m.face((top[j], mid[j], mid[k], top[k]), rgb("5c4c70")); m.face((mid[j], low[j], low[k], mid[k]), mix(rgb("4a3c5c"), rgb("8a4040"), .5 * r.random()))
        m.face(low[::-1], rgb("a04a3a")); [m.box((Rr * 1.5, .3, .12), mix(WD, WD2, r.random()), at(0, (-.5 + i / 3) * Rr * 1.1, .0, rz=.05 * (i - 1.5)), bev=.03) for i in range(4)]
        for i in range(int(Rr * 2)): a = i * 2.6; m.cyl(.1, .01, .5, rgb("ffb84a"), at(Rr * .86 * math.cos(a), Rr * .86 * math.sin(a), .1, rx=.3), n=5, slot="glow")
        m.build(name, ao=.35, dist=.6)
    slab("min_s", 1.25, 1); slab("min_m", 1.75, 2); slab("min_l", 2.5, 3); slab("min_xl", 3.65, 4)
    m = Mesh(25); m.box((5.4, .8, .4), WD2, at(z=-.2), bev=.06, top=mix(WD2, W, .2)); [m.box((.24, .95, .52), IR2, at(x, 0, -.2), bev=.03) for x in (-2.3, 0, 2.3)]; m.build("min_viga", ao=.3)
    m = Mesh(26); m.cyl(.36, .5, 1.3, rgb("e8dcf0"), at(z=-.95), n=9, bev=.05); [m.cyl(a, b, h, rgb("5cc8e8"), at(z=z), n=16, top=rgb("b0f0ff")) for a, b, h, z in ((1.2, 1.35, .25, -.42), (1.35, 1.0, .22, -.18), (1.0, .55, .08, -.04))]; [m.rock(.18, W, at(.85 * math.cos(i * 1.26), .85 * math.sin(i * 1.26), -.08, s=(1, 1, .35)), slot="glow", rough=0) for i in range(5)]; m.build("min_bote", ao=.3)
    m = Mesh(27); m.box((4.6, 3.6, 1.0), IR, at(z=-.62), bev=.14, top=IR2); m.box((4.2, 3.2, .1), WD2, at(z=-.04), bev=.03); [m.box((.12, 3.3, .12), WD, at(-1.6 + .8 * i, 0, -.02), bev=.01) for i in range(5)]; [m.cyl(.6, .6, .3, INK, at(sx * 1.4, sy * 1.7, -1.2, rx=1.571), n=12) for sx in (-1, 1) for sy in (-1, 1)]; [m.rock(.28, rgb("ffe08a"), at(2.35, s * 1.0, -.55), slot="glow", rough=0) for s in (-1, 1)]; [m.box((4.7, .2, .22), Y, at(0, s * 1.82, -.3), bev=.04) for s in (-1, 1)]; m.build("min_va", ao=.35)
    m = Mesh(28); m.cyl(1.4, 1.7, .9, R1, at(z=-.8), n=9, bev=.06, top=R2); m.cyl(.3, .3, 1.7, IR, at(z=.1), n=8); m.ring(1.0, .15, Y, at(z=.7), n=16); [m.box((1.9, .14, .14), Y, at(z=.7, rz=q), bev=.02) for q in (0, 1.571)]; m.build("min_eje", ao=.3)
    m = Mesh(29); m.cyl(.4, .5, 1.1, IR, at(z=.5), n=9); m.cyl(.15, .15, 6.4, WD2, at(z=.55, ry=1.571), n=7)
    for s in (-1, 1): m.box((.3, .3, .34), IR, at(s * 3.0, 0, .55), bev=.04); [m.cyl(.15, .01, .95, IR2, at(s * 3.0, 0, .55, rx=q) @ at(z=.55), n=5) for q in (1.571, -1.571)]
    m.build("min_barre"); m = Mesh(30); m.cyl(1.0, 1.05, 1.98, R1, at(z=-1), n=8, bev=.08, top=R2); m.box((2.12, .3, .2), WD, at(z=-1), bev=.03); m.build("min_pila", ao=.2)
    m = Mesh(31); F0 = at(); [m.box((1.1, 1.1, 15), WD, F0 @ at(s * 7, 0, .5), slot="prop", bev=.12, top=WD2) for s in (-1, 1)]; m.box((17, 1.2, 1.2), WD2, at(z=8), slot="prop", bev=.12); [m.box((.6, .7, 4), WD2, at(s * 5.4, 0, 6.2, ry=s * .78), slot="prop", bev=.08) for s in (-1, 1)]; [m.box((1.3, 1.3, .4), IR2, at(s * 7, 0, z), slot="prop", bev=.05) for s in (-1, 1) for z in (-4, 0, 4)]; [(m.cyl(.03, .03, 1.6, IR, at(x, 0, 6.7), n=4, slot="prop"), m.box((.6, .6, .8), rgb("ffd27a"), at(x, 0, 5.6), slot="glow", bev=.08)) for x in (-3, 0, 3)]; m.build("aro_min")
    m = Mesh(32); m.cyl(.8, .8, .1, IR, at(z=.02), n=12); [m.box((1.5, .1, .08), IR2, at(0, -.5 + .25 * i, .08), bev=.02) for i in range(5)]; m.build("rejilla")
    m = Mesh(33); cart(m, at(), "ff8a3a", "solid"); m.rock(.18, rgb("fff0b0"), at(1.35, 0, 1.0), slot="glow", rough=0); m.build("vagoneta", ao=.35)
    m = Mesh(34); [m.rock(.75, mix(R1, R2, m.r.random()), at(-1.3 + .65 * (i % 5), .15 * (-1) ** i, .4 + .62 * (i // 5)), rough=.35, seed=i, top=R2) for i in range(20)]; [m.box((.09, .1, .7), rgb("ffe08a"), at(q, -.72, z, ry=t), slot="glow", bev=0) for q, z, t in ((0, 1.5, .4), (.2, 1.0, -.6), (-.25, 2.0, -.5), (.1, .55, .5), (.45, 1.6, 1.0))]; m.build("grieta", ao=.35)
    # Jar of the map and relics.
    m = Mesh(35); m.box((.85, .85, .7), WD2, at(z=.36), bev=.05); [m.box((.9, .12, .74), WD, at(0, s * .38, .37), bev=.02) for s in (-1, 1)]; [m.rock(.17, rgb(("5ce0ff", "ffb84a", "ff8ae0")[i % 3]), at(.22 * math.cos(i * 2.1), .22 * math.sin(i * 2.1), .74), slot="glow", rough=.2) for i in range(4)]; m.build("rompe4", ao=.3)
    GO, G9 = GOLD, rgb("ffe08a")
    m = Mesh(36); m.cyl(.06, .06, 1.1, rgb("8a5a1a"), at(ry=.6), n=7); m.box((.18, .18, .2), GO, at(.3, 0, .45, ry=.6), slot="metal", bev=.03); [m.cyl(.1, .01, .5, GO, at(.3, 0, .45, ry=.6 + s * 1.571) @ at(z=.28), slot="metal", n=6, top=G9) for s in (-1, 1)]; m.build("rel_4_1")
    m = Mesh(37); m.rock(.48, R2, at(s=(1.1, .8, .95)), rough=.15, sub=2); m.cyl(.36, .36, .12, rgb("c58aff"), at(y=-.36, rx=1.571), n=12, slot="glow"); [m.cyl(.07, .01, .3, rgb("f0d8ff"), at(y=-.4) @ at(.2 * math.cos(i * 1.05), 0, .2 * math.sin(i * 1.05), rx=1.571), n=5, slot="glow") for i in range(6)]; m.build("rel_4_2")
    m = Mesh(38); m.box((.42, .5, .55), GO, at(y=.12, z=.16), slot="metal", bev=.09, top=G9); m.box((.42, .85, .3), GO, at(y=-.08, z=-.24), slot="metal", bev=.1, top=G9); m.box((.46, .92, .1), INK, at(y=-.08, z=-.42), bev=.03); [m.box((.3, .05, .04), RED, at(0, -.2 - .1 * i + .06, .06 - .06 * i), bev=0) for i in range(3)]; m.build("rel_4_3")
    m = Mesh(39); m.rock(.36, GO, at(y=.05, z=-.15, s=(.95, 1.2, .8)), slot="metal", rough=.04, sub=2, top=G9); m.rock(.25, GO, at(y=-.24, z=.24), slot="metal", rough=.03, sub=2, top=G9); m.box((.22, .24, .07), rgb("ff7a2e"), at(y=-.52, z=.2), bev=.03); m.cyl(.1, .01, .3, GO, at(y=.48, z=.0, rx=-1.0), slot="metal", n=6); [m.rock(.05, INK, at(s * .12, -.43, .31), rough=0) for s in (-1, 1)]; m.rock(.27, Y, at(y=-.22, z=.42, s=(1.1, 1.1, .6)), rough=0, sub=2); m.rock(.08, rgb("fff0b0"), at(y=-.5, z=.5), slot="glow", rough=0); m.build("rel_4_4")
    export("mina.glb")


THEME = "min"
if __name__ == "__main__": reset(); globals()[sys.argv[1]]()
