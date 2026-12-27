"""Secret rooms: python art/secretas.py  -> models/secretas.glb  Floors, doorway, game pieces and the hats you can only win there."""
import sys
from pathlib import Path
_a2 = sys.argv; sys.argv = ["x", "nada_"]
exec(compile((Path(__file__).parent / "mar.py").read_text(encoding="utf-8").rsplit('\n\nTHEME = "mar"', 1)[0], str(Path(__file__).parent / "mar.py"), "exec")); sys.argv = _a2
PAL = [("8fc8ff", "ffffff", "ffd86a", "ffe89a"), ("4a4468", "8a80b8", "c8343f", "ffb84a"), ("3a2458", "ff5ab8", "5ae8ff", "ff9ae0"), ("6a4a35", "b07a48", "ffb84a", "ffd27a"), ("a8743f", "efd19a", "2fb8b0", "7dffe0"), ("2a5a78", "9ce0e8", "ff7a9a", "8ff8ff")]


def suelo(k, a, b, c, gl):
    A, B_, C, G = rgb(a), rgb(b), rgb(c), rgb(gl); m = Mesh(k); m.cyl(11.6, 10.4, 1.4, mix(A, INK, .35), at(z=-.76), n=40, bev=.15); m.cyl(9.0, 2.0, 3.2, mix(A, INK, .5), at(z=-3.0) @ at(rx=math.pi), n=24); m.rock(1.6, G, at(z=-5.2), slot="glow", rough=.15, sub=2)
    for i in range(1, 11):
        r0 = i * 1.04; n = max(6, int(TAU * r0 / 1.5))
        for j in range(n): t = (j + .5 * (i % 2)) * TAU / n; m.box((.98, TAU * r0 / n * .94, .14), C if i in (5, 10) else mix(A, B_, m.r.random()), at(r0 * math.cos(t), r0 * math.sin(t), -.07, rz=t), bev=.03, var=.07)
    m.cyl(.5, .5, .14, C, at(z=-.07), n=8)
    for i in range(12): t = i * TAU / 12; x, y = 11.1 * math.cos(t), 11.1 * math.sin(t); m.cyl(.3, .22, 1.7, B_, at(x, y, .75), n=9, bev=.04); m.rock(.32, G, at(x, y, 1.9), slot="glow", rough=0, sub=2); u = (i + .5) * TAU / 12; m.box((.24, 5.4, .2), C, at(10.75 * math.cos(u), 10.75 * math.sin(u), .9, rz=u), bev=.04)
    m.build(f"sala{k}", ao=.35, dist=1.2)


