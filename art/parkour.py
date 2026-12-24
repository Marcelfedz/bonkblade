"""Everything between fights: platforms per map, traps, key, chests, relics, jars. -> models/parkour.glb
Platform origin = centre of its walking surface."""
import math, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit import *
TAU = math.tau
GOLD, GOLD2, CRE, RED, INK, W = rgb("e8b13c"), rgb("ffe08a"), rgb("f6ecd8"), rgb("d8343f"), rgb("241d33"), (1, 1, 1)
ST, ST2, ST3, WD, WD2 = rgb("7f8296"), rgb("a8abba"), rgb("5c5f74"), rgb("6d4a35"), rgb("936848")


def rocks(name, R, seed):
    """Floating island chunk with grass on top."""
    m = Mesh(seed); NS = 16; r = random.Random(seed); prev = None; rad = [R * r.uniform(.93, 1.06) for _ in range(NS)]
    for i in range(6):
        t = i / 5; row = [V((rad[j] * (1 if i < 2 else (1 - t ** 1.3) ** .8 + .05) * math.cos(j * TAU / NS), rad[j] * (1 if i < 2 else (1 - t ** 1.3) ** .8 + .05) * math.sin(j * TAU / NS), 0 if i == 0 else -.22 if i == 1 else -.22 - R * 1.15 * t ** 1.3 * r.uniform(.9, 1.1))) for j in range(NS)]
        for j in range(NS):
            k = (j + 1) % NS
            if prev is None: m.face((V((0, 0, .0)), row[j], row[k]), mix(rgb("6fbf4b"), rgb("a9d95f"), r.random()))
            else: m.face((prev[j], row[j], row[k], prev[k]), rgb("5fae42") if i == 1 else mix(rgb("9a8fa0"), rgb("6a6078"), t + .2 * (i % 2)), var=.08)
        prev = row
    for i in range(int(R * 5)): a = i * 2.4; q = R * .78 * (.5 + .5 * ((i * .37) % 1)); x, y = q * math.cos(a), q * math.sin(a); [m.cyl(.05, 0, .3, rgb("9adf5a"), at(x + .06 * k, y, .13, rx=.3 * (k - 1), ry=.2), n=3) for k in range(3)]
    if R > 1.6: m.rock(.3, rgb("9a8fa0"), at(R * .7, 0, .1), top=rgb("cfc8d4")); m.cyl(.03, .03, .3, rgb("4f9a3a"), at(-R * .6, .3, .15), n=4); m.rock(.09, rgb("ff8fb8"), at(-R * .6, .3, .33), rough=0)
    m.build(name, ao=.5, dist=.8)


def islas():
    rocks("isla_s", 1.25, 1); rocks("isla_m", 1.75, 2); rocks("isla_l", 2.5, 3)
    m = Mesh(4); m.cyl(.5, .5, 5.4, WD2, at(z=-.5, ry=1.571), n=10, bev=.05, top=rgb("a87a54")); [m.cyl(.4, .4, .04, rgb("d8b080"), at(s * 2.72, 0, -.5, ry=1.571), n=10) for s in (-1, 1)]; m.box((5.0, .62, .1), rgb("7fbf4b"), at(z=-.02), bev=.04); m.cyl(.12, .06, .7, WD, at(1.2, -.6, -.3, rx=1.2), n=5); m.build("isla_viga", ao=.4, dist=.5)
    m = Mesh(5)  # bouncy mushroom: surface at 0
    m.cyl(.4, .55, 1.5, rgb("f0e4d4"), at(z=-1.05), n=10, bev=.05)
    for r1, r2, h, z in ((1.25, 1.4, .25, -.42), (1.4, 1.05, .22, -.18), (1.05, .6, .08, -.04)): m.cyl(r1, r2, h, rgb("ff5a7a"), at(z=z), n=16, top=rgb("ff9ab0"))
    [m.rock(.2, W, at(.85 * math.cos(i * 1.26), .85 * math.sin(i * 1.26), -.08, s=(1, 1, .35)), rough=0) for i in range(5)]; m.build("isla_bote", ao=.4, dist=.5)


