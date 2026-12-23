"""The paint of the Kettu's engine, its stand and the front seats.

The block and the chain cover are blue like the air filter, the cylinder head is bare metal and the oil pan is black, so a
player tells the parts apart at once.
"""

import math

import numpy as np

import engine_shape as e
from coats import enamel, hexagon, lines, metal, oily, soft_rubber
from textures import Coat, clouds, noise, rgb, smooth, text, text_width

BLUE, BLACK, SOOT = "#3E6480", "#2A2C30", rgb("#0E0B09")


def engine(some, slot):
    """Where the pixels are on the whole engine."""
    return (some.place + np.array(e.SLOTS[slot])).T


def inside(deep, soft=0.004):
    """1 where `deep` says that a place is inside a shape, else 0."""
    return smooth(-soft, soft, deep)


def disc(coat, a, b, r, where, code, strong=0.95):
    """A round spot with a dark line around it."""
    far = np.hypot(a, b)
    coat.add(SOOT, 0.7 * where * smooth(r + 0.016, r + 0.004, far))
    return coat.add(rgb(code), strong * where * smooth(r + 0.003, r - 0.004, far))


def head_of(coat, a, b, r, where, code="#5F6266"):
    """The head of a small bolt that nobody has to turn: flat and dark, so it does not look like a real one."""
    far = np.hypot(a, b)
    coat.add(SOOT, 0.6 * where * smooth(r + 0.022, r, far))
    deep = hexagon(a, b, r)
    coat.add(rgb(code), 0.95 * where * inside(deep))
    return coat.add((1, 1, 1), 0.15 * where * inside(deep) * smooth(-r, r, b))


def oil(coat, some, seed, strong=0.6, size=0.2, low=0.55):
    return coat.add(rgb("#1B120B"), strong * smooth(low, low + 0.25, clouds(some.place, size, seed)))


def alloy(some, code, seed):
    """Light metal out of a mould: a quiet grey, dark where oil and dust stayed."""
    fine, spots = noise(some.place, 0.016, seed), clouds(some.place, 0.22, seed + 1)
    coat = Coat(some, rgb(code) * (0.79 + 0.17 * fine + 0.18 * spots)[:, None])
    coat.add((1, 1, 1), 0.28 * smooth(0.016, 0.0, some.edge))
    coat.add(rgb("#2E241B"), 0.55 * smooth(0.95, 0.35, some.light + 0.25 * (spots - 0.5)))
    coat.add(rgb("#3B2D20"), 0.28 * smooth(0.50, 0.85, clouds(some.place, 0.13, seed + 2)))
    return coat.shade(0.4 + 0.6 * some.light)


def machined(some, seed, code="#A3A29D"):
    """Metal that a mill made flat: brighter, with fine lines."""
    coat = alloy(some, code, seed)
    x, _, z = some.place.T
    return coat.add((1, 1, 1), 0.10 * lines((x + 0.4 * z) / 0.018, 0.4))


def clean_nut(some):
    """A bolt inside the engine. It never rusted, and its yellow coat tells it from the metal around it."""
    return metal(some, "#C09A50", 200, rust=0.0, shine=0.4)


# ---------- the block ----------


