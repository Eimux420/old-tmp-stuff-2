"""The Valko's paint: the rules for the surfaces of part_van_body.py and part_van_inside.py.

All places are the van's own, in studs. Its left and right halves share their pixels, so what is painted on
one side is on the other one too, and nothing with letters may be on them.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

import valko_shape as v
from coats import car_paint, chrome, enamel, gleam, grained, leather, metal, oily, photo, rust_on, sky, soft_rubber
from part_door import flaked
from textures import Coat, clouds, grey, noise, rgb, smooth, text, text_width

HUB, ARCH = v.RADIUS + 0.13, 1.31
# The petrol cap's height and its z.
CAP = (2.60, 6.75)
# The cream band that runs around the van: from and to which height.
BAND = (2.68, 3.02)
CREAM = "#E4DAC0"
# Where rust eats the lower edge: place along the van, height, half its length.
RUSTY = ((-7.1, 0.16, 0.30), (-2.6, 0.12, 0.30), (0.05, 0.16, 0.26), (1.6, 0.08, 0.45), (3.0, 0.18, 0.25), (6.3, 0.20, 0.30), (7.5, 0.12, 0.25))


def nothing_at(some, where):
    """A distance that counts only `where`."""
    return np.where(where, 0.0, 9.0)


def without_cap(some):
    """The petrol cap is only on the right, so its shadow may not go on the pixels that the left side shares."""
    y, z = some.place[:, 1], some.place[:, 2]
    some.light = np.where((np.hypot(y - CAP[0], z - CAP[1]) < 0.45) * (np.abs(some.normal[:, 0]) > 0.7), 1.0, some.light)


def word(some, across, up, words, high, thick=0.19):
    """How far each pixel is inside a word whose middle lies in (0, 0)."""
    return smooth(-0.004, 0.004, text(across + text_width(words) * high / 2, up + high / 2, words, high, high * thick))


# ---------- outside ----------


def paint_outside(some):
    """Sheet metal that worked for eight years: a cream band, ribs on the roof, salt below, rust along the edges."""
    without_cap(some)
    x, y, z = some.place.T
    x = np.abs(x)
    n = some.normal
    side, top, rear, front = np.abs(n[:, 0]) > 0.7, n[:, 1] > 0.6, n[:, 2] > 0.7, n[:, 2] < -0.7
    upright = ~top
    coat = car_paint(some, 14, rust=0.40, wide=6.5, deep=0.16)
    spots, fine, wide = clouds(some.place, 0.35, 141), clouds(some.place, 0.15, 142), clouds(some.place, 0.9, 143)

    # The band, a little worn, with a thin dark line above and below it.
    band = np.minimum(y - BAND[0], BAND[1] - y)
    here = upright * (z > v.NOSE - 0.2)
    coat.add(rgb(CREAM), 0.93 * here * smooth(-0.006, 0.006, band) * (1 - 0.75 * smooth(0.68, 0.80, fine)))
    coat.add(rgb("#24333A"), 0.75 * here * smooth(0.022, 0.012, np.abs(band + 0.045)))

    # The seams of the bonnet, and the small gap above the front.
    lid = np.minimum(np.abs(z + 5.66) + nothing_at(some, x < 2.76), np.abs(x - 2.75) + nothing_at(some, z < -5.66))
    lid += nothing_at(some, top * (z < -5.4))
    coat.add(rgb("#0F0C0A"), 0.85 * smooth(0.026, 0.012, lid))
    coat.add(rgb("#F4E8DA"), 0.25 * smooth(0.050, 0.030, np.abs(lid - 0.045)))
    # Two long beads pressed into the bonnet.
    bead = np.abs(x - 1.35 - 0.05 * (z + 7.7)) + nothing_at(some, top * (z < -5.9) * (z > -7.45))
    coat.add(rgb("#120D0A"), 0.42 * smooth(0.06, 0.02, np.abs(bead - 0.03)))
    coat.add(rgb("#FFFFFF"), 0.20 * smooth(0.05, 0.01, bead))

    # The roof: ribs from front to back, bleached metal, and rust where the water stands along the gutter.
    roof = top * (y > 6.4)
    rib = np.abs((x + 0.30) / 0.60 % 1 - 0.5) * 0.60 + nothing_at(some, roof * (z > -3.4) * (z < 7.35) * (x < 2.3))
    coat.add(rgb("#120D0A"), 0.22 * smooth(0.085, 0.045, rib))
    coat.add(rgb("#FFFFFF"), 0.28 * smooth(0.045, 0.015, rib))
    coat.add(rgb("#EFE6D6"), roof * (0.10 + 0.24 * smooth(0.35, 0.75, wide)))
    coat.add(rgb("#5B4A39"), 0.14 * roof * smooth(0.55, 0.80, spots))
    flaked(coat, some, np.where(roof, 0.13 * smooth(0.55, 0.80, clouds(some.place, 0.45, 144)) * smooth(2.0, 2.6, x) - 0.06 + 0.10 * (fine - 0.5), -9.0))

    # Water runs down from the gutter, the windows and the pressed fields.
    runs = smooth(0.50, 0.80, clouds(some.place * np.array([1, 0.08, 1]), 0.13, 145))
    long = 0.25 + 1.5 * clouds(some.place * np.array([1, 0, 1]), 0.4, 198) ** 2
    coat.add(rgb("#33261A"), 0.17 * runs * upright * smooth(6.55 - long, 6.55, y) * (z > -4))
    coat.add(rgb("#33261A"), 0.17 * runs * upright * smooth(3.66 - 0.7 * long, 3.66, y) * smooth(3.75, 3.62, y))
    # Dirt lies along every seam.
    coat.add(rgb("#4E3F30"), 0.32 * smooth(0.07, 0.0, some.corner))

    # Salt and slush: a film below, thrown higher behind each wheel. The back sucks it up most of all.
    wheel = np.hypot(np.abs(z) - v.AXLE, np.maximum(y - HUB, 0)) - ARCH
    thrown = 0.9 * np.exp(-np.maximum(np.where(side, wheel, 9), 0) / 0.5) + 2.6 * rear
    film = np.clip(1 - (y - v.SILL) / (0.8 + thrown), 0, 1) * upright
    coat.add(rgb("#8B8175"), film * (0.14 + 0.62 * clouds(some.place, 0.25, 146)))
    coat.add(rgb("#5E5246"), 0.32 * side * smooth(0.14, 0.0, wheel + 0.16 * (spots - 0.4)))

    # Rust from below, on the lips of the arches and under the back doors.
    high = 0.22 * (clouds(some.place, 0.16, 147) - 0.5) - 0.02
    for middle, tall, long in RUSTY:
        high += tall * np.exp(-((z - middle) / long) ** 2)
    sill = np.where(side * (np.abs(np.abs(z) - v.AXLE) > 1.15), high - (y - v.SILL), -9.0)
    lip = np.where(side, 0.11 * smooth(0.55, 0.72, clouds(some.place, 0.5, 148)) - 0.05 + 0.05 * (fine - 0.5) - wheel, -9.0)
    behind = np.where(rear * (y < 1.8), 0.20 * smooth(0.5, 0.75, clouds(some.place, 0.4, 149)) - (y - v.SILL) * 0.5, -9.0)
    flaked(coat, some, np.maximum(np.maximum(sill, lip), behind))
    # A long scratch from a gatepost, on both sides because they share the pixels.
    scratch = np.abs(y - 2.28 - 0.035 * (z - 1.2) - 0.03 * (noise(some.place * (0, 0, 1), 0.5, 150) - 0.5)) + nothing_at(some, side * (z > 0.5) * (z < 2.9))
    coat.add(rgb("#D8D4CA"), 0.65 * smooth(0.016, 0.005, scratch) * smooth(0.35, 0.55, fine + 0.15))

    # Everything that nobody sees from below.
    under = n[:, 1] < -0.7
    coat.add(rgb("#2E2A27") * (0.7 + 0.6 * spots)[:, None], under)
    return coat.add(rgb("#6E6152"), 0.45 * under * smooth(0.45, 0.8, fine))


def paint_jamb(some):
    """The steps in which the doors lie: paint that nobody ever washed."""
    without_cap(some)
    coat = car_paint(some, 22, rust=0.8)
    spots = clouds(some.place, 0.22, 151)
    coat.add(rgb("#3A2C20"), 0.45 * smooth(0.45, 0.8, spots))
    step = (some.normal[:, 1] > 0.7) * (some.place[:, 1] < 2.3)
    return coat.add(rgb("#8B8983"), 0.55 * step * smooth(0.50, 0.70, spots))


def paint_seal(some):
    return soft_rubber(some, "#232426", 152)


def paint_dark(some):
    """Behind the grille: the radiator with its fine fins."""
    coat = Coat(some, rgb("#1A1B1C"))
    fins = np.abs(some.place[:, 0] / 0.05 % 1 - 0.5) * 2
    facing = np.abs(some.normal[:, 2]) > 0.7
    coat.add(rgb("#45484A"), 0.7 * facing * smooth(0.55, 0.85, fins) * (0.5 + 0.5 * clouds(some.place, 0.2, 153)))
    return coat.shade(0.35 + 0.65 * some.light)


def paint_arch(some):
    """Underseal, and dried slush where the wheel throws it."""
    spots = clouds(some.place, 0.28, 154)
    grain = np.clip(grey(some.photo(photo["grain"], 1.4, (0.4, 0.7))) / 0.40, 0.6, 1.4)
    coat = Coat(some, rgb("#2A2725") * grain[:, None])
    coat.add(rgb("#7B7165"), 0.55 * smooth(0.40, 0.8, spots))
    rust_on(coat, some, 0.6 * smooth(0.66, 0.80, clouds(some.place, 0.4, 155)))
    return coat.shade(0.40 + 0.60 * some.light)


def paint_mask(some):
    """The black plastic of the front, gone grey in the sun."""
    coat = soft_rubber(some, "#2B2D30", 156)
    coat.add(rgb("#8B8175"), 0.28 * smooth(0.45, 0.8, clouds(some.place, 0.3, 157)) * smooth(2.4, 1.6, some.place[:, 1]))
    return coat


def paint_mirror(some):
    """Glass that shows the winter lake and its sky."""
    p, front = some.place, some.normal[:, 2] > 0.7
    way = np.stack([0.9 * (np.abs(p[:, 0]) - 3.4), 0.55 * (p[:, 1] - np.where(p[:, 1] > 5, 6.10, 4.30)) + 0.03, np.ones(some.count)], 1)
    way /= np.linalg.norm(way, axis=1, keepdims=True)
    coat = Coat(some, rgb("#202224"))
    coat.add(sky().at(way) * 0.92, front * smooth(0.012, 0.024, some.edge))
    return coat


def paint_bumper(some):
    """Steel with grey paint, bent once and rusty along its edges."""
    coat = enamel(some, "#6C7074", 158, rust=0.55)
    y = some.place[:, 1]
    coat.add(rgb("#16171A"), 0.85 * (np.abs(some.normal[:, 1]) < 0.5) * smooth(0.055, 0.045, np.abs(y - 1.06)))
    return coat.add(rgb("#8B8175"), 0.35 * smooth(0.4, 0.8, clouds(some.place, 0.3, 159)))


def paint_lens(some):
    """Glass with upright flutes over a round reflector, with a warm bulb behind it."""
    x, y = np.abs(some.place[:, 0]) - v.LAMP[0], some.place[:, 1] - v.LAMP[1]
    r = np.hypot(x, y) / 0.42
    coat = Coat(some, gleam(np.clip(-y / 0.42 * 0.8 + 0.25, -1, 1)) * 0.85 + 0.12)
    coat.add(rgb("#FFF4D6"), 0.75 * smooth(0.75, 0.0, r))
    flute = np.abs(x / 0.075 % 1 - 0.5) * 2
    coat.add(rgb("#4D565C"), 0.38 * smooth(0.30, 0.0, flute) * smooth(1.0, 0.7, r))
    bars = np.minimum(np.abs(y - 0.11), np.abs(y + 0.15))
    coat.add(rgb("#4D565C"), 0.45 * smooth(0.014, 0.006, bars) * (r < 0.95))
    coat.add(rgb("#FFFFFF"), 0.85 * smooth(0.13, 0.05, np.hypot(x + 0.12, (y - 0.20) * 1.6)))
    coat.add(rgb("#33383C"), 0.7 * smooth(0.90, 1.0, r))
    return coat


def paint_tail(some):
    """Three glasses above each other: amber to turn, red to brake, white to go back."""
    y = some.place[:, 1]
    code = np.where((y > 2.94)[:, None], rgb("#C9761C"), np.where((y > 2.34)[:, None], rgb("#A81C16"), rgb("#D9D5CB")))
    ribs = np.abs(y / 0.045 % 1 - 0.5) * 2
    coat = Coat(some, code * (0.78 + 0.35 * ribs)[:, None])
    coat.add(rgb("#1A1412"), 0.85 * smooth(0.020, 0.010, np.minimum(np.abs(y - 2.94), np.abs(y - 2.34))))
    coat.add(rgb("#1A1412"), 0.7 * smooth(0.024, 0.012, some.edge))
    return coat.add(rgb("#857A6E"), 0.45 * smooth(0.45, 0.8, clouds(some.place, 0.2, 160)))


def paint_amber(some):
    ribs = np.abs(some.place[:, 0] / 0.05 % 1 - 0.5) * 2
    coat = Coat(some, rgb("#CF7A1E") * (0.75 + 0.4 * ribs)[:, None])
    return coat.add(rgb("#1A1412"), 0.7 * smooth(0.022, 0.010, some.edge))


def paint_plate(some):
    """The number plate. The letters stand on it as a player behind the van reads them."""
    x, y, back = some.place[:, 0], some.place[:, 1] - 1.54, some.normal[:, 2] > 0.7
    coat = Coat(some, rgb("#E9E7DD"))
    coat.add(rgb("#14161A"), 0.9 * back * smooth(0.012, 0.006, np.abs(some.edge - 0.030)))
    coat.add(rgb("#14161A"), back * word(some, x, y, "VRE-265", 0.20, 0.17))
    coat.add(rgb("#8B8175"), 0.50 * smooth(0.40, 0.8, clouds(some.place, 0.18, 161)))
    return coat.shade(0.5 + 0.5 * some.light)


def paint_badge(some):
    """VALKO in chrome letters over the grille. Whoever stands in front reads it, and there left is right."""
    x, y, front = -some.place[:, 0], some.place[:, 1] - 2.74, some.normal[:, 2] < -0.7
    coat = Coat(some, rgb("#1C1D20"))
    letters = front * word(some, x, y, "VALKO", 0.125, 0.22)
    coat.add(rgb("#E3E6E8"), letters)
    coat.add(rgb("#7C858B"), letters * smooth(0.02, -0.05, y))
    return coat.add(rgb("#B9BDC2"), 0.8 * front * smooth(0.012, 0.004, some.edge))


def paint_steel(some):
    return metal(some, "#6B6863", 162, rust=0.95, shine=0.1)


def paint_blade(some):
    """The fan, of dull metal that is light enough to see it turn behind the bars."""
    coat = Coat(some, rgb("#8B9095"))
    coat.add(rgb("#2A2016"), 0.60 * smooth(0.4, 0.8, clouds(some.place, 0.1, 163)))
    return coat.shade(0.5 + 0.5 * some.light)


def rubber_mat(coat, some, where, ribs):
    """The cab's black rubber mat with wet boots and dried salt on it: `where` it lies, and where it has `ribs`,
    which run from front to back."""
    spots, fine, wide = clouds(some.place, 0.35, 164), clouds(some.place, 0.10, 165), clouds(some.place, 0.9, 166)
    rib = np.abs(np.abs(some.place[:, 0]) / 0.13 % 1 - 0.5) * 2
    coat.add(rgb("#2A2725") * (0.8 + 0.5 * spots)[:, None], where)
    coat.add(rgb("#0E0D0C"), 0.55 * where * ribs * smooth(0.45, 0.15, rib))
    coat.add(rgb("#7A6A56"), 0.50 * where * smooth(0.42, 0.72, spots))
    return coat.add(rgb("#C9C4BA"), 0.35 * where * smooth(0.62, 0.85, 0.5 * fine + 0.5 * wide))


def paint_mat(some):
    """The housings over the front wheels. The floor's mat goes on over them, so they are a part of the floor and not
    a box that stands on it. Its ribs end at a moulded border before the round inner edge, which boots rubbed grey."""
    x, y, z = some.place.T
    x = np.abs(x)
    spots, fine = clouds(some.place, 0.35, 164), clouds(some.place, 0.10, 165)
    # How far a place is from the middle of the wheel's arch, and where the round edge begins on top and on the side.
    far = np.hypot(z + v.AXLE, np.maximum(y - HUB, 0))
    top, side = 1.49 + 0.20, ARCH + 0.06 - 0.20
    coat = rubber_mat(Coat(some), some, 1.0, x > top + 0.06)
    border = np.where(x > 1.50, x - top - 0.06, side - 0.06 - far)
    coat.add(rgb("#0E0D0C"), 0.75 * smooth(0.034, 0.018, np.abs(border)))
    coat.add(rgb("#6E6A63"), 0.30 * smooth(0.030, 0.014, np.abs(border + 0.050)))
    coat.add(rgb("#8B867C"), 0.55 * smooth(0.10, 0.01, some.edge + 0.07 * fine))
    # The place where a foot rests, and what the boots bring in, which lies thickest at the floor.
    foot = np.exp(-(((x - 2.28) / 0.30) ** 2 + ((far * np.arctan2(y - HUB, z + v.AXLE) - 0.72) / 0.34) ** 2)) * (x > 1.6)
    coat.add(rgb("#6A665F"), 0.45 * foot * smooth(0.25, 0.60, fine))
    coat.add(rgb("#6B5D4C"), 0.40 * smooth(0.60, 0.0, y - v.FLOOR + 0.6 * (spots - 0.5)))
    coat.add(rgb("#2A2018"), 0.35 * smooth(0.10, 0.0, some.corner))
    return coat.shade((0.35 + 0.65 * some.light) * (1 - 0.35 * smooth(-4.05, -4.60, z)))


def paint_inner_walls(some):
    """Everything inside that belongs to the body: the floors, the walls, the roof."""
    x, y, z = some.place.T
    x = np.abs(x)
    n = some.normal
    floor, side, roof = n[:, 1] > 0.7, np.abs(n[:, 0]) > 0.7, n[:, 1] < -0.5
    spots, fine, wide = clouds(some.place, 0.35, 164), clouds(some.place, 0.10, 165), clouds(some.place, 0.9, 166)
    # Pale paint on bare metal, everywhere at first.
    grain = np.clip(grey(some.photo(photo["grain"], 3.0)) / 0.40, 0.85, 1.15)
    coat = Coat(some, rgb("#A9ADA6") * (grain * (0.90 + 0.18 * wide))[:, None])
    coat.add(rgb("#6B5D4C"), 0.30 * smooth(0.55, 0.85, spots))
    bay = z > v.STEP - 0.02

    # Beside the cargo: brown hardboard with screws below, bare ribs above.
    board = side * bay * (y > v.BAY) * (y < 4.35) * (x > 2.5)
    coat.add(rgb("#7A5534") * (0.80 + 0.35 * noise(some.place * (1, 0.5, 0.5), 0.05, 167))[:, None], board)
    coat.add(rgb("#3A2413"), 0.50 * board * smooth(0.5, 0.85, spots))
    edge = np.minimum(np.abs(y - 4.33), np.abs((z - 0.05) / 1.9 % 1 - 0.5) * 1.9 + nothing_at(some, y < 4.35)) + nothing_at(some, side * bay * (y > v.BAY) * (x > 2.5))
    coat.add(rgb("#1B1009"), 0.75 * smooth(0.020, 0.008, edge))
    screw = np.hypot((z / 0.475 % 1 - 0.5) * 0.475, y - 4.22) + nothing_at(some, board)
    coat.add(rgb("#C2C4C2"), 0.8 * smooth(0.030, 0.020, screw))
    ribs = np.abs((z + 0.10) / 0.95 % 1 - 0.5) * 0.95 + nothing_at(some, (side + roof) * bay * (y > 4.35))
    coat.add(rgb("#1A1714"), 0.38 * smooth(0.13, 0.08, ribs))
    coat.add(rgb("#C9CCC4"), 0.55 * smooth(0.085, 0.070, ribs))

    # Over the seats a pale headlining, gone yellow, and the same on the posts.
    head = (y > 3.45) * ~bay
    coat.add(rgb("#B3A68E") * (0.88 + 0.20 * spots)[:, None], head)
    coat.add(rgb("#6E5A40"), 0.40 * head * smooth(0.55, 0.8, clouds(some.place, 0.8, 168)))
    coat.add(rgb("#1A1714"), 0.6 * roof * smooth(0.05, 0.02, np.abs(z - v.STEP)))

    # The cargo floor: sheets of plywood under steel strips, with a frame painted around every place for cargo.
    deck = floor * bay * (y < v.BAY + 0.1)
    wood = grained(some, "#8C6A43", 2, 169)
    coat.add(wood.colour, deck)
    coat.add(rgb("#4A3828"), 0.45 * deck * smooth(0.45, 0.8, spots))
    coat.add(rgb("#9A9488"), 0.35 * deck * smooth(0.55, 0.8, wide))
    joint = np.minimum(np.abs(z - 2.55), np.abs(z - 5.05)) + nothing_at(some, deck)
    coat.add(rgb("#1B1009"), 0.8 * smooth(0.024, 0.010, joint))
    for cz in (3.70, 6.40):
        # A whole frame for each place. Corners alone would make a cross where the four places meet.
        line = np.abs(np.maximum(np.abs(x - 1.10), np.abs(z - cz)) - 0.93) + nothing_at(some, deck)
        coat.add(rgb("#D8A62A"), 0.70 * smooth(0.034, 0.024, line) * smooth(0.80, 0.62, fine))

    # The cab's floor: a rubber mat with ribs, wet boots and dried salt.
    rubber_mat(coat, some, floor * ~bay * (y < 1.3), 1.0)
    # Everything low in the cab was kicked and got wet. The boxes over the rear wheels wear dark paint.
    low = ~floor * ~bay * (y < 3.45)
    coat.add(rgb("#5B5F60") * (0.85 + 0.3 * spots)[:, None], low)
    coat.add(rgb("#6B5D4C"), 0.60 * low * smooth(1.1, 0.0, y - v.FLOOR + 0.5 * (spots - 0.5)))
    hump = (y < 2.62) * bay * (x > 2.1) * (np.abs(z - v.AXLE) < 1.42)
    coat.add(rgb("#5B5F60") * (0.85 + 0.3 * spots)[:, None], hump)
    top = hump + floor * ~bay * (y > 2.3)
    coat.add(rgb("#5B5F60") * (0.85 + 0.3 * spots)[:, None], floor * ~bay * (y > 2.3))
    rust_on(coat, some, 0.75 * top * smooth(0.040, 0.008, some.edge + 0.08 * spots))
    coat.add(rgb("#2A2018"), 0.35 * smooth(0.10, 0.0, some.corner))
    return coat.shade(0.35 + 0.65 * some.light)


def paint_trim(some):
    """The doors from inside: a card of brown vinyl with a winder in front, bare paint and a card at the back."""
    x, y, z = some.place.T
    x = np.abs(x)
    spots = clouds(some.place, 0.35, 170)
    grain = np.clip(grey(some.photo(photo["grain"], 3.0, (0.3, 0.6))) / 0.40, 0.85, 1.15)
    coat = Coat(some, rgb("#A9ADA6") * (grain * (0.88 + 0.2 * spots))[:, None])
    inner_side, inner_back = np.abs(some.normal[:, 0]) > 0.7, some.normal[:, 2] < -0.7
    front = z < 1.0
    card = np.where(front, np.minimum(np.minimum(y - 1.32, 3.40 - y), np.minimum(z + 2.90, -0.12 - z)),
                    np.minimum(np.minimum(y - 2.30, 3.90 - y), np.minimum(x - 0.18, 2.38 - x)))
    on = np.where(front, inner_side, inner_back)
    vinyl = leather(some, 171, "#6A4A30")
    coat.add(vinyl.colour, on * smooth(-0.006, 0.006, card))
    coat.add(rgb("#1A0F08"), 0.75 * on * smooth(0.020, 0.008, np.abs(card)))
    coat.add(rgb("#C9A878"), 0.60 * on * smooth(0.012, 0.005, np.abs(card - 0.07)))
    # A pocket for maps low on the front door, and the winder of its window.
    pocket = np.abs(y - 1.98) + nothing_at(some, on * front * (card > 0.12))
    coat.add(rgb("#1A0F08"), 0.8 * smooth(0.045, 0.015, pocket))
    a, b = z + 2.30, y - 2.72
    arm = np.abs(a * 0.45 + b * 0.89) + nothing_at(some, on * front * (np.hypot(a, b) < 0.36) * (a > -0.05))
    coat.add(rgb("#B9BDC2"), smooth(0.045, 0.032, arm))
    for far in (np.hypot(a, b) - 0.085, np.hypot(a - 0.31, b + 0.155) - 0.065):
        coat.add(rgb("#17181A"), smooth(0.012, 0.0, far + nothing_at(some, on * front)))
    coat.add(rgb("#6B5D4C"), 0.45 * smooth(0.8, 0.0, y - np.where(front, 1.1, 2.1) + 0.4 * (spots - 0.5)))
    return coat.shade(0.40 + 0.60 * some.light)


BODY = {
    "paint": paint_outside, "jamb": paint_jamb, "seal": paint_seal, "dark": paint_dark, "arch": paint_arch, "mask": paint_mask,
    "rubber": lambda some: soft_rubber(some, "#26282A", 172), "handle": lambda some: soft_rubber(some, "#2A2C2F", 173),
    "mirror": paint_mirror, "bumper": paint_bumper, "chrome": chrome, "lens": paint_lens, "tail": paint_tail, "amber": paint_amber,
    "plate": paint_plate, "badge": paint_badge, "steel": paint_steel, "blade": paint_blade, "cabin": paint_inner_walls, "mat": paint_mat, "trim": paint_trim,
}


# ---------- inside ----------


def paint_vinyl(some):
    """The dashboard: hard brown-grey plastic, bleached on top, with a crack that starts at the glass."""
    source = photo["leather"]
    grain = np.clip(grey(some.photo(source, 1.5)) / grey(source.mean), 0.75, 1.25)
    spots = clouds(some.place, 0.5, 174)
    coat = Coat(some, rgb("#4A423B") * (grain * (0.88 + 0.24 * spots))[:, None])
    x, y, z = some.place.T
    top = some.normal[:, 1] > 0.55
    coat.add(rgb("#8E8273"), top * (0.14 + 0.30 * smooth(0.35, 0.8, spots)))
    coat.add(rgb("#B9AE9E"), 0.30 * smooth(0.025, 0.0, some.edge + 0.02 * spots))
    for start, long, seed in ((0.95, 0.55, 175), (-0.12, 0.35, 176)):
        line = np.abs(x - start - 0.14 * (noise(np.stack([z, 0 * z, 0 * z], 1), 0.12, seed) - 0.5))
        left = np.clip((z + 4.95) / long, 0, 1)
        coat.add(rgb("#15100C"), 0.9 * top * (z < -4.95 + long) * (y < 3.9) * smooth(0.016, 0.006, line + 0.014 * left))
    coat.add(rgb("#C9C4BA"), 0.20 * top * smooth(0.55, 0.85, clouds(some.place, 0.25, 177)))
    return coat.shade(0.40 + 0.60 * some.light)


# The gauges stand where the game draws its own over them (Dials.luau), so a player sees no jump. Each has its
# middle as a share of the panel's width, its name, its numbers from left to right, and where its red begins.
DIALS = ((0.20, "RPM", [str(n) for n in range(8)], 2, 6 / 7), (0.80, "TEMP", ["-40", "0", "40", "80", "120"], 4, 150 / 160))
LIGHTS = (("IGNITION", "#6B4A14"), ("BATTERY", "#6B1D16"), ("CHOKE", "#6B4A14"))
SWEEP = math.radians(125)


def paint_gauges(some):
    """Two round gauges and the three lights of the start between them, all at rest."""
    (px, py, pz), (half, tall) = v.PANEL, v.PANEL_HALF
    c, s = math.cos(v.PANEL_LEAN), math.sin(v.PANEL_LEAN)
    x = some.place[:, 0] - px
    up = (some.place[:, 1] - py) * c - (some.place[:, 2] - pz) * s
    ink, quiet, red, blue = rgb("#EDE7D2"), rgb("#A9A492"), rgb("#E2483A"), rgb("#6FA8E0")
    coat = Coat(some, rgb("#1C1B1A"))
    for share, name, numbers, small, limit in DIALS:
        a, r0 = x - (share - 0.5) * 2 * half, 0.47 * 2 * tall
        r, turn = np.hypot(a, up) / r0, np.arctan2(a, up)
        coat.add(rgb("#8E8A7E"), smooth(1.03, 1.00, r))
        coat.add(rgb("#0F1012"), smooth(0.97, 0.94, r))
        at = (turn + SWEEP) / (2 * SWEEP)
        steps = (len(numbers) - 1) * small
        near = np.abs(at * steps - np.round(at * steps)) / steps * 2 * SWEEP * r * r0
        big = np.round(at * steps) % small == 0
        # The temperature is blue below zero, so that nobody takes the gauge for a speedometer.
        cold = 0.24 if name == "TEMP" else -1
        colour = np.where((at > limit - 0.01)[:, None], red, np.where((at < cold)[:, None], blue, ink))
        coat.add(colour, (at > -0.02) * (at < 1.02) * smooth(0.93, 0.91, r) * np.where(big, smooth(0.74, 0.76, r), smooth(0.81, 0.83, r))
                 * smooth(np.where(big, 0.0068, 0.0045), np.where(big, 0.0040, 0.0020), near))
        high = r0 * (0.25 if len(numbers) > 5 else 0.21)
        for n, number in enumerate(numbers):
            share_ = n / (len(numbers) - 1)
            b = SWEEP * (2 * share_ - 1)
            coat.add(red if share_ >= limit else blue if share_ < cold else ink, word(some, a - 0.58 * r0 * math.sin(b), up - 0.58 * r0 * math.cos(b), number, high, 0.18))
        coat.add(quiet, word(some, a, up + 0.62 * r0, name, r0 * 0.15, 0.18))
        # The needle at rest, on the first number.
        way = (-math.sin(SWEEP), math.cos(SWEEP))
        along, off = a * way[0] + up * way[1], np.abs(a * way[1] - up * way[0])
        coat.add(rgb("#FF6830"), (along > -0.12 * r0) * smooth(0.44 * r0, 0.42 * r0, along) * smooth(0.011, 0.007, off))
        coat.add(rgb("#2A2B2E"), smooth(0.15, 0.13, r))
    for n, (name, code) in enumerate(LIGHTS):
        middle = 0.190 - 0.165 * n
        far = np.hypot(x, up - middle)
        coat.add(rgb("#8E8A7E"), smooth(0.046, 0.041, far))
        coat.add(rgb(code), smooth(0.037, 0.032, far))
        coat.add(rgb("#E8C9A0"), 0.4 * smooth(0.016, 0.006, np.hypot(x + 0.010, up - middle - 0.012)))
        coat.add(quiet, word(some, x, up - middle + 0.077, name, 0.036, 0.20))
    return coat


def panel_place(some, spot):
    """Each pixel's place on the panel of the gauges, counted from a spot on it: to the right and up."""
    c, s = math.cos(v.PANEL_LEAN), math.sin(v.PANEL_LEAN)
    up = (some.place[:, 1] - v.PANEL[1]) * c - (some.place[:, 2] - v.PANEL[2]) * s
    return some.place[:, 0] - v.PANEL[0] - spot[0], up - spot[1]