def castillo():
    def plank(name, L, A):
        m = Mesh(10); n = max(2, round(A / .5))
        for i in range(n): m.box((L, A / n * .94, .16), mix(WD, WD2, m.r.random()), at(0, -A / 2 + A / n * (i + .5), -.08), bev=.03, top=mix(WD2, W, .15))
        for s in (-1, 1): m.box((.2, A * 1.02, .22), WD, at(s * L * .36, 0, -.27), bev=.03); [m.box((.2, .2, .1), rgb("4a4a5c"), at(s * L * .36, q * A * .4, .0), bev=.02) for q in (-1, 1)]
        for sx in (-1, 1):
            for sy in (-1, 1): m.cyl(.05, .05, .9, rgb("4a4a5c"), at(sx * L * .42, sy * A * .42, -.6, rx=sy * .5, ry=-sx * .5), n=5)
        m.rock(.32, rgb("8a5ae0"), at(z=-1.05), slot="glow", rough=.2); m.build(name, ao=.5, dist=.6)
    plank("cas_s", 2.3, 2.1); plank("cas_m", 3.1, 2.7)
    m = Mesh(11)
    for i in range(5):
        for j in range(5):
            if math.hypot(i - 2, j - 2) > 2.6: continue
            m.box((.97, .97, .55 + .25 * m.r.random()), mix(ST, ST3, m.r.random()), at(i - 2, j - 2, -.32), bev=.06, top=ST2)
    m.cyl(1.9, .7, 1.3, ST3, at(z=-1.2), n=9); m.rock(.5, rgb("8a5ae0"), at(z=-2.0), slot="glow", rough=.2); m.build("cas_l", ao=.5, dist=.8)
    m = Mesh(12); [m.box((.98, .85, .5), mix(ST, ST3, m.r.random()), at(-2 + i, 0, -.25), bev=.06, top=ST2) for i in range(5)]; m.build("cas_viga", ao=.4, dist=.5)
    m = Mesh(13)  # awning trampoline
    for i in range(6): m.box((.5, 2.6, .1), RED if i % 2 else CRE, at(-1.25 + .5 * i, 0, -.05 - .1 * abs(math.cos((i - 2.5) * .5))), bev=.02)
    [m.cyl(.08, .08, 1.1, WD, at(sx * 1.4, sy * 1.2, -.5), n=6) for sx in (-1, 1) for sy in (-1, 1)]; [m.box((3.0, .14, .14), WD, at(0, s * 1.3, -.05), bev=.03) for s in (-1, 1)]; m.build("cas_bote", ao=.4, dist=.5)
    m = Mesh(14)  # pendulum axe, pivot at 0, blade at -4.2
    m.cyl(.09, .09, 4.0, rgb("4a4a5c"), at(z=-2), n=6); m.cyl(.3, .3, .4, rgb("4a4a5c"), at(rx=1.571), n=10)
    P = [(-1.25, -3.9), (-.35, -3.6), (.35, -3.6), (1.25, -3.9), (1.0, -4.55), (0, -4.95), (-1.0, -4.55)]
    for s in (-1, 1): q = [V((x, s * .09 if 0 < i < 3 else s * .02, z)) for i, (x, z) in enumerate(P)]; m.face(q if s < 0 else q[::-1], rgb("aeb8c8"))
    for a, b in zip(P, P[1:] + P[:1]): m.box((math.hypot(b[0] - a[0], b[1] - a[1]), .1, .08), rgb("e4ebf4"), at((a[0] + b[0]) / 2, 0, (a[1] + b[1]) / 2, ry=-math.atan2(b[1] - a[1], b[0] - a[0])), bev=.02)
    m.build("cas_trampa", ao=.3, dist=.4)