def paint_cast(some):
    x, y, z = engine(some, "block")
    n = some.normal.T
    coat = enamel(some, BLUE, 201, rust=0.5)
    coat = oil(coat, some, 202, 0.45, 0.3)
    # Oil that ran down from the head.
    coat.add(rgb("#1B120B"), 0.35 * smooth(0.58, 0.80, clouds(some.place * (1, 0.15, 1), 0.07, 203)) * (np.abs(n[1]) < 0.7))
    # Oil and dirt where the gasket lies.
    coat.add(rgb("#17110D"), 0.85 * smooth(e.DECK - 0.030, e.DECK - 0.012, y) * (np.abs(n[1]) < 0.7))
    # The deck, with the holes for the bolts of the head and for the water.
    deck = (n[1] > 0.9) * (y > e.DECK - 0.01)
    coat.add(machined(some, 204).colour, deck)
    coat.add(rgb("#2A211A"), 0.8 * deck * smooth(0.016, 0.006, some.edge) * ((np.abs(x) > 0.3) | (np.abs(z) > 0.77)))
    for cz in e.CYLINDERS:
        far = np.hypot(x, z - cz)
        coat.add(rgb("#6E6F6E"), 0.5 * deck * smooth(0.018, 0.006, np.abs(far - e.BORE - 0.022)))
        for s in (-1, 1):
            disc(coat, x - s * 0.19, z - cz, 0.020, deck, "#15100D")
    for s in (-1, 1):
        for bz in (-0.69, -0.23, 0.23, 0.69):
            disc(coat, x - s * 0.252, z - bz, 0.030, deck, "#0E0B09")
    # The front, where the chain runs: bare metal in the shape of the cover.
    front = n[2] < -0.9
    way = np.array(e.CAM) / math.hypot(*e.CAM)
    along = np.clip(x * way[0] + y * way[1], 0, math.hypot(*e.CAM))
    near = np.hypot(x - way[0] * along, y - way[1] * along) - 0.235
    bare = front * smooth(0.006, -0.004, near)
    coat.add(alloy(some, "#8E8D88", 205).colour, bare)
    coat.add(rgb("#4F3A28"), 0.8 * front * smooth(0.016, 0.008, np.abs(near + 0.016)))
    disc(coat, x, y, 0.085, front, "#17120F")
    # The rear plate, to which the gearbox goes.
    rear = (n[2] > 0.9) * (z > 0.8)
    coat.add(machined(some, 206, "#8F8E8A").colour, rear)
    disc(coat, x, y, 0.185, rear, "#201A16", 0.8)
    for px, py in ((0.455, 0.05), (0.465, 0.27), (0.33, 0.50), (0.0, 0.575)):
        disc(coat, np.abs(x) - px, y - py, 0.026, rear, "#0E0B09")
    # Round plugs along the right side, and the size of the engine in raised figures.
    side = n[0] > 0.9
    for cz in (-0.60, -0.02, 0.36, 0.68):
        far = np.hypot(y - 0.085, z - cz)
        coat.add(SOOT, 0.6 * side * smooth(0.012, 0.004, np.abs(far - 0.068)))
        coat.add((1, 1, 1), 0.12 * side * smooth(0.058, 0.050, far))
        coat.add(rgb("#5A3520"), 0.45 * side * smooth(0.040, 0.075, far) * (far < 0.068))
    high = 0.13
    wide = text_width("1300") * high
    upper = side * (y > 0.37)
    deep = text(-(z - wide / 2), y - 0.44, "1300", high, 0.026)
    under = text(-(z - wide / 2) - 0.008, y - 0.432, "1300", high, 0.030)
    coat.add(SOOT, 0.7 * upper * inside(under))
    coat.add(rgb("#7FA0B4"), 0.9 * upper * inside(deep))
    # The lower face, on which the pan's gasket lay.
    return coat.add(machined(some, 207, "#8F8E89").colour, 0.9 * (n[1] < -0.9) * (y < e.BASE + 0.01) * (z < e.REAR - 0.02))


def paint_inside(some):
    coat = oily(some, "#4B4640", 208)
    return oil(coat, some, 209, 0.6, 0.12, 0.45)


def paint_bore(some):
    """A cylinder: bright, with the crossed lines that hold the oil, and a dark ring at its upper end."""
    x, y, z = engine(some, "block")
    turn = np.arctan2(x, z + 0.54) * e.BORE
    coat = metal(some, "#C6C6C2", 210, rust=0.0)
    cross = np.maximum(lines((turn + 0.6 * y) / 0.030, 0.30), lines((turn - 0.6 * y) / 0.030, 0.30))
    coat.add(rgb("#7D7C78"), 0.35 * cross)
    return coat.add(rgb("#3A2C22"), 0.6 * smooth(e.DECK - 0.05, e.DECK - 0.03, y))


def paint_crank(some):
    x, y, z = engine(some, "block")
    coat = metal(some, "#7E7D7A", 211, rust=0.0, shine=0.4)
    round_ = some.on("pin") | some.on("shaft")
    coat.add(rgb("#C4C3BE"), 0.55 * round_)
    # The end in front has the slot of the pulley, and no bolt yet.
    front = (some.normal[:, 2] < -0.9) * (z < e.FRONT)
    coat.add(rgb("#5B5A57"), 0.7 * front)
    disc(coat, x, y, 0.022, front, "#0E0B09")
    return oil(coat, some, 212, 0.55, 0.12, 0.5)


