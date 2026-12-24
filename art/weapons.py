"""Weapons (3 kinds x 5 tiers), golem parts, bones, projectiles, forge props. Blade up = +Z here = +Y in Godot."""
import math, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from kit import *

IRON, RUST, STEEL, GOLD = rgb("8a8078"), rgb("8d5a3a"), rgb("c3ccd6"), rgb("e8b13c")
WOOD, LEATHER = rgb("7b5233"), rgb("5b3a2a")
ICE, ICE2 = rgb("58c8ff"), rgb("d8f6ff")
DARK, LAVA = rgb("2c2430"), rgb("ff7a1f")
STAR, STAR2, WHITE = rgb("7b5cff"), rgb("ffd8ff"), rgb("f4f0ff")


def grip(m, h=0.42, col=LEATHER, r=0.05):
    for i in range(5):
        m.cyl(r * 1.12, r, h / 5, col if i % 2 else mix(col, (0, 0, 0), 0.25), at(z=-h / 2 + h / 5 * (i + 0.5)), n=8)


def sword(t):
    m = Mesh(t)
    if t == 1:
        grip(m)
        m.box((0.36, 0.09, 0.08), RUST, at(z=0.24))
        m.rock(0.075, RUST, at(z=-0.26))
        m.blade([(.075, .075, .26), (.075, .07, .5), (.05, .072, .56), (.072, .072, .64), (.07, .05, .86), (.068, .066, .93), (.06, .06, 1.12), (.004, .02, 1.26)], .028, IRON, mix(IRON, RUST, .45))
    elif t == 2:
        grip(m)
        m.box((0.2, 0.12, 0.12), GOLD, at(z=0.25), bev=.03)
        for s in (-1, 1):
            m.box((0.2, 0.09, 0.08), GOLD, at(x=s * .17, z=.28, ry=-s * .35), bev=.025)
        m.rock(0.085, GOLD, at(z=-0.27), rough=0)
        m.rock(0.05, rgb("d8343c"), at(y=-.06, z=.25), slot="glow", rough=0)
        m.blade([(.095, .095, .3), (.08, .08, .55), (.08, .08, 1.1), (.09, .09, 1.2), (.003, .003, 1.44)], .034, STEEL, rgb("f2f6fb"))
        m.box((.035, .075, .62), GOLD, at(z=.66), bev=.012)
    elif t == 3:
        grip(m, col=rgb("27466b"))
        for s in (-1, 1):
            for i, (a, l) in enumerate(((1.15, .3), (.6, .22))):
                m.cyl(.055, .004, l, ICE, at(x=s * (.1 + .05 * (1 - i)), z=.29 + .06 * i, ry=s * a) @ at(z=l / 2), n=5, slot="glow")
        m.rock(.11, STEEL, at(z=.24)); m.rock(.08, ICE, at(z=-.28), slot="glow")
        m.blade([(.1, .1, .3), (.15, .1, .48), (.1, .13, .7), (.13, .1, .95), (.08, .11, 1.2), (.003, .01, 1.55)], .055, ICE, ICE2, slot="crystal", eslot="glow")
    elif t == 4:
        grip(m, col=rgb("3a1d1d"))
        for s in (-1, 1):
            m.cyl(.07, .01, .34, DARK, at(x=s * .1, z=.27, ry=s * 1.0) @ at(z=.17), n=5)
        m.rock(.13, DARK, at(z=.25)); m.rock(.07, LAVA, at(y=-.09, z=.25), slot="glow"); m.rock(.07, LAVA, at(y=.09, z=.25), slot="glow"); m.rock(.09, DARK, at(z=-.28))
        m.blade([(.13, .13, .32), (.11, .13, .6), (.15, .11, .85), (.12, .15, 1.15), (.17, .12, 1.35), (.003, .06, 1.68)], .05, DARK, LAVA, eslot="glow", flat=.72)
        for i in range(5):
            m.box((.045, .115, .1), LAVA, at(z=.52 + i * .19, ry=.5 * (-1) ** i), slot="glow", bev=.01)
    else:
        grip(m, col=rgb("3b2c78"))
        m.ring(.17, .028, GOLD, at(z=.34, rx=math.pi / 2), n=20)
        m.rock(.085, WHITE, at(z=.34), slot="glow", rough=0)
        for s in (-1, 1):
            m.blade([(.05, .05, 0), (.06, .04, .12), (.002, .002, .36)], .03, GOLD, WHITE, at(x=s * .15, z=.32, ry=s * 1.15))
        m.rock(.085, STAR, at(z=-.29), slot="glow")
        m.blade([(.09, .09, .5), (.14, .14, .68), (.1, .1, 1.0), (.12, .12, 1.38), (.002, .002, 1.95)], .05, STAR, STAR2, slot="crystal", eslot="glow")
        for i, (x, z, a) in enumerate(((.26, .8, .3), (-.25, 1.05, -.35), (.22, 1.32, .2))):
            m.blade([(.003, .003, -.12), (.045, .045, 0), (.003, .003, .17)], .025, STAR2, WHITE, at(x=x, z=z, ry=a), slot="glow")
    m.build(f"espada{t}", ao=.5, dist=.3)