def feria():
    def block(name, L, h, cs):
        m = Mesh(20); m.box((L, L, h), cs[0], at(z=-h / 2), bev=.14, top=mix(cs[0], W, .25))
        for a in range(4): m.box((L * .62, .08, h * .62), cs[1], at(z=-h / 2, rz=a * TAU / 4) @ at(y=-L / 2 - .01), bev=.03); m.box((L * .3, .1, h * .16), CRE, at(z=-h / 2, rz=a * TAU / 4) @ at(y=-L / 2 - .05, ry=.6), bev=.02); m.box((L * .3, .1, h * .16), CRE, at(z=-h / 2, rz=a * TAU / 4) @ at(y=-L / 2 - .05, ry=-.6), bev=.02)
        m.build(name, ao=.4, dist=.5)
    block("fer_s", 2.2, 1.4, (rgb("ff5a7a"), rgb("ffd23a"))); block("fer_m", 3.0, 1.6, (rgb("4fb0e0"), rgb("ff8ab0")))
    m = Mesh(21); m.cyl(2.3, 2.1, .5, rgb("8a4fc8"), at(z=-.25), n=20, bev=.08, top=GOLD); m.ring(2.25, .12, CRE, at(z=-.05), n=24); [m.rock(.15, rgb(("ffd860", "6fe0ff", "ff8ab0")[i % 3]), at(2.3 * math.cos(i * TAU / 12), 2.3 * math.sin(i * TAU / 12), -.28), slot="glow", rough=0) for i in range(12)]; m.cyl(1.4, .5, 1.0, RED, at(z=-1.0), n=14); m.cyl(.5, .3, .8, CRE, at(z=-1.8), n=10); m.build("fer_l", ao=.4, dist=.6)
    m = Mesh(22); [m.cyl(.45, .45, .63, RED if i % 2 else CRE, at(-2.45 + .61 * i, 0, -.45, ry=1.571), n=12) for i in range(9)]; [m.rock(.5, GOLD, at(s * 2.85, 0, -.45), rough=0, sub=2) for s in (-1, 1)]; m.build("fer_viga", ao=.3, dist=.4)
    m = Mesh(23); m.cyl(1.2, 1.2, 1.3, rgb("e0304a"), at(z=-.68), n=16, bev=.06); m.cyl(1.25, 1.25, .1, CRE, at(z=-.05), n=16); [m.ring(1.23, .08, GOLD, at(z=z), n=18) for z in (-.12, -1.25)]
    for i in range(8): a = i * TAU / 8; m.box((.09, .06, 1.2), GOLD, at(1.22 * math.cos(a), 1.22 * math.sin(a), -.68, rz=a + 1.571) @ at(ry=.35 * (-1) ** i), bev=0)
    m.box((.5, .5, .04), rgb("ffd23a"), at(z=.0, rz=.785), bev=.01); m.build("fer_bote", ao=.3, dist=.4)
    m = Mesh(24)  # boxing glove on a bar, pivot at 0
    m.cyl(.1, .1, 3.8, GOLD, at(z=-1.9), n=6); m.cyl(.3, .3, .4, rgb("8a4fc8"), at(rx=1.571), n=10); m.rock(.95, RED, at(z=-4.2, s=(1.1, .85, 1)), rough=.05, sub=2, top=rgb("ff7a80")); m.rock(.42, RED, at(.75, -.3, -3.95), rough=.05, sub=2); m.cyl(.55, .62, .5, CRE, at(z=-3.4), n=12, bev=.05); m.build("fer_trampa", ao=.3, dist=.4)


