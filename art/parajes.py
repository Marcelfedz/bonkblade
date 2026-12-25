"""Landmarks far from the arenas and the pieces of the long routes. -> models/parajes.glb
Platforms: origin at the centre of the walking surface. Landmarks: origin at the height of the first platform."""
import math, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit import *
TAU = math.tau
GOLD, GOLD2, CRE, RED, INK, W = rgb("e8b13c"), rgb("ffe08a"), rgb("f6ecd8"), rgb("d8343f"), rgb("241d33"), (1, 1, 1)
ST, ST2, ST3, WD, WD2 = rgb("7f8296"), rgb("a8abba"), rgb("5c5f74"), rgb("6d4a35"), rgb("936848")
IR = rgb("4a4a5c")


def chunk(m, R, seed, x=0, y=0, z=0, deep=1.15, NS=18):
    r = random.Random(seed); prev = None; rad = [R * r.uniform(.92, 1.06) for _ in range(NS)]
    for i in range(7):
        t = i / 6; k = 1 if i < 2 else (1 - t ** 1.3) ** .8 + .05; row = [V((x + rad[j] * k * math.cos(j * TAU / NS), y + rad[j] * k * math.sin(j * TAU / NS), z + (0 if i == 0 else -.25 if i == 1 else -.25 - R * deep * t ** 1.3 * r.uniform(.9, 1.1)))) for j in range(NS)]
        for j in range(NS):
            q = (j + 1) % NS
            if prev is None: m.face((V((x, y, z)), row[j], row[q]), mix(rgb("6fbf4b"), rgb("a9d95f"), r.random()))
            else: m.face((prev[j], row[j], row[q], prev[q]), rgb("5fae42") if i == 1 else mix(rgb("9a8fa0"), rgb("6a6078"), t + .2 * (i % 2)), var=.08)
        prev = row