def paint_hub(some):
    """The plate for the clutch, with its six holes."""
    x, y, _ = engine(some, "block")
    coat = machined(some, 213)
    for k in range(6):
        a = k * math.tau / 6
        disc(coat, x - 0.105 * math.cos(a), y - 0.105 * math.sin(a), 0.018, 1.0, "#0E0B09")
    return disc(coat, x, y, 0.040, 1.0, "#2A2420")


def paint_bracket(some):
    return enamel(some, "#33363B", 214, rust=0.9)


def paint_cap(some):
    x, y, z = engine(some, "block")
    coat = oily(some, "#85837E", 215)
    for s in (-1, 1):
        head_of(coat, x - s * 0.088, (z + 0.36 + 0.18) % 0.36 - 0.18, 0.026, some.normal[:, 1] < -0.9)
    return oil(coat, some, 216, 0.5, 0.1)


def paint_side_cover(some):
    """The tin plate over the rods of the valves, with the maker's name pressed into it."""
    x, y, z = engine(some, "block")
    face = some.normal[:, 0] < -0.9
    coat = enamel(some, "#35566F", 217, rust=0.7)
    rim = np.minimum(0.10 - np.abs(y - 0.50), 0.60 - np.abs(z))
    coat.add(SOOT, 0.45 * face * smooth(0.010, 0.0, np.abs(rim - 0.028)))
    coat.add((1, 1, 1), 0.14 * face * smooth(0.008, 0.0, np.abs(rim - 0.018)))
    high = 0.085
    wide = text_width("NORDIA") * high
    coat.add(SOOT, 0.6 * face * inside(text(z + wide / 2 - 0.006, y - 0.452, "NORDIA", high, 0.022)))
    coat.add(rgb("#8FB0C4"), 0.9 * face * inside(text(z + wide / 2, y - 0.458, "NORDIA", high, 0.018)))
    for s in (-1, 1):
        head_of(coat, z - s * 0.44, y - 0.50, 0.020, face, "#2C485D")
    return coat


BLOCK = {
    "cast": paint_cast, "inside": paint_inside, "bore": paint_bore, "crank": paint_crank, "hub": paint_hub, "bracket": paint_bracket,
    "rubber": lambda some: soft_rubber(some, "#232426", 218), "cap": paint_cap, "tin": paint_side_cover,
}

# ---------- the pistons ----------


def paint_piston(some):
    """Bright metal with three dark rings below the top, and a skirt worn by the cylinder."""
    x, y, z = engine(some, "pistons")
    y = y - e.WRIST
    coat = metal(some, "#BDBCB6", 221, rust=0.0)
    for ring in (0.062, 0.036, 0.010):
        coat.add(rgb("#1A1512"), 0.9 * smooth(0.010, 0.006, np.abs(y - ring)))
        coat.add(rgb("#EDEBE4"), 0.5 * smooth(0.003, 0.001, np.abs(y - ring - 0.011)))
    coat.add(rgb("#6B5B4A"), 0.4 * smooth(-0.01, -0.03, y) * smooth(0.4, 0.8, clouds(some.place * (1, 0.1, 1), 0.03, 222)))
    return coat.add(rgb("#2B211A"), 0.7 * (y > 0.074))


def paint_crown(some):
    """The top, black from burnt petrol, with room for two valves and an arrow that shows to the front."""
    x, _, z = engine(some, "pistons")
    z = z - e.CYLINDERS[0]
    far = np.hypot(x, z)
    coat = metal(some, "#8F8A82", 223, rust=0.0)
    coat.add(rgb("#1E1814"), 0.75 * smooth(0.25, 0.75, clouds(some.place, 0.09, 224)) * smooth(0.125, 0.085, far))
    for s in (-1, 1):
        valve = np.hypot(x - 0.055, z - s * 0.055)
        coat.add(SOOT, 0.6 * smooth(0.007, 0.002, np.abs(valve - 0.046)))
        coat.add(rgb("#5E554B"), 0.35 * smooth(0.046, 0.040, valve))
    # The arrow: its head, and its shaft behind that.
    tip, off = z + 0.095, np.abs(x + 0.06)
    arrow = np.where(tip < 0.042, np.minimum(tip, 0.8 * tip - off), np.minimum(0.010 - off, 0.12 - tip))
    return coat.add(rgb("#E9E6DC"), 0.85 * inside(arrow, 0.003))