def comun():
    m = Mesh(30)  # key, upright
    m.ring(.32, .1, GOLD, at(z=.62, rx=1.571), slot="metal", n=18, top=GOLD2); m.cyl(.085, .085, 1.0, GOLD, at(z=-.15), n=8, slot="metal", top=GOLD2); [m.box((.34 - .08 * i, .12, .14), GOLD, at(.2 - .04 * i, 0, -.55 + .24 * i), slot="metal", bev=.03) for i in range(2)]; m.cyl(.15, .15, .1, GOLD, at(z=.3), n=10, slot="metal"); m.rock(.16, rgb("ff5a8a"), at(z=.62), slot="glow", rough=0); m.build("llave_oro")
    m = Mesh(31); m.box((1.1, .4, 1.0), GOLD, at(z=0), slot="metal", bev=.14, top=GOLD2); m.ring(.36, .1, rgb("c8d0dc"), at(z=.52, rx=1.571), slot="metal", n=16); m.cyl(.15, .15, .1, INK, at(y=-.2, z=.08, rx=1.571), n=10); m.box((.13, .1, .3), INK, at(y=-.2, z=-.12), bev=.02); m.build("candado", ao=.2, dist=.3)
    m = Mesh(32); m.box((1.5, 1.0, .7), WD2, at(z=.38), bev=.06); [m.box((.16, 1.08, .76), GOLD, at(x, 0, .38), slot="metal", bev=.04) for x in (-.62, 0, .62)]; m.box((1.58, 1.08, .12), GOLD, at(z=.06), slot="metal", bev=.03); m.box((1.3, .8, .06), GOLD2, at(z=.7), slot="glow", bev=.02); m.build("cofre_base", ao=.4, dist=.4)
    m = Mesh(33)  # lid, hinge at 0, extends to -Y
    for i in range(6): a = math.pi * (i + .5) / 6; m.box((1.5, .3, .1), WD2, at(0, -.5 + .5 * math.cos(a), .42 * math.sin(a), rx=a - 1.571), bev=.02, top=mix(WD2, W, .2)); [m.box((.17, .31, .13), GOLD, at(x, -.5 + .5 * math.cos(a), .42 * math.sin(a) + .02, rx=a - 1.571), slot="metal", bev=.02) for x in (-.62, 0, .62)]
    m.box((.32, .12, .36), GOLD, at(0, -1.03, -.02), slot="metal", bev=.04); m.rock(.08, rgb("ff5a8a"), at(0, -1.1, -.02), slot="glow", rough=0); m.build("cofre_tapa", ao=.3, dist=.4)
    m = Mesh(34); m.cyl(.07, .07, 2.4, CRE, at(z=1.2), n=6); m.rock(.13, GOLD, at(z=2.45), rough=0); m.cyl(.35, .4, .16, ST, at(z=.08), n=8); m.build("banderin_palo")
    m = Mesh(35); [m.face(q, rgb("9aa0b0"), var=0) for q in ([V((0, 0, .4)), V((1.2, 0, 0)), V((0, 0, -.4))], [V((0, 0, -.4)), V((1.2, 0, 0)), V((0, 0, .4))])]; m.build("banderin")
    # Breakables.
    m = Mesh(36); C = rgb("c8704a"); [m.cyl(r1, r2, h, C, at(z=z), n=10, top=rgb("e8986a")) for r1, r2, h, z in ((.22, .42, .3, .15), (.42, .36, .35, .47), (.36, .2, .2, .75), (.2, .28, .12, .9))]; m.ring(.4, .04, CRE, at(z=.36), n=12); m.build("rompe1", ao=.4, dist=.3)
    m = Mesh(37); m.cyl(.38, .44, .48, WD2, at(z=.24), n=10); m.cyl(.44, .38, .48, WD2, at(z=.72), n=10, top=mix(WD2, W, .2)); [m.cyl(.45, .45, .08, rgb("4a4a5c"), at(z=z), n=10) for z in (.18, .78)]; m.build("rompe2", ao=.4, dist=.3)
    m = Mesh(38); m.box((.85, .85, .8), rgb("4fb0e0"), at(z=.4), bev=.05); m.box((.9, .2, .84), rgb("ff5a7a"), at(z=.4), bev=.02); m.box((.2, .9, .84), rgb("ff5a7a"), at(z=.4), bev=.02); [m.rock(.17, rgb("ff5a7a"), at(s * .16, 0, .92, s=(1.2, .6, .8)), rough=.1) for s in (-1, 1)]; m.build("rompe3", ao=.4, dist=.3)
    m = Mesh(39); m.cyl(.9, 1.05, .35, ST, at(z=.17), n=10, bev=.05, top=ST2); m.cyl(.6, .7, .5, ST3, at(z=.55), n=10, bev=.05, top=ST2); m.ring(.62, .05, GOLD, at(z=.8), slot="metal", n=16); m.build("pedestal", ao=.4, dist=.4)
    m = Mesh(40); m.cyl(.16, .2, 1.1, WD, at(z=.55), n=6); m.cyl(.42, .36, 1.0, rgb("d9b878"), at(z=1.15), n=10, bev=.05); m.box((1.7, .16, .16), WD, at(z=1.45), bev=.04); m.rock(.36, rgb("d9b878"), at(z=2.0), rough=.05, sub=2); [m.box((.13, .05, .13), INK, at(s * .13, -.34, 2.05, ry=.785), bev=0) for s in (-1, 1)]; [m.ring(.18 + .16 * i, .05, RED if i % 2 == 0 else CRE, at(y=-.42 - .01 * i, z=1.2, rx=1.571), n=16) for i in range(2)]; m.build("muneco", ao=.4, dist=.4)