def choke_sign(coat, x, y, size, code):
    """The sign for a choke that every car has: a ring with a flap across it."""
    r = np.hypot(x, y)
    coat.add(rgb(code), smooth(0.13, 0.08, np.abs(r / size - 0.62)))
    return coat.add(rgb(code), smooth(0.13, 0.08, np.abs(x / size)) * (np.abs(y) < size))


def paint_choke_plate(some):
    """A black plate behind the choke, with its name in white under the knob."""
    coat = Coat(some, rgb("#17181A"))
    coat.add(rgb("#B9BDC2"), 0.8 * smooth(0.010, 0.004, np.abs(some.edge - 0.010)))
    x, y = panel_place(some, (1.36, 0.06))
    facing = some.normal[:, 2] > 0.7
    return coat.add(rgb("#F1EFE6"), facing * word(some, x, y + 0.134, "CHOKE", 0.037, 0.21))


def paint_knob(some):
    """The choke's black knob with its sign in white."""
    coat = Coat(some, rgb("#1A1B1D"))
    coat.add(rgb("#6B6D70"), 0.5 * smooth(0.02, 0.0, some.edge))
    x, y = panel_place(some, (1.36, 0.06))
    return choke_sign(coat, x + nothing_at(some, some.normal[:, 2] > 0.8), y, 0.052, "#E9E7DD")