def paint_rod(some):
    x, y, z = engine(some, "pistons")
    coat = metal(some, "#7F8084", 225, rust=0.1)
    # The line between the rod and its cap. The first rod leans to the left.
    lean = math.asin(e.THROW / e.ROD)
    up = (x - e.THROW) * -math.sin(lean) + y * math.cos(lean)
    flat = some.on("end")
    coat.add(SOOT, 0.9 * flat * smooth(0.007, 0.003, np.abs(up)))
    pin = np.hypot(x - e.THROW, y)
    coat.add(rgb("#D9D6CD"), 0.6 * flat * (np.abs(some.normal[:, 2]) > 0.9) * smooth(0.010, 0.004, np.abs(pin - 0.056)))
    return oil(coat, some, 226, 0.4, 0.1)


PISTONS = {"piston": paint_piston, "crown": paint_crown, "hollow": lambda some: oily(some, "#7A766E", 227), "rod": paint_rod,
           "nut": clean_nut}

# ---------- the camshaft, its chain and its cover ----------


def paint_cover(some):
    x, y, z = engine(some, "cam")
    face = some.normal[:, 2] < -0.9
    coat = enamel(some, "#47708D", 231, rust=0.6)
    coat = oil(coat, some, 232, 0.5, 0.22)
    # A pressed ring around the pulley, and the scale for the ignition beside it.
    far = np.hypot(x, y)
    coat.add(SOOT, 0.5 * face * smooth(0.012, 0.002, np.abs(far - 0.165)))
    turn = np.degrees(np.arctan2(y, x)) - 55
    coat.add(rgb("#EDE8D6"), 0.9 * face * (np.abs(turn) < 17) * smooth(0.10, 0.07, np.abs(turn / 8 - np.round(turn / 8)) * 0.5) * (far > 0.168) * (far < 0.198))
    big = np.hypot(x - e.CAM[0], y - e.CAM[1])
    coat.add(SOOT, 0.35 * face * smooth(0.010, 0.002, np.abs(big - 0.10)))
    return coat.add((1, 1, 1), 0.10 * face * smooth(0.010, 0.002, np.abs(big - 0.112)))


def paint_pulley(some):
    x, y, _ = engine(some, "cam")
    far = np.hypot(x, y)
    coat = enamel(some, BLACK, 233, rust=0.7)
    # The belt keeps the groove bright. A white line on the rim is for the ignition.
    coat.add(rgb("#9C9B97"), 0.75 * some.on("pulley.groove") * smooth(0.146, 0.134, far))
    face = some.normal[:, 2] < -0.9
    coat.add(rgb("#EDE8D6"), 0.9 * (far > 0.105) * (x > 0) * smooth(0.010, 0.006, np.abs(y * math.cos(0.9) - x * math.sin(0.9))) * ~some.on("pulley.groove"))
    return coat.add(rgb("#77787A"), 0.5 * face * smooth(0.080, 0.074, far))


