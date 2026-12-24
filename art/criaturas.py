"""Creatures made of separate parts (each part's origin is its joint; front = -Y), plus shop clothes. -> models/criaturas.glb"""
import math, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit import *
TAU = math.tau
GOLD, CRE, RED, INK = rgb("e8b13c"), rgb("f6ecd8"), rgb("d8343f"), rgb("241d33")
W = (1, 1, 1)


def eye(m, x, y, z, s, glow="ffe08a", ang=0):
    m.rock(.17 * s, INK, at(x, y, z), rough=0, sub=2); m.rock(.1 * s, rgb(glow), at(x, y - .11 * s, z), slot="glow", rough=0)
    m.box((.36 * s, .12 * s, .1 * s), INK, at(x, y - .06 * s, z + .19 * s, ry=ang), bev=.02)


def stitch(m, a, b, n=5):
    for i in range(n): p = a.lerp(b, i / (n - 1)); m.box((.035, .03, .11), INK, at(p.x, p.y, p.z, ry=.5), bev=0)


def osito():
    F, F2, P = rgb("a8703f"), rgb("c89058"), rgb("e8c898")
    m = Mesh(1); m.rock(.55, F, at(z=.42, s=(1, .88, 1.08)), rough=.08, sub=2, top=F2); m.rock(.4, P, at(y=-.2, z=.4, s=(.9, .8, 1.05)), rough=.05, sub=2); stitch(m, V((.12, -.52, .2)), V((.2, -.5, .75))); m.box((.34, .06, .3), rgb("7a8fb0"), at(-.24, -.48, .5, rz=-.4, ry=.2), bev=.02); m.build("os_cuerpo", ao=.45, dist=.4)
    m = Mesh(2); m.rock(.56, F, at(z=.42, s=(1.08, .95, .95)), rough=.06, sub=2, top=F2)
    for s in (-1, 1): m.rock(.23, F, at(s * .45, .02, .84), rough=.05, sub=2); m.rock(.14, P, at(s * .46, -.13, .85), rough=.05); 
    m.rock(.26, P, at(y=-.45, z=.3, s=(1.1, .8, .85)), rough=.05, sub=2); m.rock(.08, INK, at(y=-.68, z=.38), rough=0); eye(m, .22, -.48, .52, .9, "ff5a4a", .35); m.box((.2, .05, .05), INK, at(-.23, -.55, .52, ry=.785), bev=0); m.box((.2, .05, .05), INK, at(-.23, -.55, .52, ry=-.785), bev=0); stitch(m, V((-.4, -.42, .7)), V((-.08, -.55, .72)), 4); [m.cyl(.045, 0, .15, CRE, at(q, -.62, .13, rx=math.pi), n=4) for q in (-.12, .0, .12)]; m.build("os_cabeza", ao=.4, dist=.4)
    m = Mesh(3); m.rock(.2, F, at(z=-.05), rough=.05); m.cyl(.2, .17, .55, F, at(z=-.32), n=9, bev=.04, top=F2); m.rock(.25, F2, at(z=-.64), rough=.08, sub=2); [m.cyl(.05, .005, .24, CRE, at(q, -.16, -.76, rx=math.pi - .5), n=4) for q in (-.12, 0, .12)]; m.build("os_brazo", ao=.4, dist=.3)
    m = Mesh(4); m.cyl(.23, .2, .42, F, at(z=-.18), n=9, bev=.04); m.rock(.26, F2, at(y=-.08, z=-.42, s=(1, 1.3, .7)), rough=.05, sub=2); m.build("os_pierna", ao=.4, dist=.3)