def dash_front(some):
    return some.normal[:, 2] > 0.6


def paint_heater(some):
    """Three slots with their sliders: how warm, where to, how fast."""
    coat = soft_rubber(some, "#25272A", 179)
    x, y, front = some.place[:, 0], some.place[:, 1], dash_front(some)
    for up, at, code in ((3.320, -0.30, "#C23A24"), (3.250, -0.05, "#D9D5CB"), (3.180, -0.42, "#3F6B9F")):
        coat.add(rgb("#050506"), front * smooth(0.012, 0.008, np.abs(y - up)) * (np.abs(x + 0.20) < 0.32))
        coat.add(rgb(code), front * smooth(0.024, 0.018, np.maximum(np.abs(y - up) * 0.9, np.abs(x - at))))
    return coat


def paint_radio(some):
    """The cassette radio: a pale scale, a slot, two knobs and five keys."""
    coat = soft_rubber(some, "#1A1B1D", 180)
    x, y, front = some.place[:, 0] - 0.74, some.place[:, 1] - 3.25, dash_front(some)
    coat.add(rgb("#B9BDC2"), 0.8 * front * smooth(0.010, 0.004, np.abs(some.edge - 0.014)))
    coat.add(rgb("#C8C49A"), front * smooth(0.0, 0.006, np.minimum(0.20 - np.abs(x), 0.030 - np.abs(y - 0.065))))
    coat.add(rgb("#A8322A"), front * smooth(0.007, 0.003, np.abs(x - 0.06)) * (np.abs(y - 0.065) < 0.030))
    coat.add(rgb("#050506"), front * smooth(0.0, 0.006, np.minimum(0.20 - np.abs(x), 0.020 - np.abs(y - 0.005))))
    key = np.abs((x + 0.20) / 0.08 % 1 - 0.5)
    coat.add(rgb("#8B8E92"), front * (np.abs(x) < 0.20) * smooth(0.45, 0.38, key) * smooth(0.020, 0.014, np.abs(y + 0.060)))
    for side in (-0.29, 0.29):
        far = np.hypot(x - side, y)
        coat.add(rgb("#A5A9AD"), front * smooth(0.062, 0.054, far))
        coat.add(rgb("#2A2B2E"), front * smooth(0.040, 0.032, far))
    return coat