def paint_chain(some):
    """Both wheels with their teeth and the chain around them, on the dark plate behind the cover."""
    x, y, _ = engine(some, "cam")
    face = np.abs(some.normal[:, 2]) > 0.9
    coat = oily(some, "#35322F", 234)
    small, big, apart = 0.075, 0.140, math.hypot(*e.CAM)
    ux, uy = e.CAM[0] / apart, e.CAM[1] / apart
    along, side = x * ux + y * uy, np.abs(-x * uy + y * ux)
    lean = math.asin((big - small) / apart)
    # How far a place is outside the line of the chain: around both wheels, and the straight parts between them.
    between = side * math.cos(lean) - along * math.sin(lean) - small
    foot = along * math.cos(lean) + side * math.sin(lean)
    out = np.where(foot < 0, np.hypot(along, side) - small, np.where(foot > apart * math.cos(lean), np.hypot(along - apart, side) - big, between))
    for cx, cy, r, teeth in ((0, 0, small, 14), (*e.CAM, big, 28)):
        far, turn = np.hypot(x - cx, y - cy), np.arctan2(y - cy, x - cx)
        coat.add(rgb("#8D8B85"), 0.95 * face * smooth(0.004, -0.004, far - r + 0.012 + 0.007 * np.sin(turn * teeth)))
        coat.add(SOOT, 0.6 * face * smooth(0.010, 0.002, np.abs(far - r * 0.45)))
        disc(coat, x - cx, y - cy, 0.028, face, "#4A4845")
    for k in range(4):
        a = k * math.tau / 4 + 0.4
        disc(coat, x - e.CAM[0] - 0.088 * math.cos(a), y - e.CAM[1] - 0.088 * math.sin(a), 0.020, face, "#1A1613")
    path = np.where(foot < 0, np.arctan2(side, along) * small, along + side * 0.3)
    coat.add(rgb("#1B1714"), 0.95 * face * smooth(0.020, 0.016, np.abs(out)))
    link = np.abs(path / 0.036 - np.round(path / 0.036)) * 0.036
    return coat.add(rgb("#B7AF9C"), 0.9 * face * smooth(0.012, 0.009, np.hypot(out, link)))


def paint_shaft(some):
    coat = metal(some, "#A3A29F", 235, rust=0.0, shine=0.4)
    coat.add(rgb("#E4E2DB"), 0.5 * some.on("lobe.side"))
    return oil(coat, some, 236, 0.5, 0.1, 0.5)


CAM = {"tin": paint_cover, "hollow": lambda some: oily(some, "#5B564F", 237), "pulley": paint_pulley, "chain": paint_chain, "shaft": paint_shaft}

# ---------- the oil pump and the pan ----------


def paint_pump(some):
    x, y, z = engine(some, "oilpump")
    coat = alloy(some, "#9A968C", 241)
    # The upper face lies on the engine: milled, with the hole through which the oil goes up.
    face = (some.normal[:, 1] > 0.9) * some.on("plate")
    coat.add(machined(some, 238).colour, face)
    coat.add(rgb("#4F3A28"), 0.6 * face * smooth(0.016, 0.008, np.abs(some.edge - 0.022)))
    disc(coat, x, z - 0.85, 0.045, face, "#0E0B09")
    for px, pz in ((0.0, 0.36), (0.095, 0.71)):
        disc(coat, np.abs(x) - px, z - pz, 0.020, face, "#0E0B09")
    under = (some.normal[:, 1] < -0.9) * some.on("pump.top")
    for k in range(4):
        a = k * math.tau / 4 + 0.78
        head_of(coat, x - 0.064 * math.cos(a), z - 0.36 - 0.49 - 0.064 * math.sin(a), 0.014, under)
    return oil(coat, some, 242, 0.5, 0.1)


def paint_sieve(some):
    x, _, z = engine(some, "oilpump")
    coat = metal(some, "#A08C62", 243, rust=0.0)
    mesh = np.maximum(lines(x / 0.042, 0.62), lines((z - 0.85) / 0.042, 0.62))
    coat.add(rgb("#17120E"), 0.9 * (1 - mesh) * (np.hypot(x, z - 0.85) < 0.100))
    return coat


PUMP = {"cast": paint_pump, "steel": lambda some: metal(some, "#85837E", 244, rust=0.1), "sieve": paint_sieve, "nut": clean_nut}


def paint_pan(some):
    x, y, z = engine(some, "oilpan")
    n = some.normal.T
    coat = enamel(some, "#33363A", 245, rust=0.8)
    # Pressed ribs, oil that leaked out of the gasket, and dents from stones.
    rib = (np.abs(n[0]) > 0.8) * (y < -0.13) * lines((z - 0.02) / 0.15, 0.22) * (some.edge > 0.02)
    coat.add((1, 1, 1), 0.10 * rib)
    under = (n[1] < -0.9) * (y < -0.2)
    coat.add((1, 1, 1), 0.10 * under * lines(x / 0.13, 0.22) * (some.edge > 0.04))
    coat.add(rgb("#120C07"), 0.60 * smooth(0.50, 0.75, clouds(some.place * (1, 0.5, 1), 0.14, 246)) * smooth(-0.45, -0.1, y))
    return coat.add(rgb("#8E8C86"), 0.6 * under * smooth(0.68, 0.76, clouds(some.place, 0.11, 247)))