def hammer(t):
    m = Mesh(20 + t)
    shaft = [WOOD, rgb("6b4a3a"), rgb("27466b"), rgb("3a1d1d"), rgb("3b2c78")][t - 1]
    m.cyl(.055, .05, 1.65, shaft, at(z=.55), n=8)
    for z in (-.2, 0, .2, .4):
        m.cyl(.068, .068, .07, mix(shaft, (0, 0, 0), .35), at(z=z), n=8)
    H = 1.35
    if t == 1:
        m.box((.62, .42, .42), rgb("84807c"), at(z=H), bev=.08); m.box((.1, .46, .46), RUST, at(z=H), bev=.02)
    elif t == 2:
        m.box((.5, .38, .38), STEEL, at(z=H), bev=.05)
        for s in (-1, 1):
            m.box((.18, .5, .5), rgb("dfe6ee"), at(x=s * .32, z=H), bev=.06); m.box((.05, .53, .53), GOLD, at(x=s * .2, z=H), bev=.015)
        m.cyl(.09, .02, .2, GOLD, at(z=H + .28), n=6)
    elif t == 3:
        m.box((.34, .36, .36), STEEL, at(z=H), bev=.05)
        for s in (-1, 1):
            for i, (y, z, l, r) in enumerate(((0, 0, .5, .2), (.13, .14, .34, .12), (-.14, .1, .36, .12), (.08, -.16, .32, .12), (-.1, -.14, .3, .11))):
                m.cyl(r, r * .35, l, ICE if i else ICE2, at(x=s * .14, y=y, z=H + z, ry=s * 1.571) @ at(z=l / 2), n=6, slot="crystal" if i == 0 else "glow")
    elif t == 4:
        m.rock(.3, LAVA, at(z=H, s=(1.35, .8, .8)), slot="glow", rough=.1)
        for i in range(14):
            a, s = i * 2.4, (-1) ** i
            m.rock(.17, DARK, at(x=s * (.12 + .3 * ((i * .37) % 1)), y=.24 * math.cos(a), z=H + .24 * math.sin(a), rx=a), seed=i, rough=.5)
        m.cyl(.12, .01, .3, DARK, at(z=H + .38), n=5)
    else:
        m.rock(.24, WHITE, at(z=H), slot="glow", rough=0, sub=2)
        for s in (-1, 1):
            m.cyl(.3, .22, .2, STAR, at(x=s * .4, z=H, ry=s * 1.571), n=8, slot="crystal"); m.cyl(.33, .33, .06, GOLD, at(x=s * .31, z=H, ry=1.571), n=8)
        m.ring(.4, .03, GOLD, at(z=H, rx=1.571), n=24); m.ring(.4, .03, GOLD, at(z=H, ry=.0), n=24)
        for i in range(6):
            a = i * math.pi / 3
            m.blade([(.003, .003, 0), (.04, .04, .08), (.003, .003, .2)], .025, STAR2, WHITE, at(y=.5 * math.cos(a), z=H + .5 * math.sin(a), rx=-a + math.pi / 2 + math.pi), slot="glow")
    m.build(f"martillo{t}", ao=.5, dist=.3)