def paint_lid(some):
    """The lid of the glove box with its latch."""
    coat = paint_vinyl(some)
    x, y, front = some.place[:, 0] - 1.96, some.place[:, 1] - 3.33, dash_front(some)
    coat.add(rgb("#120D0A"), 0.7 * front * smooth(0.012, 0.004, some.edge))
    return coat.add(rgb("#A5A9AD"), front * smooth(0.0, 0.008, np.minimum(0.10 - np.abs(x), 0.022 - np.abs(y))))


def paint_vent(some):
    """Slats for the warm air on the windscreen."""
    coat = soft_rubber(some, "#232427", 181)
    slats = np.abs(some.place[:, 0] / 0.09 % 1 - 0.5)
    return coat.add(rgb("#050506"), 0.95 * (some.normal[:, 1] > 0.7) * smooth(0.012, 0.020, some.edge) * smooth(0.30, 0.20, slats))


def paint_black(some):
    """Hard black plastic, shiny where hands hold it."""
    coat = soft_rubber(some, "#212326", 182)
    return coat.add(rgb("#5E6166"), 0.25 * smooth(0.5, 0.8, clouds(some.place, 0.15, 183)))


def paint_seat(some):
    """Dark green-grey tweed, so that it stands out from all the wood behind it, with a woven stripe down the middle of each seat, piped edges, and tape over a tear."""
    x, y, z = some.place.T
    on_side, level = np.abs(some.normal[:, 0]) > 0.7, some.normal[:, 1] > 0.55
    weave = 0.5 + 0.25 * np.sin(np.where(on_side, z, x) / 0.028) * np.sin(np.where(level, z, y) / 0.028) + 0.5 * (noise(some.place, 0.03, 184) - 0.5)
    spots = clouds(some.place, 0.4, 185)
    coat = Coat(some, rgb("#3F4C4B") * (0.72 + 0.42 * weave + 0.18 * spots)[:, None])
    # The three seats' middles. The broad one in the middle is a bench for two.
    a = np.min([np.abs(x - at) for at in (v.SEATS["DriverSeat"][0], v.SEATS["MiddleSeat"][0], v.SEATS["PassengerSeat"][0])], axis=0)
    face = (some.normal[:, 1] > 0.55) + (some.normal[:, 2] < -0.55)
    for middle, wide, code in ((0.0, 0.46, "#5A6A66"), (0.40, 0.050, "#B5762F"), (0.29, 0.030, "#C9C2A4")):
        coat.add(rgb(code) * (0.72 + 0.42 * weave)[:, None], 0.9 * face * smooth(wide + 0.008, wide - 0.008, np.abs(a - middle)))
    pleat = np.abs((np.where(some.normal[:, 1] > 0.55, z, y)) / 0.42 % 1 - 0.5) * 0.42
    coat.add(rgb("#20140B"), 0.45 * face * (a < 0.46) * smooth(0.030, 0.005, pleat))
    coat.add(rgb("#24170E"), 0.85 * smooth(0.040, 0.020, some.edge))
    coat.add(rgb("#8E9A94"), 0.35 * smooth(0.012, 0.004, np.abs(some.edge - 0.012)))
    # Worn pale where people sat, and dark from oil.
    worn = np.exp(-(((x - v.SEATS["DriverSeat"][0]) / 0.5) ** 2 + ((z + 2.1) / 0.45) ** 2)) * (some.normal[:, 1] > 0.55)
    coat.add(rgb("#A3A796"), 0.35 * worn * smooth(0.3, 0.7, spots))
    coat.add(rgb("#20140B"), 0.30 * smooth(0.60, 0.85, clouds(some.place, 0.5, 186)))
    u, w = x - v.SEATS["DriverSeat"][0] - 0.42, z + 2.58
    tape = np.maximum(np.abs(u * 0.9 + w * 0.4) - 0.24, np.abs(w * 0.9 - u * 0.4) - 0.070) + nothing_at(some, some.normal[:, 1] > 0.55)
    coat.add(rgb("#A3A6A8"), 0.95 * smooth(0.004, -0.004, tape))
    coat.add(rgb("#5B5E60"), 0.5 * smooth(0.010, 0.0, np.abs(tape)))
    return coat.shade(0.40 + 0.60 * some.light)