def soldado():
    B, B2 = rgb("3f62c0"), rgb("5a80e0")
    m = Mesh(5); m.cyl(.36, .42, .95, B, at(z=.45), n=10, bev=.05, top=B2); m.box((.12, .06, .8), CRE, at(.13, -.4, .5, ry=.5), bev=.01); m.box((.12, .06, .8), CRE, at(-.13, -.4, .5, ry=-.5), bev=.01); m.cyl(.44, .44, .12, GOLD, at(z=.05), n=10); [m.cyl(.2, .26, .1, GOLD, at(s * .44, 0, .92), n=8) for s in (-1, 1)]; m.build("so_cuerpo", ao=.45, dist=.4)
    m = Mesh(6); m.cyl(.34, .34, .6, rgb("f0c8a0"), at(z=.32), n=10, bev=.05); m.cyl(.36, .42, .85, INK, at(z=1.0), n=10, bev=.05, top=rgb("3f3658")); m.cyl(.38, .38, .1, GOLD, at(z=.62), n=10); m.box((.62, .3, .06), INK, at(y=-.36, z=.6, rx=.2), bev=.02); m.rock(.15, RED, at(y=-.12, z=1.5, s=(1, 1, 1.5)), rough=.1); m.box((.22, .08, .22), GOLD, at(y=-.4, z=1.0, ry=.785), bev=.02)
    for s in (-1, 1): eye(m, s * .14, -.32, .42, .62, "7dffe0", s * -.3); m.box((.05, .05, .2), INK, at(s * .15, -.35, .1), bev=0)
    m.box((.3, .06, .13), CRE, at(y=-.35, z=.13), bev=.01); [m.box((.012, .07, .13), INK, at(q, -.36, .13), bev=0) for q in (-.08, 0, .08)]; m.box((.34, .06, .06), INK, at(y=-.37, z=.24), bev=.02); m.build("so_cabeza", ao=.4, dist=.4)
    m = Mesh(7); m.rock(.14, B, rough=0); m.cyl(.13, .13, .6, B, at(z=-.3), n=8, bev=.02, top=B2); m.cyl(.15, .15, .12, GOLD, at(z=-.52), n=8); m.rock(.15, CRE, at(z=-.66), rough=0); m.build("so_brazo", ao=.4, dist=.3)
    m = Mesh(8); m.cyl(.15, .15, .45, CRE, at(z=-.2), n=8, bev=.02); m.box((.3, .46, .24), INK, at(y=-.06, z=-.48), bev=.05); m.build("so_pierna", ao=.4, dist=.3)
    m = Mesh(9); m.box((.12, .75, .16), rgb("7a4a30"), at(y=-.1), bev=.03); m.cyl(.05, .05, .9, rgb("5a6070"), at(y=-.75, z=.05, rx=1.571), n=7); m.cyl(.1, .1, .1, GOLD, at(y=-1.2, z=.05, rx=1.571), n=8); m.build("so_rifle", ao=.3, dist=.3)