def crossbow(t):
    # Points along -Y here (= +Z in glTF).
    m = Mesh(40 + t)
    body = [WOOD, rgb("6b4a3a"), rgb("35587f"), DARK, rgb("4a3a96")][t - 1]
    limb = [rgb("9a7048"), STEEL, ICE, rgb("4b3038"), STAR][t - 1]
    acc = [IRON, GOLD, ICE2, LAVA, WHITE][t - 1]
    ls = "solid" if t in (1, 2, 4) else "crystal"
    gs = "solid" if t < 3 else "glow"
    m.box((.13, 1.05, .13), body, at(y=-.35, z=.04), bev=.03)
    m.box((.1, .12, .3), body, at(y=.0, z=-.12, rx=-.3), bev=.03)
    m.box((.045, 1.0, .03), acc, at(y=-.38, z=.115), slot=gs, bev=.008)
    w = .4 + .06 * t
    for s in (-1, 1):
        for i in range(3):
            m.box((w / 3 * 1.12, .09 - .015 * i, .1 - .02 * i), limb, at(x=s * w * (i + .5) / 3, y=-.8 + .05 * i * i + .03, z=.06, rz=s * .16 * (i + .3)), slot=ls, bev=.02)
        a, b = V((s * w, -.58, .06)), V((0, -.18, .1))
        d = b - a
        m.box((d.length, .014, .014), rgb("f3ead8"), Matrix.Translation((a + b) / 2) @ Matrix.Rotation(math.atan2(d.y, d.x), 4, "Z"), bev=0)
        m.rock(.05, acc, at(x=s * w, y=-.58, z=.06), slot=gs)
    m.cyl(.03, .001, .3, acc, at(y=-.95, z=.13, rx=1.571), n=4, slot=gs)
    if t >= 2: m.box((.18, .08, .18), acc, at(y=-.74, z=.05), slot=gs, bev=.03)
    if t >= 4:
        for s in (-1, 1): m.cyl(.045, .004, .28, acc, at(x=s * .08, y=-.45, z=.16, ry=s * .7) @ at(z=.12), n=4, slot="glow")
    m.build(f"ballesta{t}", ao=.5, dist=.3)


def bones():
    B = rgb("efe6d2")
    m = Mesh(60); m.cyl(.035, .035, .34, B, n=6)
    for z in (-.17, .17):
        for x in (-.035, .035): m.rock(.05, B, at(x=x, z=z), rough=0)
    m.build("hueso", ao=.4, dist=.2)
    m = Mesh(61); m.rock(.2, B, at(s=(1, 1.05, .95)), sub=2, rough=.05); m.box((.2, .14, .12), B, at(y=-.1, z=-.17), bev=.03)
    for s in (-1, 1): m.rock(.055, rgb("241b2b"), at(x=s * .08, y=-.17, z=-.01), rough=0)
    m.build("calavera", ao=.4, dist=.2)
    m = Mesh(62); m.cyl(.0, .16, .22, rgb("2fb4ff"), at(z=-.11), n=6, slot="glow"); m.cyl(.16, 0, .3, rgb("86e0ff"), at(z=.15), n=6, slot="glow"); m.build("alma")
    m = Mesh(63); m.cyl(.02, .02, .7, rgb("fff2c8"), at(rx=1.571), n=5, slot="glow"); m.cyl(.0, .06, .18, WHITE, at(y=-.42, rx=1.571), n=4, slot="glow"); m.build("virote")
    m = Mesh(64)
    m.rock(.35, rgb("6b6270"), rough=.5, seed=3); m.build("cascote", ao=.3, dist=.3)
    m = Mesh(65)
    for k in (-1, 1):
        m.box((.13, .09, .24), rgb("ff4d5e"), at(x=k * .055, z=.0, ry=-k * .7), slot="glow", bev=.04)
    m.build("corazon")
    # Warrior shield / staffs held by skeletons.
    m = Mesh(66); grip(m, col=rgb("4a4038")); m.box((.32, .08, .07), rgb("6d6673"), at(z=.24)); m.blade([(.09, .08, .26), (.07, .09, .5), (.1, .07, .75), (.12, .05, 1.0), (.003, .05, 1.2)], .03, rgb("7f8893"), rgb("a9b4be")); m.build("hoja_esq", ao=.4, dist=.2)
    m = Mesh(67); m.cyl(.045, .05, 1.7, rgb("5a4334"), at(z=.35), n=6)
    for i in range(4): m.cyl(.04, .005, .34, rgb("6b4f3c"), at(z=1.15, rz=i * 1.571) @ at(x=.08, ry=.35) @ at(z=.14), n=4)
    m.rock(.13, rgb("7dff9a"), at(z=1.38), slot="glow"); m.build("baston", ao=.4, dist=.2)
    m = Mesh(68)
    grip(m, col=rgb("4a4038"), h=.5); m.cyl(.045, .045, .9, rgb("5a4334"), at(z=.5), n=6)
    for s in (-1, 1): m.blade([(.02, .02, 0), (.09, .06, .2), (.24, .2, .42)], .035, rgb("6d7580"), rgb("aeb8c2"), at(z=.85, ry=s * 1.571) @ at(z=.03))
    m.build("hacha_esq", ao=.4, dist=.2)