def paint_pan_inside(some):
    _, y, _ = engine(some, "oilpan")
    coat = oily(some, "#8D877B", 248)
    # What is left of the old oil.
    return coat.add(rgb("#2A1807"), 0.85 * smooth(-0.44, -0.50, y + 0.02 * clouds(some.place, 0.2, 249)))


PAN = {"tin": paint_pan, "hollow": paint_pan_inside, "brass": lambda some: metal(some, "#B58A43", 250, rust=0.0)}

# ---------- the gasket and the cylinder head ----------


def paint_sheet(some):
    x, _, z = engine(some, "gasket")
    face = np.abs(some.normal[:, 1]) > 0.9
    coat = Coat(some, rgb("#5B5348") * (0.8 + 0.4 * noise(some.place, 0.012, 251))[:, None])
    for cz in e.CYLINDERS:
        far = np.hypot(x, z - cz) - e.BORE - 0.008
        coat.add(rgb("#C98A56"), 0.95 * face * smooth(0.026, 0.022, far))
        coat.add(SOOT, 0.6 * face * smooth(0.005, 0.001, np.abs(far - 0.026)))
        for s in (-1, 1):
            disc(coat, x - s * 0.19, z - cz, 0.016, face, "#15100D")
    for s in (-1, 1):
        for bz in (-0.69, -0.23, 0.23, 0.69):
            disc(coat, x - s * 0.252, z - bz, 0.030, face, "#15100D")
    return oil(coat, some, 252, 0.35, 0.2, 0.6)


GASKET = {"sheet": paint_sheet, "ring": lambda some: metal(some, "#C98A56", 253, rust=0.0)}

ALLOY = "#93928E"


def paint_head(some):
    x, y, _ = some.place.T
    coat = alloy(some, ALLOY, 261)
    # A round lid on both ends.
    ends = (np.abs(some.normal[:, 2]) > 0.9) * some.on("head")
    return disc(coat, x, y - 0.20, 0.085, ends, "#8D8A83", 0.7)


def paint_exhaust(some):
    """The left side: four square holes on bare faces, brown from the heat, and the four round holes of the spark plugs."""
    _, y, z = some.place.T
    coat = alloy(some, ALLOY, 262)
    for cz in e.CYLINDERS:
        a, b = np.abs(z - cz), np.abs(y - 0.13)
        coat.add(rgb("#8A6A50"), 0.45 * smooth(0.20, 0.10, np.maximum(a, b)))
        coat.add(rgb("#B9B6AE"), 0.7 * smooth(0.004, -0.004, np.maximum(a - 0.115, b - 0.090)))
        coat.add(SOOT, 0.96 * smooth(0.004, -0.004, np.maximum(a - 0.062, b - 0.052)))
        disc(coat, z - cz, y - 0.305, 0.044, 1.0, "#CFCDC4")
        coat.add(SOOT, 0.95 * smooth(0.031, 0.027, np.hypot(z - cz, y - 0.305)))
    return coat


def paint_intake(some):
    """The right side: four round holes for the pipes of the carburettor."""
    _, y, z = some.place.T
    coat = alloy(some, ALLOY, 263)
    pad = smooth(0.004, -0.004, np.maximum(np.abs(z) - 0.735, np.abs(y - 0.184) - 0.145))
    coat.add(rgb("#B9B6AE"), 0.6 * pad)
    coat.add(SOOT, 0.4 * smooth(0.010, 0.002, np.abs(np.maximum(np.abs(z) - 0.735, np.abs(y - 0.184) - 0.145))))
    for cz in e.CYLINDERS:
        disc(coat, z - cz, y - 0.184, 0.075, 1.0, "#0E0B09")
    return coat