def otros():
    m = Mesh(10)  # spinning top
    pr = ((0, .02, .34), (.34, .72, .3), (.72, .9, .22), (.9, .62, .26), (.62, .2, .22), (.2, .14, .4)); z = 0; cs = (GOLD, RED, CRE, rgb("3f8fe0"), RED, GOLD)
    for i, (r0, r1, h) in enumerate(pr):
        m.cyl(max(r0, .01), r1, h, cs[i], at(z=z + h / 2), n=16); z += h
    m.rock(.14, rgb("ffe08a"), at(z=z + .05), slot="glow", rough=0)
    for i in range(8): a = i * TAU / 8; m.cyl(.1, .005, .4, rgb("aab4c4"), at(.84 * math.cos(a), .84 * math.sin(a), .75, rz=a) @ at(ry=1.571) @ at(z=.16), n=5)
    for s in (-1, 1): eye(m, s * .27, -.72, 1.0, 1.0, "ff5a4a", s * -.35)
    m.build("pe_cuerpo", ao=.35, dist=.4)
    Y, Y2 = rgb("ffc82e"), rgb("ffe27a"); m = Mesh(11)  # duck bomb
    m.rock(.62, Y, at(y=.05, z=.45, s=(.95, 1.2, .8)), rough=.05, sub=2, top=Y2); m.rock(.42, Y, at(y=-.42, z=1.05), rough=.03, sub=2, top=Y2); m.box((.36, .4, .12), rgb("ff7a2e"), at(y=-.88, z=.98), bev=.05); m.cyl(.16, .02, .5, Y, at(y=.75, z=.72, rx=-1.0), n=6)
    for s in (-1, 1): eye(m, s * .2, -.74, 1.18, .75, "ff4a3a", s * -.4); m.rock(.3, Y2, at(s * .52, .12, .5, s=(.4, 1.1, .7)), rough=.05, sub=2)
    m.cyl(.09, .09, .22, INK, at(y=.05, z=1.0), n=8); m.cyl(.035, .035, .35, CRE, at(y=.1, z=1.2, rx=-.4), n=5); m.rock(.1, rgb("ffb040"), at(y=.17, z=1.38), slot="glow"); m.build("pa_cuerpo", ao=.4, dist=.4)
    m = Mesh(12); m.cyl(.06, .06, .2, rgb("ff7a2e"), at(z=-.08), n=6); m.box((.28, .4, .08), rgb("ff7a2e"), at(y=-.08, z=-.2), bev=.03); m.build("pa_pata")
    m = Mesh(13); m.cyl(.05, .05, .4, GOLD, at(y=.2, rx=1.571), n=6); [m.ring(.17, .05, GOLD, at(s * .17, .42, 0, rx=1.571), n=12) for s in (-1, 1)]; m.build("llave")
    # Small jack-in-the-box.
    m = Mesh(14); m.box((1.3, 1.3, 1.15), rgb("8a4fc8"), at(z=.6), bev=.08); [m.box((1.38, .14, .14), GOLD, at(0, s * .62, z), bev=.03) for s in (-1, 1) for z in (.08, 1.12)]; [m.box((.14, 1.38, .14), GOLD, at(s * .62, 0, z), bev=.03) for s in (-1, 1) for z in (.08, 1.12)]
    for a in range(4): m.box((.5, .1, .5), rgb("ffd23a"), at(z=.6, rz=a * 1.571) @ at(y=-.64, ry=.785), bev=.03)
    m.cyl(.06, .06, .4, INK, at(.8, 0, .6, ry=1.571), n=6); m.rock(.13, RED, at(1.0, 0, .85), rough=0); m.cyl(.05, .05, .3, INK, at(1.0, 0, .7), n=6); m.build("ca_caja", ao=.4, dist=.4)
    m = Mesh(15); m.box((1.36, 1.36, .14), rgb("a86ae0"), at(y=-.68, z=.0), bev=.04); m.build("ca_tapa")
    m = Mesh(16); m.ring(.3, .06, rgb("c8d0e0"), n=14); m.build("ca_muelle")
    payaso_cabeza("ca_cabeza", .42); m = Mesh(17); m.rock(.3, INK, sub=2, rough=0); m.cyl(.1, .1, .14, GOLD, at(z=.32), n=8); m.cyl(.03, .03, .2, CRE, at(z=.45, rx=.3), n=5); m.rock(.09, rgb("ffb040"), at(y=-.05, z=.57), slot="glow"); m.build("bomba")
    # Gargoyle.
    S, S2 = rgb("7c7f98"), rgb("a8acc4"); m = Mesh(18); m.rock(.46, S, at(z=.0, s=(1, .85, 1.15)), rough=.14, sub=2, top=S2); m.rock(.38, S, at(y=-.22, z=.68), rough=.12, sub=2, top=S2); m.box((.4, .3, .2), S, at(y=-.5, z=.52), bev=.05)
    for s in (-1, 1): m.cyl(.1, .01, .55, S2, at(s * .24, -.08, 1.0, ry=s * .6, rx=.2), n=5); eye(m, s * .16, -.52, .76, .7, "ff5ac8", s * -.4); m.cyl(.13, .09, .5, S, at(s * .27, -.05, -.6, rx=-.4), n=6); [m.cyl(.045, .005, .22, S2, at(s * .27 + q, -.12, -.92, rx=math.pi), n=4) for q in (-.08, .08)]; m.cyl(.1, .07, .55, S, at(s * .5, -.2, .1, rx=.9, ry=s * .3), n=6)
    m.cyl(.09, .01, .9, S, at(y=.55, z=-.4, rx=-1.2), n=5); m.build("ga_cuerpo", ao=.45, dist=.4); ala("ga_ala", 1.55, S, rgb("5a5478"))
    m = Mesh(19); m.cyl(.34, .34, .1, GOLD, at(rx=1.571), n=14, bev=.02, top=rgb("ffe08a")); m.box((.2, .14, .2), rgb("ffe89a"), at(ry=.785), bev=.02); m.build("moneda")
    m = Mesh(21)  # Guard shield: faces -Y.
    P = [(-.42, .5), (.42, .5), (.44, .05), (.26, -.38), (0, -.62), (-.26, -.38), (-.44, .05)]; c = rgb("4a3a78")
    m.face([V((x, -.1, z)) for x, z in P][::-1], c, var=0); m.face([V((x, .02, z)) for x, z in P], rgb("6d4a35"), var=0)
    for (x0, z0), (x1, z1) in zip(P, P[1:] + P[:1]): d = V((x1 - x0, 0, z1 - z0)); m.box((d.length + .05, .16, .09), rgb("9aa3b8"), at((x0 + x1) / 2, -.05, (z0 + z1) / 2, ry=-math.atan2(d.z, d.x)), bev=.02)
    m.box((.12, .06, .9), rgb("c8a040"), at(y=-.13, z=-.02), bev=.02); m.box((.7, .06, .12), rgb("c8a040"), at(y=-.13, z=.14), bev=.02); m.rock(.12, rgb("ff5ae0"), at(y=-.16, z=.14), slot="glow", rough=0); m.build("escudo", ao=.3, dist=.3)