def golem(st=1):
    R, R2 = {1: (rgb("4a3f4d"), rgb("6a5a62")), 2: (rgb("7fa6dc"), rgb("f2f9ff")), 3: (rgb("4a3d74"), rgb("4fae86"))}[st]
    EYE = rgb({1: "ffe9a0", 2: "d8fbff", 3: "ffd0ff"}[st]); COR = rgb({1: "ffd27a", 2: "8ff0ff", 3: "ff9ae8"}[st])
    def chunk(name, size, seed, plates=16, core=.86, extra=None):
        m = Mesh(seed)
        rd = m.r
        m.rock(1, LAVA, at(s=tuple(x * core for x in size)), slot="lava", rough=.12, sub=2, seed=seed)
        # Plates cover the core and leave glowing cracks between them.
        for i in range(plates):
            z = 1 - 2 * (i + .5) / plates; a = i * 2.39996; q = math.sqrt(1 - z * z)
            n = V((q * math.cos(a), q * math.sin(a), z))
            p = V((n.x * size[0], n.y * size[1], n.z * size[2])) * .86
            k = (size[0] * size[1] * size[2]) ** (1 / 3) * 1.55 / math.sqrt(plates) * 2.0
            rot = V((0, 0, 1)).rotation_difference(n).to_matrix().to_4x4()
            m.box((k * rd.uniform(.82, 1.02), k * rd.uniform(.82, 1.02), k * .5), R, Matrix.Translation(p) @ rot @ Matrix.Rotation(rd.uniform(-.4, .4), 4, "Z"), bev=k * .13, taper=.8, top=R2, var=.09)
        if extra: extra(m)
        m.build(name, ao=.55, dist=.8, skip=("glow", "lava"))
    def core(m):
        m.rock(.42, COR, at(y=-1.02, z=.15), slot="glow", sub=2, rough=.15)
        for i in range(7):
            a = i * math.pi * 2 / 7
            m.box((.34, .3, .26), R, at(x=.52 * math.cos(a), y=-1.08, z=.15 + .52 * math.sin(a), ry=-a), bev=.06, top=R2)
        for s in (-1, 1):
            if st == 3:
                from world_bits import cap
                cap(m, at(x=s * 1.0, y=.35, z=1.0, ry=s * .5, rx=-.3), .62, ("d84a8c" if s > 0 else "2fb0a0")); cap(m, at(x=s * .35, y=.8, z=1.2, rx=-.6, ry=s * .2), .42, "7a5cff"); continue
            for i in range(3 if st == 1 else 5): m.cyl(.3 - (.06 if st == 1 else .035) * i, .02, 1.1 - .2 * i, R, at(x=s * (.5 + .45 * i), y=.75, z=.9 - .12 * i, rx=-.7, ry=s * (.15 + .3 * i)) @ at(z=.3), n=5, top=R2)
    def face(m):
        for s in (-1, 1):
            m.box((.26, .16, .11), EYE, at(x=s * .25, y=-.62, z=.08, ry=s * .35), slot="glow", bev=.02)
            if st == 1: m.cyl(.17, .02, .8, R, at(x=s * .5, z=.35, ry=s * .7) @ at(z=.3), n=5, top=R2)
            if st == 2:  # Ice antlers.
                m.cyl(.13, .07, 1.0, R2, at(x=s * .4, z=.4, ry=s * .8) @ at(z=.4), n=5)
                for q, (h, a) in enumerate(((.55, .1), (.85, .3), (.95, 1.3))): m.cyl(.08, .01, .7, R2, at(x=s * .4, z=.4, ry=s * .8) @ at(z=h, ry=s * (a - .9)) @ at(z=.3), n=5)
        if st == 3:
            from world_bits import cap
            cap(m, at(z=.55), .95, "d84a8c")
        for s in ():
            pass
        m.box((.9, .3, .2), R, at(y=-.58, z=.28, rx=.25), bev=.05, top=R2)
        m.box((.75, .35, .25), R, at(y=-.5, z=-.42), bev=.06, top=R2)
    chunk("torso", (1.45, 1.0, 1.25), 71, 22, .84, core)
    chunk("cabeza", (.66, .6, .55), 72, 14, .84, face)
    chunk("brazo", (.48, .48, .75), 73, 13)
    chunk("puno", (.8, .75, 1.0), 74, 16)
    chunk("muslo", (.52, .52, .62), 75, 12)
    chunk("pie", (.68, .82, .55), 76, 13)


