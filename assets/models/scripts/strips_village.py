"""The strips of the village (set 10), and how they are painted. `hall.py` explains strips.

`village` covers the outside of all buildings, the lamps and the fences. Its boards let the colour of the part show, so six
houses in six colours share it. The upper part of `village_things` covers the rooms, and below it lie the small things.
Import this before anything asks `STRIPS` for one of them.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import hall
from farm_paint import brick, ceiling, chance, floor, grain, iron, shade, snow, split, stone, white
from hall import STRIPS, Strip
from textures import mix, rgb, smooth

STRIPS.update({
    "vi_lap": Strip("village", 190, 5.0, 20.0, True), "vi_batten": Strip("village", 160, 5.0, 20.0, True),
    "vi_slate": Strip("village", 140, 5.0, 20.0, True), "vi_tin": Strip("village", 96, 5.0, 20.0, True),
    "vi_trim": Strip("village", 38, 0.6, 12.0), "vi_brick": Strip("village", 60, 2.4, 10.0, True), "vi_stone": Strip("village", 56, 1.2, 20.0, True),
    "vi_snow": Strip("village", 44, 5.0, 20.0, True), "vi_iron": Strip("village", 24, 0.6, 8.0), "vi_wood": Strip("village", 46, 0.9, 12.0, True),
    "vi_door": Strip("village", 46, 0.9, 12.0, True), "vi_fence": Strip("village", 44, 0.9, 12.0, True), "vi_cloth": Strip("village", 52, 4.0, 20.0),
    "vi_brass": Strip("village", 14, 0.6, 8.0), "vi_dark": Strip("village", 14, 2.5, 20.0),
    "vi_room_foot": Strip("village_things", 130, 5.0, 20.0), "vi_room": Strip("village_things", 110, 5.0, 20.0, True),
    "vi_floor": Strip("village_things", 100, 5.0, 20.0, True), "vi_ceiling": Strip("village_things", 44, 2.5, 20.0, True),
})
hall.lay_out()
# Below this line of pixels lie the small things.
THINGS_TOP = sum(s.pixels for s in STRIPS.values() if s.sheet == "village_things")


def tinted(tone, *over):
    """Lets the colour of the part show, darker or lighter by `tone`. `over` has (colour, how much of it) on top."""
    light, dark = np.clip(tone - 1, 0, 1), np.clip(1 - tone, 0, 1)
    colour, cover = np.repeat(np.where(light > 0, 1.0, 0.0)[:, None], 3, 1), np.maximum(light * 1.6, dark)
    for code, k in over:
        both = k + cover * (1 - k)
        colour = (np.broadcast_to(code, colour.shape) * k[:, None] + colour * (cover * (1 - k))[:, None]) / np.maximum(both, 1e-6)[:, None]
        cover = both
    return np.column_stack([colour, np.clip(cover, 0, 1)])


BARE, FROST = "#96897A", "#E8EEF4"


def lap(f):
    """Lying boards, each over the upper edge of the one below it, in the colour of the house."""
    row, low, top = split(f.v, 5.0 / 8)
    _, left, right = split((f.u + chance(row % 8, 1, 600) * 10) % 20.0, 10.0)
    end = np.minimum(left, right)
    piece = np.floor(((f.u + chance(row % 8, 1, 600) * 10) % 20.0) / 10.0)
    tone = (0.94 + 0.12 * chance(row % 8, piece, 601)) * (0.90 + 0.12 * grain(f, "u", 602)) * (0.94 + 0.10 * f.clouds(3.0, 2.0, 604))
    tone = tone * (1 - 0.55 * smooth(0.10, 0.0, top)) * (1 + 0.16 * smooth(0.06, 0.0, low)) * (1 - 0.45 * smooth(0.03, 0.01, end))
    gone = f.clouds(1.6, 0.3, 606) + 0.12 * smooth(0.16, 0.0, low)
    return tinted(tone, (shade(rgb(BARE), grain(f, "u", 608)), 0.45 * smooth(0.77, 0.90, gone)))


def batten(f):
    """Upright boards with narrow ones over the joints, in the colour of the house."""
    number, left, right = split(f.u, 1.0)
    near = np.minimum(left, right)
    tone = (0.93 + 0.12 * chance(number % 20, 0, 620)) * (0.90 + 0.12 * grain(f, "v", 622)) * (0.94 + 0.10 * f.clouds(3.0, 2.0, 624))
    tone = tone * np.where(near < 0.13, 1.06, 1 - 0.5 * smooth(0.24, 0.13, near))
    return tinted(tone, (shade(rgb(BARE), grain(f, "v", 628)), 0.45 * smooth(0.77, 0.90, f.clouds(0.4, 1.8, 626))))


def slate(f):
    row, low, top = split(f.v, 1.0)
    number, left, right = split((f.u + 0.5 * (row % 2)) % 20.0, 1.0)
    colour = shade(mix(rgb("#4E4B50"), rgb("#625C5E"), chance(number, row % 5, 640)), 0.80 + 0.28 * f.clouds(0.9, 0.7, 641))
    colour = shade(colour, (1 - 0.55 * smooth(0.16, 0.0, top)) * (1 + 0.22 * smooth(0.10, 0.02, low)) * (1 - 0.5 * smooth(0.05, 0.015, np.minimum(left, right))))
    return mix(colour, rgb("#666A52"), 0.30 * smooth(0.60, 0.85, f.clouds(1.8, 1.2, 644)))


def tin(f):
    """Sheets of painted tin with standing seams, rusty here and there."""
    number, left, right = split(f.u, 2.0)
    near = np.minimum(left, right)
    colour = shade(rgb("#5B3A38"), (0.92 + 0.12 * chance(number % 10, 0, 650)) * (0.85 + 0.28 * f.clouds(2.2, 2.0, 651)))
    colour = shade(colour, np.where(near < 0.07, 1.35, 1 - 0.45 * smooth(0.22, 0.07, near)))
    return mix(colour, rgb("#7E4A2C"), 0.6 * smooth(0.60, 0.80, f.clouds(0.7, 1.7, 654)))


def wood(f, base, seed):
    colour = shade(rgb(base), grain(f, "u", seed) * (0.84 + 0.3 * f.clouds(2.4, f.strip.high, seed + 2)))
    return shade(colour, 0.76 + 0.24 * smooth(0.0, 0.05, np.minimum(f.v, f.strip.high - f.v)))


def painted_wood(f, base, seed):
    """Boards of a door, with paint that wore off."""
    colour = shade(rgb(base), (0.92 + 0.10 * grain(f, "u", seed)) * (0.90 + 0.2 * f.clouds(2.0, 0.9, seed + 2)))
    colour = mix(colour, shade(rgb("#A08A6C"), grain(f, "u", seed + 4)), 0.7 * smooth(0.70, 0.82, f.clouds(0.9, 0.18, seed + 6)))
    return shade(colour, 0.70 + 0.30 * smooth(0.0, 0.05, np.minimum(f.v, f.strip.high - f.v)))


def cloth(f):
    """A curtain: folds, and a red border at its lower edge."""
    fold = np.sin(f.u * 2 * np.pi * 2.2 + 1.4 * np.sin(f.u * np.pi * 0.6))
    colour = shade(rgb("#EBDCBF"), 0.84 + 0.16 * fold)
    for high, wide in ((0.28, 0.09), (0.50, 0.03)):
        colour = mix(colour, shade(rgb("#A6402F"), 0.84 + 0.16 * fold), smooth(wide + 0.03, wide, np.abs(f.v - high)))
    return colour


def room(f, foot=False):
    """A painted wall with fine stripes. Below the windows are boards between a skirting board and a rail."""
    _, left, right = split(f.u, 0.5)
    colour = shade(rgb("#D9D6BC"), 0.93 + 0.12 * f.clouds(3.0, 2.0, 660))
    colour = mix(colour, rgb("#A9B79C"), 0.55 * smooth(0.05, 0.03, np.minimum(left, right)))
    if not foot:
        return colour
    number, left, right = split(f.u, 0.5)
    board = shade(rgb("#7F97A0"), (0.94 + 0.1 * chance(number % 40, 0, 666)) * grain(f, "v", 667) * (1 - 0.45 * smooth(0.035, 0.01, np.minimum(left, right))))
    colour = mix(colour, board, f.v < 3.0)
    colour = mix(colour, shade(rgb("#E4DCC8"), grain(f, "u", 669)), (f.v < 0.55) | ((f.v > 2.85) & (f.v < 3.1)))
    for high in (0.55, 2.85, 3.1):
        colour = shade(colour, 1 - 0.45 * smooth(0.05, 0.0, np.abs(f.v - high)))
    return colour


def brass(f):
    return shade(rgb("#C99B45"), 0.80 + 0.35 * f.clouds(0.7, 0.3, 670))


RULES = {
    "vi_lap": lap, "vi_batten": batten, "vi_slate": slate, "vi_tin": tin, "vi_trim": lambda f: white(f, "#EFEAE0", 0.0, 680), "vi_brick": brick,
    "vi_stone": stone, "vi_snow": snow, "vi_iron": iron, "vi_wood": lambda f: wood(f, "#7B5B41", 690), "vi_door": lambda f: painted_wood(f, "#3F6259", 700),
    "vi_fence": lambda f: wood(f, "#9A8A78", 710), "vi_cloth": cloth, "vi_brass": brass, "vi_dark": lambda f: shade(rgb("#2B343A"), 0.8 + 0.4 * f.spots(3.0, 1.0, 720)),
    "vi_room_foot": lambda f: room(f, True), "vi_room": room, "vi_floor": floor, "vi_ceiling": ceiling,
}