def ala(name, L, bone, skin, n=3):
    """Right-hand wing along +X with a scalloped membrane, both faces."""
    m = Mesh(20); tips = [V((L * math.cos(.35 - i * .42), L * .06 * i, L * math.sin(.35 - i * .42) * (.9 if i else 1))) for i in range(n + 1)]
    for i, t in enumerate(tips): d = t; m.cyl(.055 * L * .5, .012 * L, d.length, bone, Matrix.Translation(d / 2) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=5)
    for i in range(n):
        a, b = tips[i], tips[i + 1]; mid = (a + b) / 2 * .8; o = V((0, 0, 0))
        for q in ((o, a, mid), (o, mid, b)): m.face(q, skin, var=.08); m.face(q[::-1], skin, var=.08)
    m.cyl(.03 * L, .002, .16 * L, CRE, at(tips[0].x * .98, tips[0].y, tips[0].z + .06 * L), n=4); m.build(name)


def dragon():
    D, D2, B = rgb("8a2438"), rgb("c04a4a"), rgb("e8b878"); HN = rgb("efe0c0")
    def plates(m, pts, s):
        for i, (y, z) in enumerate(pts): m.cyl(.2 * s, .01, .75 * s, HN, at(0, y, z, rx=-.5), n=4)
    m = Mesh(30); m.rock(1.55, D, at(z=0, s=(.95, 1.55, .92)), rough=.08, sub=3, top=D2)
    for i in range(7): y = -1.9 + .6 * i; m.box((1.5 - .12 * abs(i - 3), .64, .5), B, at(0, y, -1.05 + .07 * abs(i - 3) ** 1.5, rx=(i - 3) * -.12), bev=.12, top=rgb("f8d8a0"))
    r = random.Random(3)
    for i in range(64): a = r.uniform(.25, math.pi - .25); y = r.uniform(-1.9, 1.9); q = math.sqrt(max(0, 1 - (y / 2.4) ** 2)); m.box((.42, .5, .14), mix(D, D2, r.random()), at(1.45 * q * math.cos(a), y, 1.4 * q * math.sin(a), ry=math.pi / 2 - a, rx=.25), bev=.05)
    plates(m, [(-1.7, 1.15), (-.9, 1.45), (0, 1.55), (.9, 1.4), (1.7, 1.05)], 1.25); m.build("dr_cuerpo", ao=.5, dist=.8)
    m = Mesh(31); m.cyl(.56, .62, .95, D, at(y=-.38, rx=1.571), n=9, bev=.08, top=D2); m.box((.7, .85, .3), B, at(0, -.38, -.42), bev=.08); plates(m, [(-.35, .55)], .8); m.build("dr_cuello", ao=.4, dist=.5)
    m = Mesh(32); m.box((1.25, 1.35, .85), D, at(0, -.5, .2), bev=.24, taper=.8, top=D2); m.box((.95, 1.35, .5), D, at(0, -1.6, .1), bev=.17, taper=.8, top=D2)
    for s in (-1, 1):
        m.box((.36, .16, .2), rgb("ffd23a"), at(s * .56, -.95, .42, rz=s * .5, ry=s * .3), slot="glow", bev=.03); m.box((.07, .19, .2), INK, at(s * .575, -.98, .42, rz=s * .5), bev=0); m.box((.55, .5, .16), D, at(s * .5, -.85, .64, ry=s * .35), bev=.05, top=D2); m.rock(.1, INK, at(s * .24, -2.24, .28)); p = at(s * .42, .02, .5, rx=-1.0, ry=s * .25)
        for i in range(4): m.cyl(.23 - .05 * i, .19 - .05 * i, .5, HN, p @ at(z=.22), n=6); p = p @ at(z=.42, rx=.22)
        for i in range(3): m.cyl(.13, .01, .55, D2, at(s * .68, .05 - .1 * i, .05 - .28 * i, ry=s * 1.5, rx=-.5), n=4)
        for i in range(5): m.cyl(.075, .005, .27, W, at(s * .4, -1.15 - .24 * i, -.2, rx=math.pi), n=4)
    m.build("dr_cabeza", ao=.45, dist=.6)
    m = Mesh(33); m.box((.95, 2.0, .3), D, at(0, -1.0, -.15), bev=.1, top=rgb("5a1424")); m.box((.35, 1.4, .1), rgb("ff6a7a"), at(0, -1.0, .04), bev=.04); [m.cyl(.07, .005, .25, W, at(s * .38, -1.0 - .22 * i, .1), n=4) for s in (-1, 1) for i in range(5)]; [m.cyl(.09, .01, .45, D2, at(q, -.4, -.35, rx=math.pi + .5), n=4) for q in (-.25, .25)]; m.build("dr_mandibula", ao=.4, dist=.5)
    ala("dr_ala", 6.6, D2, rgb("e08a4a"), 4)
    m = Mesh(34); m.rock(.72, D, at(z=-.2, s=(.75, 1, 1.15)), rough=.1, sub=2, top=D2); m.cyl(.36, .28, .9, D, at(y=.1, z=-1.1, rx=.25), n=8, bev=.05); m.build("dr_muslo", ao=.4, dist=.5)
    m = Mesh(35); m.box((.75, 1.0, .35), D, at(0, -.25, -.2), bev=.12, top=D2); [m.cyl(.12, .01, .5, HN, at(q, -.85, -.25, rx=1.75), n=5) for q in (-.25, 0, .25)]; m.build("dr_pie", ao=.4, dist=.4)
    m = Mesh(36); m.cyl(.62, .5, 1.05, D, at(y=.45, rx=-1.571), n=9, bev=.08, top=D2); m.box((.75, .95, .25), B, at(0, .45, -.42), bev=.07); plates(m, [(.45, .55)], .9); m.build("dr_cola", ao=.4, dist=.5)
    m = Mesh(37); m.cyl(.5, .1, 1.3, D, at(y=.55, rx=-1.571), n=8, top=D2); m.cyl(.0, .6, .8, HN, at(y=1.3, rx=-1.571, s=(1, .25, 1)), n=4); m.cyl(.6, 0, 1.0, HN, at(y=2.1, rx=-1.571, s=(1, .25, 1)), n=4); m.build("dr_colafin")