def extras():
    G, G2 = rgb("f0b93a"), rgb("ffe08a")
    # Head pieces: origin = head bone, skull top at about z = 1.05.
    m = Mesh(80); m.cyl(.46, .5, .2, G, at(z=.98), n=12, bev=.02, top=G2)
    for i in range(8): a = i * math.pi / 4; m.cyl(.1, .01, .3, G, at(.45 * math.cos(a), .45 * math.sin(a), 1.2), n=4, top=G2); m.rock(.045, rgb(("ff4d5e", "4cc8ff")[i % 2]), at(.49 * math.cos(a), .49 * math.sin(a), 1.0), slot="glow")
    m.build("cab_corona", ao=.4, dist=.3)
    m = Mesh(81)
    for s in (-1, 1):
        p = at(x=s * .4, z=.85, ry=s * 1.1)
        for i in range(5): m.cyl(.15 - .025 * i, .13 - .025 * i, .2, rgb("e9dcc0") if i % 2 else rgb("cdbb96"), p @ at(z=.09), n=7); p = p @ at(z=.17, ry=-s * .33)
        m.cyl(.03, .002, .16, rgb("fff6e0"), p @ at(z=.06), n=6)
    m.cyl(.53, .53, .14, rgb("6b4a35"), at(z=.8), n=14, bev=.02); m.build("cab_cuernos", ao=.4, dist=.3)
    m = Mesh(82); m.ring(.4, .055, rgb("ffe27a"), at(z=1.45, rx=.12), slot="glow", n=24); m.build("cab_halo")
    m = Mesh(83); from world_bits import cap; cap(m, at(z=.78), .52, "e8504a", spots="fff4ea"); m.build("cab_seta", ao=.4, dist=.4)
    m = Mesh(84); W = rgb("ffffff"); C = rgb("e0343f")  # Santa hat.
    m.ring(.47, .12, W, at(z=.82), n=16); p = at(z=.86)
    for i in range(6): m.cyl(.48 - .075 * i, .405 - .075 * i, .2, C, p @ at(z=.1), n=12, top=rgb("ff6b6b")); p = p @ at(z=.17, ry=.14 + .1 * i)
    m.rock(.14, W, p @ at(z=.05), rough=.1); m.build("cab_navidad", ao=.4, dist=.3)
    m = Mesh(85); m.cyl(.62, .62, .06, rgb("2b2438"), at(z=.86), n=16); m.cyl(.42, .46, .62, rgb("2b2438"), at(z=1.18), n=14, bev=.03, top=rgb("4a3f60")); m.cyl(.45, .455, .12, rgb("c33a6a"), at(z=.96), n=14); m.build("cab_chistera", ao=.4, dist=.3)
    # Back pieces: origin = chest bone, back towards +Y here.
    def wing(name, cols, slot="solid", n=7, L=1.25):
        m = Mesh(86)
        for s in (-1, 1):
            for i in range(n):
                a = 1.25 - i * .27; l = L * (1 - .07 * i); m.blade([(.02, .02, 0), (.11, .11, l * .35), (.1, .1, l * .75), (.01, .01, l)], .03, cols[0], cols[1], at(x=s * .1, y=.32 + .02 * i, z=.22, rx=-.18) @ at(rz=s * .3) @ at(ry=s * (1.571 - a)), slot=slot, eslot=slot)
        m.build(name)
    wing("esp_alas", (rgb("eef3fb"), rgb("ffffff"))); wing("esp_fuego", (rgb("ff6a1c"), rgb("ffd27a")), "glow", 6, 1.35); wing("esp_hielo", (ICE, ICE2), "crystal", 5, 1.45)
    m = Mesh(87); m.box((.62, .34, .66), rgb("8a5a3c"), at(y=.45, z=.02), bev=.1, top=rgb("b07a50")); m.box((.64, .38, .2), rgb("6b432c"), at(y=.45, z=.28), bev=.06); m.cyl(.13, .13, .78, rgb("4f8fc0"), at(y=.45, z=.47, ry=1.571), n=10, bev=.03); m.box((.12, .05, .14), G, at(y=.65, z=.16), bev=.01); m.build("esp_mochila", ao=.5, dist=.3)
    # Pickups.
    m = Mesh(90); B = rgb("fff2d8"); m.rock(.42, B, at(z=.1, s=(1, 1.02, .95)), sub=2, rough=.05); m.box((.42, .3, .26), B, at(y=-.2, z=-.26), bev=.05)
    for s in (-1, 1): m.rock(.125, rgb("ff3b4e"), at(x=s * .17, y=-.36, z=.06), slot="glow", rough=0)
    m.box((.06, .06, .12), rgb("ff3b4e"), at(y=-.4, z=-.1), slot="glow", bev=.01); m.build("bono_calavera", ao=.4, dist=.3)
    m = Mesh(91)
    for k, x in ((0, -.22), (1, .26)):
        c = (rgb("4cc8ff"), rgb("8fe4ff"))[k]; sc = (.8, 1.15)[k]; m.cyl(0, .2 * sc, .28 * sc, c, at(x=x, z=-.14 * sc), n=6, slot="glow"); m.cyl(.2 * sc, 0, .4 * sc, mix(c, (1, 1, 1), .3), at(x=x, z=.2 * sc), n=6, slot="glow")
    m.build("bono_doble")
    m = Mesh(92); m.cyl(.44, .44, .12, rgb("3f8fe0"), at(rx=1.571, s=(1, 1, 1)), n=8, bev=.03); m.cyl(.34, .34, .18, rgb("8fd0ff"), at(rx=1.571), n=8, bev=.03, slot="glow"); m.box((.1, .24, .42), rgb("ffffff"), slot="glow", bev=.02); m.box((.42, .24, .1), rgb("ffffff"), slot="glow", bev=.02); m.build("bono_escudo")
    m = Mesh(93); Y = rgb("ffd23a")
    for pts in ([(-.05, .5), (-.28, -.04), (.02, -.04)], [(-.05, .5), (.02, -.04), (.2, .5)], [(.05, -.5), (.3, .08), (-.02, .08)], [(-.02, .08), (-.12, .02), (.05, -.5)]):
        a = [V((x, -.08, z)) for x, z in pts]; b = [V((x, .08, z)) for x, z in pts]; m.face(a, Y, "glow"); m.face(b, Y, "glow"); m.face(a[::-1], Y, "glow"); m.face(b[::-1], Y, "glow")
        for i in range(3): j = (i + 1) % 3; q = [a[i], a[j], b[j], b[i]]; m.face(q, G, "glow"); m.face(q[::-1], G, "glow")
    m.build("bono_furia")
    m = Mesh(94)
    for i in range(6): h = (2.6 if i == 0 else 1.3 + .2 * i); a = i * 1.26; m.cyl(.42 if i == 0 else .28, .02, h, rgb("8fd8ff"), at(rz=a) @ at(x=.42 * (i > 0), ry=.38 * (i > 0)) @ at(z=h / 2), n=6, slot="crystal", top=(1, 1, 1))
    m.build("pua")
    m = Mesh(95)
    for i in range(16): a = i * math.tau / 16; m.box((.62, .5, .74), rgb("8d86a0"), at(1.75 * math.cos(a), 0, 1.75 * math.sin(a), ry=-a), bev=.07, top=rgb("cfc8dc")); m.box((.2, .54, .2), rgb("8ff0ff"), at(1.75 * math.cos(a), 0, 1.75 * math.sin(a), ry=-a), slot="glow", bev=.03)
    m.build("portal", ao=.4, dist=.5)


A = sys.argv[1:] or ["armas", "golem"]
if "armas" in A:
    reset(); [sword(t) for t in range(1, 6)]; [hammer(t) for t in range(1, 6)]; [crossbow(t) for t in range(1, 6)]; bones(); extras(); export("armas.glb")
if "golem" in A:
    for st in (1, 2, 3): reset(); golem(st); export("golem.glb" if st == 1 else f"golem{st}.glb")