def paint_chambers(some):
    """The lower face: over each cylinder a black hollow with two valves and the spark plug's hole."""
    x, _, z = some.place.T
    coat = machined(some, 264)
    for cz in e.CYLINDERS:
        far = np.hypot(x, z - cz)
        coat.add(SOOT, 0.7 * smooth(0.010, 0.002, np.abs(far - 0.126)))
        coat.add(rgb("#3A2F27"), 0.85 * smooth(0.126, 0.118, far))
        for s, r, code in ((-1, 0.050, "#8E8A80"), (1, 0.044, "#A9764C")):
            disc(coat, x - 0.03, z - cz - s * 0.056, r, 1.0, code)
        disc(coat, x + 0.075, z - cz, 0.018, 1.0, "#0E0B09")
        for s in (-1, 1):
            disc(coat, x - s * 0.19, z - cz, 0.018, 1.0, "#15100D")
    for s in (-1, 1):
        for bz in (-0.69, -0.23, 0.23, 0.69):
            disc(coat, x - s * 0.252, z - bz, 0.030, 1.0, "#0E0B09")
    return coat


def paint_deck(some):
    """The top, wet with oil around the valves, with a dry edge on which the cover will lie."""
    x, _, z = some.place.T
    coat = alloy(some, ALLOY, 265)
    rim = np.maximum(np.abs(x) - 0.185, np.abs(z) - 0.745)
    coat.add(rgb("#B9B6AE"), 0.55 * smooth(0.016, 0.010, np.abs(rim)))
    coat.add(rgb("#3D2A17"), 0.55 * smooth(0.0, -0.03, rim))
    for cz in e.CYLINDERS:
        for s in (-1, 1):
            # The holes through which the rods come up from the camshaft.
            disc(coat, x + 0.130, z - cz - s * 0.07, 0.022, 1.0, "#0E0B09")
    return coat


def paint_rocker(some):
    coat = metal(some, "#6B6C70", 266, rust=0.0, shine=0.4)
    x = some.place[:, 0]
    coat.add(rgb("#D3D1CA"), 0.6 * smooth(0.10, 0.125, np.abs(x + 0.01)) * (np.abs(some.normal[:, 1]) > 0.6))
    return oil(coat, some, 267, 0.4, 0.08)


def paint_spring(some):
    """A coil, with dark gaps between its turns."""
    x, y, z = some.place.T
    coat = metal(some, "#A7A6A1", 268, rust=0.0)
    turn = np.arctan2(z + 0.54 + 0.07, x - 0.105) / math.tau
    return coat.add(rgb("#120E0B"), 0.92 * smooth(0.18, 0.30, np.abs((y / 0.034 + turn) % 1 - 0.5)) * (np.abs(some.normal[:, 1]) < 0.7))


HEAD = {
    "cast": paint_head, "exhaust": paint_exhaust, "intake": paint_intake, "chambers": paint_chambers, "deck": paint_deck,
    "steel": lambda some: metal(some, "#B3B1AB", 269, rust=0.0), "dark": lambda some: oily(some, "#3A3734", 270), "rocker": paint_rocker, "spring": paint_spring,
}

# ---------- the stand ----------


def paint_frame(some):
    """Workshop green, chipped where chains and boots hit it."""
    return enamel(some, "#4C6F58", 271, rust=0.75)


def paint_tray(some):
    x, _, z = some.place.T
    coat = metal(some, "#84868A", 272, rust=0.8)
    pool = 0.33 * (0.7 + 0.6 * clouds(some.place, 0.25, 273)) - np.hypot(x + 0.05, (z - 0.35) * 0.9)
    coat.add(rgb("#1A1109"), 0.85 * (some.normal[:, 1] > 0.9) * smooth(-0.01, 0.01, pool))
    coat.add(rgb("#6E5A41"), 0.4 * (some.normal[:, 1] > 0.9) * smooth(0.012, 0.0, np.abs(pool - 0.012)))
    return coat


STAND = {
    "paint_": paint_frame, "plate": lambda some: metal(some, "#6B6D70", 274, rust=0.8),
    "rubber": lambda some: soft_rubber(some, "#27282A", 275), "hub": lambda some: metal(some, "#8C8B88", 276, rust=0.5), "tray": paint_tray,
}