def planks(some, seed, code):
    """Rough boards beside each other. On the upright sides they lie, and on the lid they run across the van."""
    x, y, z = some.place.T
    top = np.abs(some.normal[:, 1]) > 0.7
    along = np.where(top, 0, np.where(np.abs(some.normal[:, 0]) > 0.7, 2, 0))
    row = np.where(top, (z - 0.45) / 0.34, (y - v.BAY) / 0.29)
    coat = grained(some, code, along, seed)
    coat.colour = coat.colour * (0.86 + 0.28 * noise(np.stack([np.floor(row), 0 * x, 0 * x], 1), 0.7, seed + 1))[:, None]
    spots = clouds(some.place, 0.3, seed + 2)
    coat.add(rgb("#3E2A18"), 0.40 * smooth(0.45, 0.8, spots))
    coat.add(rgb("#150E08"), 0.88 * smooth(0.060, 0.025, np.abs(row - np.round(row))))
    nail = np.hypot((row % 1 - 0.5) * 0.3, (np.where(along == 0, np.abs(x - 1.0), np.abs(z - 1.3)) - 0.70))
    coat.add(rgb("#4E3522"), 0.8 * smooth(0.036, 0.020, nail))
    coat.add(rgb("#8E8A84"), 0.9 * smooth(0.020, 0.013, nail))
    coat.add(rgb("#D2B384"), 0.45 * smooth(0.024, 0.0, some.edge + 0.02 * spots))
    return coat


