"""Firearms: the minigun pickup and the five flamethrowers. python art/fuego.py. Everything points along -Y (= +Z in the game)."""
import sys
from kit import *
STEEL, DARK, GOLD, GOLD2, INK = rgb("8f9bb0"), rgb("3a3f55"), rgb("f0b93a"), rgb("ffe08a"), rgb("231f33")
LEATHER, RED, ICE, ICE2, LAVA, VIO = rgb("6b4632"), rgb("d8433f"), rgb("7fd4ff"), rgb("d8f6ff"), rgb("ff7a24"), rgb("a97bff")


def barrels():
    """Six barrels round the axis, so the game can spin them. Origin on the axis."""
    m = Mesh(3)
    for i in range(6):
        a = i * math.tau / 6; x, z = .1 * math.cos(a), .1 * math.sin(a); m.cyl(.036, .036, 1.0, STEEL, at(x, -.5, z, rx=1.571), n=8, top=rgb("cfd8e8")); m.cyl(.045, .045, .1, INK, at(x, -.99, z, rx=1.571), n=8)
    for y in (-.18, -.6, -.88): m.cyl(.165, .165, .06, GOLD, at(y=y, rx=1.571), n=14, bev=.012, top=GOLD2)
    m.cyl(.04, .04, .95, DARK, at(y=-.45, rx=1.571), n=6); m.build("mini_canon", ao=.4, dist=.2)


def minigun():
    m = Mesh(4); m.cyl(.19, .17, .42, RED, at(y=.2, rx=1.571), n=12, bev=.03, top=rgb("ff7a6a")); m.cyl(.2, .2, .08, GOLD, at(y=.0, rx=1.571), n=14, bev=.015, top=GOLD2); m.cyl(.13, .09, .14, DARK, at(y=.47, rx=1.571), n=10, bev=.02)
    m.box((.09, .3, .08), DARK, at(y=.2, z=.24), bev=.02); [m.box((.07, .07, .12), DARK, at(y=.2 + s * .12, z=.18), bev=.015) for s in (-1, 1)]; m.box((.08, .1, .28), LEATHER, at(y=.3, z=-.24, rx=-.25), bev=.025)
    m.cyl(.17, .17, .2, DARK, at(x=.25, y=.16, z=-.1, ry=1.571), n=12, bev=.03, top=rgb("5a617c")); [m.box((.03, .05, .13), GOLD, at(x=.19 - .025 * i, y=.02 + .05 * i, z=.03 + .02 * i, rz=.3), slot="glow", bev=.008) for i in range(4)]
    m.build("mini_cuerpo", ao=.45, dist=.3)


def flamer(t):
    body = [rgb("7a8090"), RED, rgb("3f6f9a"), rgb("3a2a34"), rgb("41308a")][t - 1]; acc = [STEEL, GOLD, ICE2, LAVA, rgb("ffffff")][t - 1]; tank = [rgb("b0703a"), GOLD, ICE, rgb("5a2f30"), VIO][t - 1]; g = "solid" if t < 3 else "glow"; fl = [rgb("ff9a3a"), rgb("ffb84a"), ICE, LAVA, VIO][t - 1]
    m = Mesh(60 + t); m.cyl(.075, .085, .62, body, at(y=-.25, rx=1.571), n=9, bev=.015, top=mix(body, (1, 1, 1), .25)); m.box((.13, .34, .15), body, at(y=.1, z=.0), bev=.035); m.box((.09, .1, .27), LEATHER, at(y=.12, z=-.19, rx=-.28), bev=.025); m.box((.07, .09, .17), LEATHER, at(y=-.28, z=-.14), bev=.02)
    # Nozzle: a flared mouth with the pilot flame under it.
    m.cyl(.085, .15 + .012 * t, .2, acc, at(y=-.64, rx=1.571), n=10, bev=.012, slot="solid"); m.cyl(.11 + .01 * t, .11 + .01 * t, .03, fl, at(y=-.735, rx=1.571), n=10, slot="glow"); m.cyl(.018, .018, .3, DARK, at(y=-.58, z=-.14, rx=1.571), n=5); m.cyl(.03, .003, .11, fl, at(y=-.74, z=-.12), n=5, slot="glow")
    for s in ((-1, 1) if t >= 2 else (0,)):
        x = s * .1; m.cyl(.085, .085, .36, tank, at(x, .1, .17, rx=1.571), n=10, bev=.03, top=mix(tank, (1, 1, 1), .3)); m.cyl(.09, .09, .04, acc, at(x, .02, .17, rx=1.571), n=10, slot=g); m.cyl(.03, .03, .08, DARK, at(x, -.11, .17, rx=1.571), n=6)
    m.box((.03, .26, .03), acc, at(y=-.2, z=.11), slot=g, bev=.006)
    if t >= 3: [m.cyl(.035, .003, .2 + .03 * t, acc, at(x=s * .1, y=-.36 - .1 * i, z=.03, ry=s * 1.1) @ at(z=.1), n=4, slot=g) for s in (-1, 1) for i in range(2)]
    if t >= 4: [m.cyl(.045, .004, .26, acc, at(x=s * .09, y=-.6, z=.1, rx=-.5, ry=s * .5) @ at(z=.12), n=4, slot="glow") for s in (-1, 1)]; m.box((.1, .16, .06), body, at(y=-.6, z=-.2, rx=.2), bev=.02)
    if t == 5: m.ring(.2, .018, acc, at(y=-.45, rx=1.571), slot="glow", n=18); [m.rock(.035, VIO, at(.2 * math.cos(a), -.45, .2 * math.sin(a)), slot="glow") for a in (0, 1.571, 3.142, 4.712)]
    m.build(f"lanzallamas{t}", ao=.45, dist=.25)


def pickup():
    """Small minigun standing on its stock, muzzle up."""
    m = Mesh(9); F = at(ry=.5) @ at(rx=-1.571, s=.62)
    for i in range(6): a = i * math.tau / 6; m.cyl(.045, .045, .8, rgb("ffd23a"), F @ at(.11 * math.cos(a), -.5, .11 * math.sin(a), rx=1.571), n=7, slot="glow")
    [m.cyl(.18, .18, .08, STEEL, F @ at(y=y, rx=1.571), n=12, bev=.015) for y in (-.25, -.75)]; m.cyl(.21, .18, .45, RED, F @ at(y=.15, rx=1.571), n=12, bev=.03, top=rgb("ff8a7a")); m.box((.1, .12, .3), DARK, F @ at(y=.22, z=-.24), bev=.03); m.build("bono_minigun")


reset(); barrels(); minigun(); [flamer(t) for t in range(1, 6)]; pickup(); export("fuego.glb")
