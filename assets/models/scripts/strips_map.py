"""The strips of the road and of the village, and how they are painted. `hall.py` explains strips.

The road has one sheet for everything that stands along it by the hundred: `road`. The village has `village`. Import this
before anything asks `STRIPS` for one of them.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import hall
from farm_paint import brick, chance, grain, iron, lying, shade, snow, split, stone, white
from hall import STRIPS, Strip
from textures import mix, rgb, smooth

STRIPS.update({
    # One stud along a strip for branches is one branch. Its tip is at the lower edge.
    "spruce": Strip("road", 170, 4.0, 8.0), "spruce_white": Strip("road", 130, 4.0, 8.0), "under": Strip("road", 20, 2.0, 8.0),
    "bark": Strip("road", 40, 2.0, 12.0), "birch": Strip("road", 70, 3.0, 24.0), "twig": Strip("road", 20, 1.0, 8.0),
    "leaves": Strip("road", 90, 4.0, 16.0, True), "drift": Strip("road", 60, 4.0, 16.0, True),
    # From the foot at the road (lower edge) over the top to the foot in the forest
    "bank": Strip("road", 170, 8.0, 23.0),
    "orange": Strip("road", 24, 1.0, 8.0), "band": Strip("road", 16, 1.0, 8.0),
    "wood": Strip("road", 40, 0.6, 12.0), "zinc": Strip("road", 30, 1.0, 8.0),
    "siding": Strip("village", 200, 5.0, 20.0, True), "battens": Strip("village", 170, 5.0, 20.0, True),
    "shingles": Strip("village", 170, 5.0, 20.0, True), "v_trim": Strip("village", 40, 0.6, 12.0),
    "v_brick": Strip("village", 70, 2.4, 10.0, True), "v_stone": Strip("village", 56, 1.2, 20.0, True),
    "v_snow": Strip("village", 40, 5.0, 20.0, True), "v_iron": Strip("village", 24, 0.6, 8.0), "v_wood": Strip("village", 50, 0.9, 12.0, True),
    "v_dark": Strip("village", 14, 2.5, 20.0),
})
hall.lay_out()


def branch(f):
    """Where a pixel lies on its branch: how far from the stem (0 to 0.5), and from the tip (0) to the trunk (1)."""
    number, left, right = split(f.u, 1.0)
    return number, np.abs(left - 0.5), f.v / f.strip.high, left > 0.5


def spruce(f, seed=300):
    number, side, up, is_right = branch(f)
    # Twigs grow from the stem toward the tip, and the needles from the twigs.
    along = up + side * 0.62
    twig, low, _ = split(along + 0.02 * (f.spots(0.12, 0.3, seed + 7) - 0.5), 0.058)
    middle = np.abs(low / 0.058 - 0.5) * 2
    name = twig + 40 * number + 1000 * is_right
    tone = (0.72 + 0.5 * chance(name, 1, seed)) * (1.14 - 0.42 * middle)
    tone *= 0.86 + 0.28 * chance(np.floor(along * 150), np.floor(side * 9) + 10 * number, seed + 1)
    colour = shade(mix(rgb("#35523F"), rgb("#4C6B48"), 0.6 * smooth(0.55, 0.0, up) + 0.4 * chance(name, 2, seed)), tone)
    colour = mix(colour, rgb("#54402F"), 0.6 * smooth(0.028, 0.010, side) * smooth(0.10, 0.3, up))
    # Deep between two branches and under the next row of them it is dark.
    colour = shade(colour, (0.42 + 0.58 * smooth(0.50, 0.33, side + 0.10 * (chance(name, 3, seed) - 0.5))) * (0.50 + 0.50 * smooth(1.0, 0.62, up)))
    return shade(colour, 0.88 + 0.24 * chance(number, 5, seed))


def spruce_white(f):
    """A branch with its snow, for the trees far away."""
    number, side, up, _ = branch(f)
    lies = 1.1 * (up - 0.36 + 0.34 * side) + 0.34 * (f.clouds(0.45, 0.5, 320) - 0.5)
    colour = mix(spruce(f), rgb("#9DB2BB"), 0.25)
    cap = shade(mix(rgb("#D3DFE9"), rgb("#EFF4F8"), smooth(0.05, 0.25, lies) * smooth(1.05, 0.7, up)), 0.94 + 0.10 * f.clouds(0.8, 0.8, 322))
    return mix(colour, cap, smooth(0.03, 0.09, lies))


def under(f):
    _, side, up, _ = branch(f)
    return shade(mix(rgb("#2B3A30"), rgb("#3A2F27"), smooth(0.5, 0.9, up)), (0.75 + 0.5 * f.spots(0.12, 0.5, 330)) * (0.6 + 0.4 * smooth(0.5, 0.3, side)))


def bark(f):
    k = f.clouds(1.2, 0.22, 340)
    return shade(mix(rgb("#4A382C"), rgb("#7A6250"), smooth(0.35, 0.7, k)), 0.75 + 0.5 * f.spots(0.35, 0.12, 342))


def birch(f):
    """Along the strip is up the trunk. Dark marks lie across it, and the oldest bark at the foot is black."""
    colour = shade(rgb("#E4E0D6"), 0.86 + 0.18 * f.clouds(1.4, 1.1, 350))
    colour = mix(colour, rgb("#BFB2A2"), 0.5 * smooth(0.55, 0.8, f.clouds(0.8, 1.6, 352)))
    marks = f.spots(0.20, 1.0, 354) * (0.6 + 0.4 * f.spots(1.6, 1.5, 355))
    colour = mix(colour, rgb("#38322E"), 0.9 * smooth(0.60, 0.68, marks))
    colour = mix(colour, rgb("#38322E"), 0.8 * smooth(0.79, 0.84, f.spots(0.9, 0.9, 357)))
    return mix(colour, rgb("#4A413A"), 0.8 * smooth(2.6, 0.4, f.u + 2.2 * f.clouds(0.5, 0.7, 358)))


def twig(f):
    return shade(rgb("#6B5049"), 0.75 + 0.5 * f.spots(0.6, 0.3, 360))


def leaves(f, seed=370):
    colour = np.broadcast_to(rgb("#4F7A35"), (len(f.u), 3)).copy() * (0.65 + 0.5 * f.clouds(1.6, 1.3, seed))[:, None]
    # Three layers of single leaves
    for layer, (wide, high) in enumerate(((0.42, 0.40), (0.36, 0.33), (0.32, 0.29))):
        nu, nv = round(f.strip.long / wide), round(f.strip.high / high)
        a, b = f.u / f.strip.long * nu, f.v / f.strip.high * nv + 0.0
        ka, kb = np.floor(a), np.floor(b)
        x, y = a - ka - 0.35 - 0.3 * chance(ka % nu, kb % nv, seed + 3 * layer + 5), b - kb - 0.35 - 0.3 * chance(ka % nu, kb % nv, seed + 3 * layer + 6)
        turn = 6.3 * chance(ka % nu, kb % nv, seed + 3 * layer + 7)
        p, q = x * np.cos(turn) + y * np.sin(turn), -x * np.sin(turn) + y * np.cos(turn)
        tone = (0.85 + 0.45 * chance(ka % nu, kb % nv, seed + 40 + layer)) * (1 + 0.5 * p)
        colour = mix(colour, shade(rgb("#83A94A"), tone), smooth(1.0, 0.86, np.hypot(p / 0.38, q / 0.24)))
    return colour


def bank(f):
    """Ploughed snow. Grit and brown slush lie on the side of the road."""
    up = f.v / f.strip.high
    lumps = f.clouds(1.5, 1.1, 380)
    colour = mix(rgb("#D9E4EE"), rgb("#F4F7FA"), smooth(0.30, 0.62, lumps))
    colour = shade(colour, 0.97 + 0.05 * f.spots(0.12, 0.12, 384))
    dirt = smooth(0.46, 0.06, up + 0.30 * (f.clouds(1.1, 0.8, 386) - 0.5))
    colour = mix(colour, rgb("#A79E93"), 0.62 * dirt * smooth(0.25, 0.6, f.clouds(0.6, 0.4, 388) + 0.25 * dirt))
    return mix(colour, rgb("#5F564D"), 0.75 * dirt * smooth(0.80, 0.90, f.spots(0.10, 0.10, 390)))


def orange(f):
    return mix(shade(rgb("#D2522A"), 0.90 + 0.15 * f.clouds(1.0, 0.4, 400)), rgb("#8E7F72"), 0.5 * smooth(0.62, 0.8, f.clouds(0.7, 0.3, 402)))


def wood(f, base="#7A6452", seed=410):
    colour = shade(rgb(base), grain(f, "u", seed) * (0.84 + 0.3 * f.clouds(2.4, f.strip.high, seed + 2)))
    edge = np.minimum(f.v, f.strip.high - f.v)
    return shade(colour, 0.78 + 0.22 * smooth(0.0, 0.05, edge))


def zinc(f):
    colour = shade(rgb("#A9AEB2"), 0.88 + 0.2 * f.clouds(0.7, 0.5, 420))
    return mix(colour, rgb("#7C6A5C"), 0.35 * smooth(0.6, 0.85, f.clouds(1.2, 0.6, 422)))


# ---------- the village ----------


def tinted(tone, *over):
    """Lets the colour of the part show, darker or lighter by `tone`. `over` has (colour, how much of it) on top."""
    light, dark = np.clip(tone - 1, 0, 1), np.clip(1 - tone, 0, 1)
    colour, cover = np.where(light[:, None] > 0, 1.0, 0.0), np.maximum(light * 1.6, dark)
    for code, k in over:
        code = np.broadcast_to(code, (len(tone), 3))
        both = k + cover * (1 - k)
        colour = (code * k[:, None] + colour * (cover * (1 - k))[:, None]) / np.maximum(both, 1e-6)[:, None]
        cover = both
    return np.column_stack([colour, np.clip(cover, 0, 1)])


def siding(f):
    """Lying boards in the colour of the house."""
    row, low, top = split(f.v, 5.0 / 8)
    piece, left, right = split((f.u + chance(row % 8, 1, 500) * 10) % 20.0, 10.0)
    end = np.minimum(left, right)
    tone = (0.93 + 0.12 * chance(row % 8, piece, 501)) * (0.90 + 0.12 * grain(f, "u", 502)) * (0.95 + 0.08 * f.clouds(3.0, 2.0, 504))
    tone = tone * (1 - 0.55 * smooth(0.10, 0.0, top)) * (1 + 0.16 * smooth(0.06, 0.0, low)) * (1 - 0.45 * smooth(0.03, 0.01, end))
    gone = f.clouds(1.6, 0.3, 506) + 0.12 * smooth(0.16, 0.0, low)
    return tinted(tone, (shade(rgb("#96897A"), grain(f, "u", 508)), 0.55 * smooth(0.72, 0.86, gone)))


def battens(f):
    """Upright boards with narrow ones over the joints, in the colour of the house."""
    number, left, right = split(f.u, 20 / 20)
    near = np.minimum(left, right)
    tone = (0.93 + 0.12 * chance(number % 20, 0, 520)) * (0.90 + 0.12 * grain(f, "v", 522)) * (0.95 + 0.08 * f.clouds(3.0, 2.0, 524))
    tone = tone * np.where(near < 0.13, 1.06, 1 - 0.5 * smooth(0.24, 0.13, near))
    gone = f.clouds(0.4, 1.8, 526)
    return tinted(tone, (shade(rgb("#96897A"), grain(f, "v", 528)), 0.55 * smooth(0.72, 0.86, gone)))


def shingles(f):
    """Dark plates of slate, one row over the other."""
    row, low, top = split(f.v, 1.0)
    number, left, right = split((f.u + 0.5 * (row % 2)) % 20.0, 20.0 / 20)
    colour = shade(mix(rgb("#4E4B50"), rgb("#625C5E"), chance(number, row % 5, 540)), 0.80 + 0.28 * f.clouds(0.9, 0.7, 541))
    colour = shade(colour, (1 - 0.55 * smooth(0.16, 0.0, top)) * (1 + 0.22 * smooth(0.10, 0.02, low)) * (1 - 0.5 * smooth(0.05, 0.015, np.minimum(left, right))))
    return mix(colour, rgb("#666A52"), 0.30 * smooth(0.60, 0.85, f.clouds(1.8, 1.2, 544)))


RULES = {
    "spruce": spruce, "spruce_white": spruce_white, "under": under, "bark": bark, "birch": birch, "twig": twig, "leaves": leaves,
    "drift": snow, "bank": bank, "orange": orange, "band": lambda f: shade(rgb("#F2EBCB"), 0.95 + 0.05 * f.spots(0.3, 0.3, 405)),
    "wood": wood, "zinc": zinc, "siding": siding, "battens": battens, "shingles": shingles,
    "v_trim": lambda f: white(f, "#EFEAE0", 0.0, 560), "v_brick": brick, "v_stone": stone, "v_snow": snow, "v_iron": iron,
    "v_wood": lambda f: wood(f, "#7B5B41", 570), "v_dark": lambda f: shade(rgb("#2B343A"), 0.8 + 0.4 * f.spots(3.0, 1.0, 580)),
}