def payaso_cabeza(name, s, mand=False):
    """White face, red nose, two tufts of hair, small hat."""
    m = Mesh(40); S = at(s=s); f = lambda *a, **k: S @ at(*a, **k); FACE = rgb("fff4ec")
    m.rock(1.0, FACE, f(z=.9, s=(1, .95, 1.05)), rough=.03, sub=3); m.rock(.27, rgb("ff3a44"), f(y=-1.02, z=.85), slot="glow", rough=0, sub=2)
    for q in (-1, 1):
        for i in range(6): a = i * 1.1; m.rock(.36, rgb("ff7a2a") if i % 2 else rgb("ffa03a"), f(q * (1.0 + .24 * math.cos(a)), .12 + .1 * (i % 3), 1.15 + .4 * math.sin(a)), rough=.2, sub=2, seed=i)
        m.rock(.27, INK, f(q * .38, -.83, 1.2, s=(.9, .6, 1.25)), rough=0, sub=2); m.rock(.13, rgb("ffe45a"), f(q * .36, -.98, 1.18), slot="glow", rough=0); m.box((.14, .06, .85), rgb("3f8fe0"), f(q * .4, -.86, 1.25), bev=.02); m.box((.5, .12, .13), INK, f(q * .4, -.86, 1.62, ry=q * -.4), bev=.03); m.rock(.18, rgb("ff8a9a"), f(q * .62, -.72, .7, s=(1, .5, 1)), rough=0)
    m.box((1.0, .3, .3), rgb("e0303f"), f(y=-.8, z=.42), bev=.1); m.box((.8, .32, .14), INK if mand else W, f(y=-.83, z=.38), bev=.02)
    for i in range(6): m.cyl(.07, .005, .2, W, f(-.32 + .128 * i, -.93, .34, rx=math.pi), n=4)
    m.cyl(.62, .62, .1, INK, f(.25, .05, 1.85, ry=.22), n=16); m.cyl(.4, .46, .6, INK, f(.33, .05, 2.15, ry=.22), n=14, bev=.03, top=rgb("4a3f60")); m.cyl(.45, .45, .14, RED, f(.28, .05, 1.96, ry=.22), n=14); m.cyl(.04, .04, .5, rgb("5ac86a"), f(.6, -.2, 2.4), n=5); m.rock(.18, rgb("ffd23a"), f(.6, -.2, 2.68), slot="glow", rough=.2)
    m.build(name, ao=.35, dist=.5 * s)