def paint_wood(some):
    return planks(some, 187, "#9C7747").shade(0.35 + 0.65 * some.light)


def paint_wood_lid(some):
    """The lid, worn smooth and pale where a friend sits."""
    coat = planks(some, 190, "#A6814F")
    far = np.hypot(some.place[:, 0] - 1.0, some.place[:, 2] - 1.3)
    coat.add(rgb("#D8BE93"), 0.35 * (some.normal[:, 1] > 0.7) * smooth(0.75, 0.15, far))
    return coat.shade(0.45 + 0.55 * some.light)


def paint_horn(some):
    """The horn in the middle of the steering wheel: a plain pad with a seam around it, and no sign."""
    coat = soft_rubber(some, "#26282B", 192)
    return coat.add(rgb("#0C0D0E"), 0.7 * smooth(0.010, 0.004, np.abs(some.edge - 0.030)))


def paint_key(some):
    """The key's head, bright worn metal with a round hole for the ring."""
    coat = metal(some, "#C9CCD0", 195, rust=0.0, shine=0.5)
    x, up = panel_place(some, (1.09, -0.08))
    out = (some.place[:, 1] - v.PANEL[1]) * math.sin(v.PANEL_LEAN) + (some.place[:, 2] - v.PANEL[2]) * math.cos(v.PANEL_LEAN) - 0.205
    flat_ = np.abs(some.normal[:, 0]) > 0.7
    coat.add(rgb("#15161A"), flat_ * smooth(0.034, 0.026, np.hypot(up + 0.052, out)))
    return coat.add(rgb("#5B6066"), 0.7 * flat_ * smooth(0.010, 0.004, np.abs(some.edge - 0.014)))