def piezas():
    m = Mesh(1); chunk(m, 3.6, 5, deep=.8); [m.cyl(.05, 0, .3, rgb("9adf5a"), at(3.1 * math.cos(i * 2.4), 3.1 * math.sin(i * 2.4), .13), n=3) for i in range(16)]; m.build("isla_xl", ao=.4, dist=.8)
    m = Mesh(2)
    for i in range(7):
        for j in range(7):
            if math.hypot(i - 3, j - 3) < 3.7: m.box((.97, .97, .6 + .3 * m.r.random()), mix(ST, ST3, m.r.random()), at(i - 3, j - 3, -.34), bev=.06, top=ST2)
    m.cyl(3.0, 1.0, 1.6, ST3, at(z=-1.3), n=10); m.rock(.7, rgb("8a5ae0"), at(z=-2.3), slot="glow", rough=.2); m.build("cas_xl", ao=.4, dist=.8)
    m = Mesh(3); m.cyl(3.55, 3.3, .6, rgb("3f74d0"), at(z=-.3), n=28, bev=.08, top=CRE); [m.ring(q, .05, (RED, GOLD, rgb("3f74d0"))[i], at(z=.0), n=28) for i, q in enumerate((1.2, 2.2, 3.2))]; [m.rock(.16, rgb(("ffd860", "6fe0ff", "ff8ab0")[i % 3]), at(3.55 * math.cos(i * TAU / 16), 3.55 * math.sin(i * TAU / 16), -.3), slot="glow", rough=0) for i in range(16)]; m.build("fer_xl", ao=.3, dist=.6)
    # Sweeping arms, pivot at the walking surface.
    m = Mesh(4); m.cyl(.35, .45, 1.1, rgb("9a8fa0"), at(z=.5), n=8); m.cyl(.2, .2, 6.6, WD2, at(z=.55, ry=1.571), n=8, top=rgb("a87a54")); [m.cyl(.09, 0, .4, rgb("f0e4d4"), at(s * (1 + .5 * i), 0, .8), n=5) for s in (-1, 1) for i in range(5)]; m.build("isla_barre")
    m = Mesh(5); m.cyl(.4, .5, 1.1, IR, at(z=.5), n=8); m.cyl(.13, .13, 6.6, IR, at(z=.55, ry=1.571), n=8); [m.rock(.34, IR, at(s * 3.1, 0, .55), rough=0) for s in (-1, 1)]; [m.cyl(.1, 0, .35, rgb("aeb8c8"), at(s * 3.1, 0, .55, rx=a) @ at(z=.42), n=5) for s in (-1, 1) for a in (0, 1.571, 3.14, 4.71)]; [m.ring(.2, .05, RED, at(s * (1 + .6 * i), 0, .55, ry=1.571), n=8) for s in (-1, 1) for i in range(3)]; m.build("cas_barre")
    m = Mesh(6); m.cyl(.4, .5, 1.2, rgb("8a4fc8"), at(z=.5), n=12, bev=.05, top=GOLD); [m.cyl(.2, .2, .5, RED if i % 2 else CRE, at(-2.75 + .5 * i, 0, .55, ry=1.571), n=10) for i in range(12)]; [m.rock(.5, RED, at(s * 3.15, 0, .6, s=(1.1, .85, 1)), rough=.05, sub=2, top=rgb("ff7a80")) for s in (-1, 1)]; m.build("fer_barre")
    # Hubs of the turning platforms: surface height 0, seen from above and the side.
    m = Mesh(7); m.rock(1.2, rgb("8a7f98"), at(z=-.6, s=(1, 1, 1.5)), seed=3, top=rgb("6fbf4b")); [m.rock(.34, rgb("7fe0ff"), at(.9 * math.cos(a), .9 * math.sin(a), .5, s=(.6, .6, 2)), slot="glow", rough=.1) for a in (.3, 2.4, 4.4)]; m.build("isla_eje", ao=.4)
    m = Mesh(8); m.cyl(2.0, 2.0, .4, rgb("b8863a"), at(z=-.7), n=20, bev=.05, top=GOLD); [m.box((.5, .55, .4), rgb("b8863a"), at(2.15 * math.cos(i * TAU / 14), 2.15 * math.sin(i * TAU / 14), -.7, rz=i * TAU / 14), bev=.05, top=GOLD) for i in range(14)]; m.cyl(.45, .45, 1.6, IR, at(z=-.5), n=10); [m.box((3.6, .3, .1), IR, at(z=-.46, rz=a), bev=.02) for a in (0, 1.047, 2.094)]; m.build("cas_eje", ao=.4)
    m = Mesh(9); m.cyl(1.3, 1.5, .8, RED, at(z=-.7), n=16, bev=.06, top=CRE); m.cyl(1.7, .1, 1.4, rgb("ffd23a"), at(z=1.9), n=12, top=GOLD2); m.cyl(.3, .3, 1.6, CRE, at(z=.5), n=10); m.rock(.3, rgb("ff8ab0"), at(z=2.7), slot="glow", rough=0); m.build("fer_eje", ao=.3)
    # Timed switch.
    m = Mesh(10); m.cyl(.75, .85, .18, INK, at(z=.09), n=14); m.build("boton_base")
    m = Mesh(11); m.cyl(.6, .66, .2, rgb("ff5a4a"), at(z=.28), n=14, bev=.05, slot="glow"); m.build("boton")
    # Carriers.
    m = Mesh(12); B, B2 = rgb("4f7fc8"), rgb("dceaf8"); n = 14
    prof = [(-5.6, .5, -.4), (-4.4, 1.1, -.75), (-2.6, 1.9, -1.35), (-.4, 2.5, -1.75), (2.0, 2.6, -1.8), (4.0, 2.1, -1.6), (5.4, 1.2, -1.45), (5.9, .3, -1.4)]; rows = []
    for x, q, z in prof: rows.append([V((x, q * math.cos(j * TAU / n), max(-3.8, min(-.12, z + q * .82 * math.sin(j * TAU / n))) if abs(x) < 4.2 else z + q * .7 * math.sin(j * TAU / n))) for j in range(n)])
    for a, b in zip(rows, rows[1:]):
        for j in range(n): k = (j + 1) % n; low = math.sin((j + .5) * TAU / n) < -.25; m.face((a[j], a[k], b[k], b[j]), B2 if low else B, var=.04); 
    m.face(rows[0], B); m.face(rows[-1][::-1], B)
    m.cyl(2.35, 2.6, .3, rgb("6fbf4b"), at(z=-.15), n=16, top=rgb("a9d95f")); [m.cyl(.05, 0, .35, rgb("9adf5a"), at(2.0 * math.cos(i * 2.4), 2.0 * math.sin(i * 2.4), .15), n=3) for i in range(12)]; m.rock(.13, rgb("ff8fb8"), at(1.5, 1.4, .25), rough=0); m.rock(.13, rgb("ffe08a"), at(-1.3, -1.6, .22), rough=0)
    for s in (-1, 1): m.rock(.26, INK, at(4.7, s * 1.42, -1.25), rough=0); m.rock(.09, W, at(4.85, s * 1.62, -1.15), slot="glow", rough=0); m.box((1.5, 3.2, .22), B, at(1.6, s * 3.2, -2.3, rx=-s * .35, rz=s * .35), bev=.09); m.box((1.5, 2.1, .2), B, at(-6.4, s * 1.0, -.2, rz=-s * .5, rx=s * .15), bev=.08)
    m.build("isla_va", ao=.4, dist=1.2)
    m = Mesh(13); [m.box((4.5, .72, .3), mix(WD, WD2, m.r.random()), at(0, -1.85 + .74 * i, -.15), bev=.04, top=mix(WD2, W, .12)) for i in range(6)]; [m.box((.4, 4.6, .4), IR, at(s * 1.6, 0, -.45), bev=.05) for s in (-1, 1)]; [m.cyl(.06, .06, 7, IR, at(sx * 2.0, sy * 2.1, 3.4), n=5) for sx in (-1, 1) for sy in (-1, 1)]; m.box((4.6, 4.8, .3), IR, at(z=7), bev=.08); [m.cyl(.5, .5, .3, rgb("b8863a"), at(s * 1.2, 0, 7.4, rx=1.571), n=12) for s in (-1, 1)]; [m.rock(.2, rgb("ffb84a"), at(sx * 2.0, sy * 2.1, 2.2), slot="glow", rough=0) for sx in (-1, 1) for sy in (-1, 1)]; m.build("cas_va", ao=.4, dist=.8)
    m = Mesh(14); m.box((4.6, 3.6, 1.3), RED, at(z=-.72), bev=.3, top=rgb("ff7a80")); m.box((4.0, 3.0, .08), CRE, at(z=-.02), bev=.02); [m.cyl(.55, .55, .3, INK, at(sx * 1.5, sy * 1.85, -1.25, rx=1.571), n=12) for sx in (-1, 1) for sy in (-1, 1)]; [m.rock(.3, rgb("ffe08a"), at(2.3, s * 1.1, -.7), slot="glow", rough=0) for s in (-1, 1)]
    for i in range(5): x, y, z = (-3.0 + 1.5 * i, -1.2 + .6 * ((i * 7) % 5), 0); m.cyl(.03, .03, 0.01, CRE, at(x, y, 0), n=4)
    m.build("fer_va", ao=.4, dist=.8)
    # Column segments below the grounded platforms, height 2, hanging from 0.
    m = Mesh(15); m.cyl(.95, 1.0, 1.96, ST, at(z=-1), n=10, bev=.06, top=ST2); m.build("cas_pila", ao=.2, dist=.5)
    m = Mesh(16); m.box((1.94, 1.94, 1.94), W, at(z=-1), bev=.16); [m.box((1.1, .06, 1.1), (.72, .72, .72), at(z=-1, rz=a * TAU / 4) @ at(y=-.98), bev=.02) for a in range(4)]; m.build("fer_pila", ao=.2, dist=.5)


