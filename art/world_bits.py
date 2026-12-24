"""Small shared shapes."""
from kit import *


def cap(m, T, s, col, spots="7dffe0"):
    c = rgb(col)
    for r1, r2, h, z0 in ((1.0, 1.12, .2, .0), (1.12, .86, .34, .26), (.86, .3, .34, .59)): m.cyl(r1 * s, r2 * s, h * s, c, T @ at(z=z0 * s), n=12, top=mix(c, (1, 1, 1), .3))
    for i in range(6): a = i * 2.4; q = .3 + .5 * ((i * .37) % 1); m.rock(.13 * s, rgb(spots), T @ at(q * s * math.cos(a), q * s * math.sin(a), (.76 - .38 * q * q) * s, s=(1, 1, .5)), slot="glow", rough=.1)