def paint_visor(some):
    """The sun visors: plain pale vinyl with a dark seam around it."""
    coat = Coat(some, rgb("#8E8878") * (0.94 + 0.10 * clouds(some.place, 0.5, 197))[:, None])
    return coat.add(rgb("#2E2A24"), 0.75 * smooth(0.012, 0.004, np.abs(some.edge - 0.035)))


def paint_tag(some):
    """A blue leather tag on the key's ring."""
    coat = leather(some, 193, "#2F62A0")
    return coat.add(rgb("#E9D3A8"), 0.7 * smooth(0.006, 0.002, np.abs(some.edge - 0.014)))


INSIDE = {
    "vinyl": paint_vinyl, "gauges": paint_gauges, "black": paint_black, "chrome": chrome, "plate": paint_choke_plate, "heater": paint_heater,
    "radio": paint_radio, "lid": paint_lid, "vent": paint_vent, "steel": lambda some: oily(some, "#7D8084", 194), "horn": paint_horn,
    "knob": paint_knob, "key": paint_key, "tag": paint_tag, "seat": paint_seat,
    "base": lambda some: enamel(some, "#3A3D41", 196, rust=0.5), "wood": paint_wood, "wood_lid": paint_wood_lid, "mirror": paint_mirror,
    "visor": paint_visor,
}