def payaso():
    payaso_cabeza("py_cabeza", 1.45, True)
    m = Mesh(41); m.box((1.5, .8, .55), rgb("fff4ec"), at(0, -.62, -.2), bev=.2); m.box((1.35, .3, .28), rgb("e0303f"), at(0, -1.0, -.02), bev=.1); [m.cyl(.1, .005, .28, W, at(-.45 + .18 * i, -1.05, .16), n=4) for i in range(6)]; m.build("py_mandibula", ao=.3, dist=.4)
    m = Mesh(42); C1, C2 = rgb("6a3fb8"), rgb("8a5ae0"); m.box((4.2, 4.2, 3.3), C1, at(z=1.75), bev=.18, top=C2)
    for z in (.2, 3.3):
        for s in (-1, 1): m.box((4.5, .4, .4), GOLD, at(0, s * 2.0, z), bev=.08); m.box((.4, 4.5, .4), GOLD, at(s * 2.0, 0, z), bev=.08)
    for sx in (-1, 1):
        for sy in (-1, 1): m.box((.42, .42, 3.4), GOLD, at(sx * 2.0, sy * 2.0, 1.75), bev=.08)
    for a in range(4):
        for i in range(2): m.box(((1.35, 1.9)[i], .16, (1.35, 1.9)[i]), (rgb("ffd23a"), RED)[i], at(z=1.75, rz=a * 1.571) @ at(y=-2.08 - .06 * (1 - i), ry=.785), bev=.05)
        m.rock(.22, rgb("ffe08a"), at(z=1.75, rz=a * 1.571) @ at(y=-2.24), slot="glow", rough=0)
    m.build("py_caja", ao=.45, dist=1.0)
    m = Mesh(43); m.box((4.4, 4.4, .4), C2, at(y=-2.2), bev=.12, top=rgb("a87af0")); m.box((1.4, 1.4, .15), RED, at(y=-2.2, z=.25, rz=.785), bev=.05); m.build("py_tapa", ao=.3, dist=.5)
    m = Mesh(44); m.ring(.95, .16, rgb("c8d0e0"), n=22); m.build("py_muelle")
    m = Mesh(45); m.cyl(.1, .1, .9, INK, at(.45, 0, 0, ry=1.571), n=7); m.cyl(.1, .1, 1.1, INK, at(.9, 0, .5), n=7); m.rock(.3, RED, at(1.15, 0, 1.0), rough=0, sub=2); m.build("py_manivela")
    m = Mesh(46); G = rgb("fbf6ff")  # Glove, palm down.
    m.rock(.85, G, at(s=(1, 1.05, .5)), rough=.05, sub=2); [m.cyl(.23, .21, .75, G, at(q, -1.0, 0, rx=1.571), n=8, bev=.05) for q in (-.52, 0, .52)]; [m.rock(.24, G, at(q, -1.4, 0), rough=0) for q in (-.52, 0, .52)]; m.cyl(.23, .2, .7, G, at(.85, -.25, 0, rx=1.571, rz=-.9), n=8, bev=.05); m.cyl(.6, .75, .45, RED, at(y=.95, rx=1.571), n=12, bev=.08); [m.box((.09, .5, .08), INK, at(q, .05, .42), bev=.02) for q in (-.3, 0, .3)]; m.build("py_mano", ao=.35, dist=.5)