def reliquias():
    """Three relics and one duck per map, about 1 m tall, origin at the centre."""
    G = rgb("bfe8ff")
    m = Mesh(50); m.cyl(.36, .4, .7, G, n=12, slot="crystal"); m.cyl(.3, .3, .14, WD2, at(z=.44), n=10); [m.rock(r, W, at(x, 0, z), slot="glow", rough=.1, sub=2) for x, z, r in ((-.1, -.1, .19), (.12, -.05, .16), (0, .06, .17))]; m.build("rel_1_1")
    m = Mesh(51); m.cyl(.5, .5, .14, GOLD, at(rx=1.571), slot="metal", n=20, bev=.03); m.cyl(.4, .4, .18, rgb("2f4a88"), at(rx=1.571), n=20)
    for i in range(4): a = i * 1.571; L = .42 if i % 2 else .3; m.face([V((0, -.12, 0)), V((.08 * math.cos(a + 1.3), -.11, .08 * math.sin(a + 1.3))), V((L * math.cos(a), -.11, L * math.sin(a))), V((.08 * math.cos(a - 1.3), -.11, .08 * math.sin(a - 1.3)))][::-1], GOLD2 if i % 2 else rgb("ff5a6a"), "glow")
    m.ring(.12, .04, GOLD, at(z=.6, rx=1.571), slot="metal", n=12); m.build("rel_1_2")
    m = Mesh(52); m.rock(.4, GOLD, at(s=(.85, 1.1, .6)), slot="metal", rough=0, sub=2, top=GOLD2); m.rock(.22, rgb("8a5a1a"), at(y=-.44), slot="metal", rough=0, sub=2); m.box((.03, .8, .04), INK, at(z=.23), bev=0); [m.rock(.08, rgb("5af0d0"), at(s * .1, -.6, .08), slot="glow", rough=0) for s in (-1, 1)]; [m.cyl(.035, .02, .4, rgb("8a5a1a"), at(s * .42, -.25 + .25 * i, -.1, ry=s * 1.9), n=5) for s in (-1, 1) for i in range(3)]; m.build("rel_1_3")
    m = Mesh(53); m.rock(.48, rgb("a82a48"), at(s=(.82, .82, 1.1)), rough=.03, sub=2, top=rgb("ff7a7a"))
    for i in range(16): z = .9 - 1.8 * (i + .5) / 16; a = i * 2.4; q = math.sqrt(1 - z * z); m.box((.17, .17, .06), GOLD if i % 3 == 0 else rgb("d84a5a"), at(.4 * q * math.cos(a), .4 * q * math.sin(a), .53 * z, rz=a) @ at(ry=1.571 - math.asin(z)), bev=.02)
    m.ring(.26, .1, rgb("8a6a3a"), at(z=-.42), n=14); m.build("rel_2_1")
    m = Mesh(54); [m.cyl(r1, r2, h, GOLD, at(z=z), slot="metal", n=14, top=GOLD2) for r1, r2, h, z in ((.32, .28, .08, -.5), (.08, .08, .4, -.28), (.1, .36, .22, .0), (.36, .4, .4, .3))]; m.cyl(.36, .36, .03, rgb("c03050"), at(z=.47), n=14, slot="glow"); [m.rock(.07, rgb(("5af0d0", "ff5a8a")[i % 2]), at(.4 * math.cos(i * TAU / 8), .4 * math.sin(i * TAU / 8), .3), slot="glow", rough=0) for i in range(8)]; m.build("rel_2_2")
    m = Mesh(55); m.cyl(.24, .24, .55, GOLD, at(ry=1.571), slot="metal", n=12, top=GOLD2); [m.rock(.25, GOLD, at(s * .28, 0, 0), slot="metal", rough=.05, sub=2, top=GOLD2) for s in (-1, 1)]; m.r.seed(3); [m.box((.07, .07, .05), GOLD2, at(m.r.uniform(-.4, .4), .24 * math.cos(q), .24 * math.sin(q), rx=q), slot="metal", bev=0) for q in [i * .39 for i in range(16)]]; m.cyl(.5, .4, .06, W, at(z=-.3), n=16); m.build("rel_2_3")
    m = Mesh(56); m.box((1.05, .08, .55), GOLD, slot="metal", bev=.03, top=GOLD2); m.box((.85, .1, .38), rgb("fff2c0"), bev=.02); [m.box((.34, .12, .09), rgb("d84a6a"), at(ry=q), bev=.01) for q in (0, .785, 1.571, 2.356)]; [m.rock(.05, INK, at(s * .5, 0, -.2 + .13 * i), rough=0) for s in (-1, 1) for i in range(4)]; m.build("rel_3_1")
    m = Mesh(57); m.box((.8, .6, .45), rgb("6a3fb8"), at(z=-.2), bev=.05); [m.box((.86, .66, .08), GOLD, at(z=z), slot="metal", bev=.02) for z in (-.4, .02)]; m.cyl(.05, .05, .3, GOLD, at(.5, 0, -.2, ry=1.571), slot="metal", n=6); m.rock(.09, RED, at(.65, 0, -.1), rough=0); m.cyl(.13, .02, .34, rgb("ff9ac0"), at(z=.2), n=10); m.rock(.1, rgb("ffe0c8"), at(z=.42), rough=0); m.box((.4, .04, .04), rgb("ffe0c8"), at(z=.32, ry=.4), bev=0); m.build("rel_3_2")
    m = Mesh(58); F, F2 = GOLD, GOLD2
    m.rock(.3, F, at(z=-.2, s=(1, .9, 1.05)), slot="metal", rough=.04, sub=2, top=F2); m.rock(.29, F, at(z=.24), slot="metal", rough=.04, sub=2, top=F2); [m.rock(.12, F, at(s * .23, 0, .46), slot="metal", rough=0) for s in (-1, 1)]; [m.rock(.12, F, at(s * .3, -.05, -.14), slot="metal", rough=0) for s in (-1, 1)]; [m.rock(.13, F, at(s * .16, -.12, -.46), slot="metal", rough=0) for s in (-1, 1)]; [m.rock(.045, INK, at(s * .1, -.26, .3), rough=0) for s in (-1, 1)]; m.rock(.05, INK, at(0, -.31, .2), rough=0); m.cyl(.34, .3, .1, rgb("2f4a88"), at(z=.5), n=12); m.box((.4, .3, .04), INK, at(0, -.28, .46, rx=.2), bev=.02); m.build("rel_3_3")
    Y = GOLD
    for k in range(1, 4):  # golden ducks: aviator goggles, helmet with plume, party hat
        m = Mesh(60 + k); m.rock(.36, Y, at(y=.05, z=-.15, s=(.95, 1.2, .8)), slot="metal", rough=.04, sub=2, top=GOLD2); m.rock(.25, Y, at(y=-.24, z=.24), slot="metal", rough=.03, sub=2, top=GOLD2); m.box((.22, .24, .07), rgb("ff7a2e"), at(y=-.52, z=.2), bev=.03); m.cyl(.1, .01, .3, Y, at(y=.48, z=.0, rx=-1.0), slot="metal", n=6); [m.rock(.05, INK, at(s * .12, -.43, .31), rough=0) for s in (-1, 1)]
        if k == 1: [m.ring(.09, .03, rgb("6a4a35"), at(s * .11, -.42, .34, rx=1.571), n=12) for s in (-1, 1)]; m.ring(.25, .025, rgb("6a4a35"), at(y=-.22, z=.33), n=16)
        if k == 2: m.cyl(.27, .24, .16, rgb("9aa3b8"), at(y=-.22, z=.42), n=10); m.rock(.24, rgb("9aa3b8"), at(y=-.22, z=.48, s=(1, 1, .7)), rough=0, sub=2); m.cyl(.07, .02, .4, RED, at(y=-.12, z=.72, rx=-.5), n=6)
        if k == 3: [m.cyl(.2 - .06 * i, .14 - .06 * i, .15, rgb(("ff5a7a", "ffd23a", "5ac8ff")[i]), at(y=-.22, z=.5 + .14 * i), n=10) for i in range(3)]; m.rock(.07, W, at(y=-.22, z=.95), slot="glow", rough=0)
        m.build(f"rel_{k}_4")


reset(); islas(); castillo(); feria(); comun(); reliquias(); export("parkour.glb")