reset()
for k, p in enumerate(PAL): suelo(k + 1, *p)
m = Mesh(20)  # doorway found behind the wall
for i in range(13): t = math.pi * i / 12; m.rock(.62, mix(R1, R2, m.r.random()), at(1.75 * math.cos(t), 0, .3 + 2.6 * math.sin(t)), rough=.3, seed=i, top=R2)
m.box((4.2, 1.3, .2), R1, at(z=.0), bev=.06, top=R2); m.build("puerta_secreta", ao=.4, dist=.6)
m = Mesh(21); m.box((2.3, 2.3, .22), W, at(z=.11), bev=.06); m.box((1.7, 1.7, .06), (.8, .8, .8), at(z=.23), bev=.02); m.build("losa_luz")
m = Mesh(22); m.cyl(1.0, 1.1, .3, WD, at(z=.12), n=16, bev=.05, top=WD2); m.cyl(.82, .82, .06, INK, at(z=.27), n=16); m.build("hoyo")
# Hats. Head centre at z=.4, face to -Y.
m = Mesh(30); [m.rock(q, W, at(x, y, z), rough=.12, sub=2, seed=i, top=W) for i, (x, y, z, q) in enumerate(((0, .05, 1.05, .5), (.42, 0, .95, .36), (-.42, .05, .97, .38), (.15, -.25, .98, .32), (-.15, .3, .98, .34)))]; [m.cyl(.035, .012, .2, rgb("6ac8ff"), at(-.35 + .23 * i, -.42 + .08 * (i % 2), .62 - .1 * (i % 2)), n=5, slot="glow") for i in range(4)]; m.rock(.17, rgb("ffd84a"), at(.38, -.2, 1.34), slot="glow", rough=0, sub=2); m.build("cab_nube", ao=.2)
m = Mesh(31); m.cyl(.74, .6, .95, IR2, at(z=.62), n=16, bev=.05, top=W); m.ring(.73, .05, IR, at(z=.18), n=18); m.box((.78, .1, .13), INK, at(y=-.68, z=.5), bev=.02); [m.rock(.05, IR, at(.7 * math.cos(a), .7 * math.sin(a), .95), rough=0) for a in [i * TAU / 8 for i in range(8)]]; m.ring(.5, .035, IR, at(z=1.08, rx=1.1, y=.1), n=16); m.build("cab_cubo", ao=.3, dist=.3)
m = Mesh(32); Y = rgb("ffd02e"); m.rock(.42, Y, at(y=.05, z=1.05, s=(1, 1.25, .75)), rough=.02, sub=2, top=rgb("ffe880")); m.rock(.27, Y, at(y=-.32, z=1.42), rough=.01, sub=2, top=rgb("ffe880")); m.box((.24, .26, .08), rgb("ff7a2e"), at(y=-.62, z=1.4), bev=.03); [m.rock(.05, INK, at(s * .13, -.53, 1.5), rough=0) for s in (-1, 1)]; m.box((.46, .1, .14), INK, at(y=-.54, z=1.5), bev=.03); m.ring(.55, .07, rgb("ff5ab8"), at(z=.8), n=20); m.build("cab_pato", ao=.3, dist=.3)
m = Mesh(33); m.rock(.68, rgb("ffb82e"), at(z=.62, s=(1.02, 1.05, .78)), rough=0, sub=2, top=rgb("ffe08a")); m.cyl(.82, .78, .08, rgb("ffb82e"), at(z=.58, y=-.05), n=18); m.box((.2, 1.3, .1), RED, at(z=1.14), bev=.03); m.cyl(.2, .2, .18, IR2, at(y=-.66, z=.86, rx=1.4), n=12); m.rock(.18, rgb("fff6c0"), at(y=-.76, z=.88), slot="glow", rough=0, sub=2); m.build("cab_minero", ao=.3, dist=.3)
m = Mesh(34); [m.box((1.42 - .05 * max(0, i - 3) ** 1.5, 1.0, .15), LA if i % 2 else GOLD, at(0, .24, .2 + .15 * i), slot="solid" if i % 2 else "metal", bev=.04) for i in range(7)]; [m.box((.32, .3, .15), LA if i % 2 else GOLD, at(s * .62, -.32, .16 - .15 * i), slot="solid" if i % 2 else "metal", bev=.03) for s in (-1, 1) for i in range(4)]; m.box((1.24, .14, .18), GOLD, at(y=-.52, z=.84), slot="metal", bev=.04); m.cyl(.06, .03, .34, rgb("3f9a6a"), at(y=-.62, z=1.02), n=6); m.rock(.1, rgb("8ae0a0"), at(y=-.68, z=1.2), rough=0); m.build("cab_faraon", ao=.3, dist=.3)
LT, LT2 = rgb("b8863a"), rgb("e8c070"); m = Mesh(35); m.rock(.78, LT, at(z=.45, y=.06), slot="metal", rough=0, sub=2, top=LT2); m.cyl(.44, .44, .2, LT2, at(y=-.66, z=.45, rx=1.571), slot="metal", n=18, bev=.04); m.cyl(.35, .35, .1, rgb("a8f0ff"), at(y=-.74, z=.45, rx=1.571), slot="crystal", n=18); [m.box((.05, .06, .7), LT2, at(q, -.82, .45), slot="metal", bev=0) for q in (-.13, .13)]; [m.cyl(.2, .2, .14, rgb("a8f0ff"), at(q * .76, .05, .5, ry=1.571), slot="crystal", n=12) for q in (-1, 1)]; m.cyl(.72, .8, .16, LT, at(z=-.12, y=.05), slot="metal", n=18, bev=.03); m.cyl(.13, .18, .2, LT2, at(z=1.24, y=.06), slot="metal", n=9); m.build("cab_buzo", ao=.3, dist=.3)
export("secretas.glb")