def blob(m, x, y, z, r, seed, a, b): m.rock(r, a, at(x, y, z, s=(1, 1, .72)), slot="leaf", rough=.35, sub=2, seed=seed, top=b)


def parajes():
    # World tree: the spiral winds round it at radius 8.9.
    m = Mesh(20); chunk(m, 6.4, 9, z=-.6, deep=1.5, NS=26); n = 12; prev = None; H = 27
    for i in range(12):
        t = i / 11; q = 3.6 * (1 - t) ** 1.6 * .55 + 2.5 - .9 * t; tw = .5 * t; cx, cy = .6 * math.sin(t * 5), .6 * math.sin(t * 3.4); row = [V((cx + q * (1 + .16 * math.sin(3 * a + 2)) * math.cos(a + tw), cy + q * (1 + .16 * math.sin(3 * a + 2)) * math.sin(a + tw), -.9 + H * t)) for a in [j * TAU / n for j in range(n)]]
        if prev: [m.face((prev[j], prev[(j + 1) % n], row[(j + 1) % n], row[j]), mix(rgb("7a5540"), rgb("a87a58"), .5 + .5 * math.sin(j * 2.1)), "prop", .08) for j in range(n)]
        prev = row
    for i in range(6): a = i * TAU / 6 + .3; m.cyl(.8, .15, 4.0, rgb("7a5540"), at(3.0 * math.cos(a), 3.0 * math.sin(a), -.2, rz=a) @ at(ry=1.75), n=6, slot="prop")
    for i in range(7):
        a = i * 2.4; z = 13 + 2.0 * i; L = 4.4 - .15 * i; m.cyl(.55, .22, L, rgb("7a5540"), at(1.4 * math.cos(a), 1.4 * math.sin(a), z, rz=a) @ at(ry=1.1) @ at(z=L / 2), n=6, slot="prop"); blob(m, (1.4 + L * .85) * math.cos(a), (1.4 + L * .85) * math.sin(a), z + 2.2, 1.7, i, rgb("4f9a3a"), rgb("a8df5a"))
    for i in range(15): a = i * 2.4; q = 8.2 * math.sqrt(i / 15); blob(m, q * math.cos(a), q * math.sin(a), 35 - .055 * q * q + 1.2 * math.sin(i * 1.7), 4.4 - .12 * q, 30 + i, mix(rgb("3f8a3a"), rgb("5fae42"), (i % 3) / 2), rgb("b8e86a"))
    m.cyl(1.7, .5, 9, rgb("7a5540"), at(z=29), n=9, slot="prop"); [m.rock(.28, rgb("ffe08a"), at(7.0 * math.cos(i * 2.4), 7.0 * math.sin(i * 2.4), 30.5 - 1.1 * (i % 4)), slot="glow", rough=0) for i in range(16)]; [m.cyl(.02, .02, 3.4, rgb("7a5540"), at(7.0 * math.cos(i * 2.4), 7.0 * math.sin(i * 2.4), 32.2 - 1.1 * (i % 4)), n=3, slot="prop") for i in range(16)]
    m.build("arbol", ao=.5, dist=2.5, rays=10)
    # Clock tower, spiral radius 8.9 round a 4.6 shaft that comes out of the lake.
    m = Mesh(21); R = 4.4
    for i in range(22): m.cyl(R * (1.12 if i % 6 == 0 else 1), R * (1.12 if i % 6 == 0 else 1), 1.96, mix(ST, ST3, m.r.uniform(0, .45)), at(z=-19 + 2 * i, rz=.13 * (i % 2)), n=16, slot="prop", bev=.07, top=ST2)
    for a in range(4):
        F = at(rz=a * TAU / 4 + .4) @ at(y=-R - .15, z=15.5); m.cyl(2.7, 2.7, .5, rgb("b8863a"), F @ at(rx=1.571), n=26, slot="prop", bev=.05); m.cyl(2.35, 2.35, .3, rgb("fff0c8"), F @ at(y=-.2, rx=1.571), n=26, slot="glow")
        for k in range(12): b = k * TAU / 12; m.box((.14, .1, .45), INK, F @ at(1.95 * math.sin(b), -.4, 1.95 * math.cos(b), ry=b), slot="prop", bev=0)
        m.box((.2, .12, 1.9), INK, F @ at(ry=-.9) @ at(y=-.42, z=.8), slot="prop", bev=.02); m.box((.26, .12, 1.3), INK, F @ at(ry=1.2) @ at(y=-.42, z=.5), slot="prop", bev=.02)
    for i in range(14): a = i * 2.4; m.box((.3, .7, 1.5), rgb("ffc870"), at((R + .02) * math.cos(a), (R + .02) * math.sin(a), -9 + 1.5 * i, rz=a), slot="glow", bev=.05)
    z = 24.9; m.cyl(5.6, 4.6, .9, ST2, at(z=z), n=16, slot="prop", bev=.1)
    for i in range(8): a = i * TAU / 8 + .2; m.cyl(.45, .45, 6, ST, at(4.3 * math.cos(a), 4.3 * math.sin(a), z + 3.4), n=8, slot="prop", top=ST2)
    m.cyl(5.7, 5.4, .8, ST2, at(z=z + 6.8), n=16, slot="prop", bev=.1); m.cyl(6.4, .1, 9, rgb("2f4a78"), at(z=z + 11.6), n=16, slot="prop", top=rgb("5a7ab0")); m.cyl(1.6, .8, 1.9, GOLD, at(z=z + 3.4), n=14, slot="metal"); m.cyl(1.9, 1.6, .3, GOLD, at(z=z + 2.4), n=14, slot="metal"); m.rock(.5, GOLD, at(z=z + 16.3), slot="metal", rough=0)
    m.build("reloj", ao=.5, dist=2, rays=10)
    # Broken ring to jump through, 7 m clear.
    m = Mesh(22)
    for i in range(20):
        if i in (3, 4): continue
        a = i * TAU / 20; m.box((1.6, 1.5, 2.55), mix(rgb("a89cae"), rgb("7f7490"), m.r.random()), at(7.6 * math.cos(a), 0, 7.6 * math.sin(a), ry=-a), slot="prop", bev=.14, top=rgb("8fcf5a")); 
        if i % 4 == 0: m.box((.5, 1.62, 1.0), rgb("7fe0ff"), at(7.6 * math.cos(a), 0, 7.6 * math.sin(a), ry=-a), slot="glow", bev=.05)
    m.build("aro_isla", ao=.4)
    # Broken aqueduct arch across the route.
    m = Mesh(23)
    for s in (-1, 1): [m.box((2.0, 2.2, 1.95), mix(ST, ST3, m.r.random() * .5), at(s * 7, 0, 5 - 2 * i), slot="prop", bev=.1, top=ST2) for i in range(17)]
    for i in range(11): a = math.pi * (i + .5) / 11; m.box((1.7, 2.0, 2.05), mix(ST, ST3, m.r.random() * .5), at(7 * math.cos(a), 0, 5.8 + 5.4 * math.sin(a), ry=-a), slot="prop", bev=.1, top=ST2)
    for s in (-1, 1): m.box((1.4, .12, 3.6), rgb("7a2540"), at(s * 7, -1.2, 3.6), slot="prop", bev=.02); m.rock(.3, rgb("ffb84a"), at(s * 5.7, 0, 3.4), slot="glow", rough=0)
    m.build("aro_cas", ao=.4)
    # Fair: hoop of bulbs, giant bath duck, stacking rings.
    m = Mesh(24); [m.box((1.0, 1.0, 2.35), (RED, CRE)[i % 2], at(7.2 * math.cos(i * TAU / 20), 0, 7.2 * math.sin(i * TAU / 20), ry=-i * TAU / 20), slot="prop", bev=.2) for i in range(20)]; [m.rock(.24, rgb(("ffd860", "6fe0ff", "ff8ab0")[i % 3]), at(6.6 * math.cos(i * TAU / 30), 0, 6.6 * math.sin(i * TAU / 30)), slot="glow", rough=0) for i in range(30)]; m.build("aro_fer")
    m = Mesh(25); Y = rgb("ffd02e"); m.rock(6, Y, at(z=2.5, s=(1.25, 1, .75)), rough=.03, sub=3, top=rgb("ffe880")); m.rock(3.5, Y, at(3.6, 0, 9), rough=.02, sub=3, top=rgb("ffe880")); m.box((2.6, 2.9, .9), rgb("ff7a2e"), at(7.2, 0, 8.6), bev=.4); [m.rock(.55, INK, at(6.2, s * 1.75, 10.2), rough=0, sub=2) for s in (-1, 1)]; [m.rock(.18, W, at(6.6, s * 1.95, 10.45), slot="glow", rough=0) for s in (-1, 1)]; m.cyl(1.8, .2, 3, Y, at(-7.4, 0, 5.2, ry=-.9), n=10); [m.rock(2.6, Y, at(-1.5, s * 5.2, 4.0, s=(1.4, .45, .8)), rough=.03, sub=2, top=rgb("ffe880")) for s in (-1, 1)]; m.build("pato_g", ao=.4, dist=3, rays=10)
    m = Mesh(26); m.cyl(5, 5, .8, CRE, at(z=.3), n=24, bev=.1); m.cyl(.8, .6, 13, CRE, at(z=6), n=12); [m.ring(4.2 - .55 * i, 1.0, rgb(("ff5a5a", "ff9a3a", "ffd23a", "6fd08a", "5ac8ff", "c08aff")[i]), at(z=1.6 + 1.85 * i), n=26, m=10) for i in range(6)]; m.rock(1.3, RED, at(z=13.2), rough=0, sub=2); m.build("anillas", ao=.4, dist=2, rays=10)
    # Bench of spare balls, bed of the pit and its rim, length 4.
    m = Mesh(27); [m.cyl(.7, .7, 1.0, (RED, CRE)[i % 2], at(-1.5 + i, 0, .25, ry=1.571), n=12) for i in range(4)]; m.build("borde_bolas")


reset(); piezas(); parajes(); export("parajes.glb")