def tienda():
    from world_bits import cap
    DI, DI2 = rgb("6fd8ff"), rgb("e8fbff")
    m = Mesh(60)  # jester hat
    m.cyl(.5, .48, .22, GOLD, at(z=.82), n=14, bev=.02)
    for i, c in enumerate(("d8343f", "6a3fb8", "2fb0a0")):
        p = at(z=.88, rz=i * TAU / 3 + .5)
        for k in range(5): m.cyl(.34 - .06 * k, .28 - .06 * k, .3, rgb(c), p @ at(z=.13), n=8, top=mix(rgb(c), W, .25)); p = p @ at(z=.24, ry=.42)
        m.rock(.11, rgb("ffe08a"), p, slot="glow", rough=0)
    m.build("cab_bufon", ao=.4, dist=.3)
    m = Mesh(61); K = rgb("2b2438"); m.cyl(.72, .62, .1, K, at(z=.84), n=16); m.cyl(.44, .4, .4, K, at(z=1.05), n=14, top=rgb("4a3f60")); [m.box((1.15, .09, .5), K, at(0, s * .47, 1.02, rx=-s * .25), bev=.04) for s in (-1, 1)]; m.rock(.14, W, at(0, -.58, 1.08, s=(1, .5, 1)), rough=0); [m.box((.4, .04, .06), W, at(0, -.57, .98, ry=q), bev=.01) for q in (-.6, .6)]; m.build("cab_pirata", ao=.4, dist=.3)
    m = Mesh(62); D, D2 = rgb("8a2438"), rgb("c04a4a"); m.rock(.6, D, at(z=.72, y=.05, s=(1, 1.02, .78)), rough=.06, sub=2, top=D2)
    for s in (-1, 1): m.cyl(.13, .02, .75, rgb("efe0c0"), at(s * .32, .15, 1.2, rx=-.6, ry=s * .35), n=6); m.rock(.09, rgb("ffd23a"), at(s * .25, -.5, .98), slot="glow", rough=0)
    [m.cyl(.09, .005, .3, D2, at(0, -.25 + .25 * i, 1.22 - .05 * i, rx=-.4), n=4) for i in range(3)]; m.build("cab_dragon", ao=.4, dist=.3)
    def crown(name, c, c2, slot, gem):
        m = Mesh(63); m.cyl(.47, .51, .24, c, at(z=.98), n=12, bev=.03, slot=slot, top=c2)
        for i in range(6): a = i * TAU / 6; m.cyl(.14, .01, .5, c, at(.45 * math.cos(a), .45 * math.sin(a), 1.3), n=5, slot=slot, top=c2); m.rock(.08, rgb(gem), at(.52 * math.cos(a + .52), .52 * math.sin(a + .52), 1.0), slot="glow", rough=0); m.rock(.07, c2, at(.46 * math.cos(a), .46 * math.sin(a), 1.58), slot="glow", rough=0)
        m.build(name, ao=.2, dist=.3)
    crown("cab_diamante", DI, DI2, "crystal", "ffffff"); crown("cab_rey", GOLD, rgb("ffe89a"), "metal", "ff4d6a")
    ala("w", 1.7, rgb("c04a4a"), rgb("e08a4a"), 3); w = bpy.data.objects["w"].data; m = Mesh(64)
    for s in (-1, 1):
        for p, c in zip(w.polygons, w.color_attributes["Col"].data): pass
        for p in w.polygons:
            q = [at(x=s * .08, y=.36, z=.25, rz=s * .35) @ V((s * w.vertices[i].co.x, w.vertices[i].co.y, w.vertices[i].co.z)) for i in p.vertices]; m.face(q if s > 0 else q[::-1], w.color_attributes["Col"].data[p.loop_start].color[:3], var=0)
    bpy.data.objects.remove(bpy.data.objects["w"]); m.build("esp_dragon")
    def wings(name, c, c2, slot, L):
        m = Mesh(65)
        for s in (-1, 1):
            for i in range(7): a = 1.25 - i * .27; l = L * (1 - .07 * i); m.blade([(.02, .02, 0), (.12, .12, l * .35), (.1, .1, l * .75), (.01, .01, l)], .035, c, c2, at(x=s * .1, y=.32 + .02 * i, z=.22, rx=-.18) @ at(rz=s * .3) @ at(ry=s * (1.571 - a)), slot=slot, eslot=slot)
        m.build(name)
    wings("esp_oro", GOLD, rgb("ffe89a"), "metal", 1.4); wings("esp_diamante", DI, DI2, "crystal", 1.55)
    m = Mesh(66)
    for s in (-1, 1): m.cyl(.2, .2, .75, rgb("d8e0ea"), at(s * .24, .48, .05), n=10, bev=.03); m.cyl(.2, .05, .28, RED, at(s * .24, .48, .56), n=10); m.cyl(.2, .13, .16, INK, at(s * .24, .48, -.4), n=10); m.cyl(.02, .13, .4, rgb("ffa03a"), at(s * .24, .48, -.66), n=6, slot="glow")
    m.box((.5, .14, .4), INK, at(0, .4, .05), bev=.04); m.build("esp_cohete", ao=.4, dist=.3)
    m = Mesh(67)
    for i, c in enumerate(("ff5a7a", "ffd23a", "5ac8ff", "8aff8a", "c08aff")):
        a = i * TAU / 5; p, q = V((.42 * math.cos(a), .62 + .42 * math.sin(a), 1.75 + .22 * (i % 2))), V((0, .4, .1)); d = p - q; m.box((d.length, .02, .02), CRE, Matrix.Translation((p + q) / 2) @ V((1, 0, 0)).rotation_difference(d).to_matrix().to_4x4(), bev=0); m.rock(.32, rgb(c), at(p.x, p.y, p.z, s=(1, 1, 1.15)), rough=0, sub=2, top=W)
    m.build("esp_globos")


reset(); osito(); soldado(); otros(); dragon(); payaso(); tienda(); export("criaturas.glb")
