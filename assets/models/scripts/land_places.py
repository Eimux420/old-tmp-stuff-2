"""Where the rocks lie on the new land. The same places every time.

A row is the model, x, y and z in studs of the world, its turn around up in degrees, and its size (1 is as built). For a far hill
the last number is only its height.
A rock face looks to the nearest road, with rising ground behind it.
"""

import sys

sys.dont_write_bytecode = True

import functools

import numpy as np

import land_shape as land
import land_today as t

SEED = 1995
BOULDERS = (("boulder_1", 46, 4), ("boulder_2", 34, 7), ("boulder_3", 20, 12), ("boulder_4", 9, 19))
# Model, how many at most, half its width, and how much the ground has to rise behind it
FACES = (("rock_face_2", 7, 23, 3.0), ("rock_face_1", 13, 13, 2.0))


def way_down(x, z):
    """The way to the nearest road, as a step of one stud."""
    e = 6.0
    east, south = t.get_distance(x + e, z) - t.get_distance(x - e, z), t.get_distance(x, z + e) - t.get_distance(x, z - e)
    far = np.maximum(np.hypot(east, south), 1e-6)
    return -east / far, -south / far


@functools.cache
def rocks():
    random = np.random.default_rng(SEED)
    columns = np.array(t.tiles())
    made, taken = [], []

    def free(x, z, far):
        return all(np.hypot(x - a, z - b) > far + c for a, b, c in taken)

    def candidates(count):
        place = (columns[random.integers(0, len(columns), count)] + random.uniform(0, 1, (count, 2))) * t.TILE
        x, z = place.T
        return x, z, t.get_distance(x, z), t.get_inland(x, z), land.on_stream(x, z)[0]

    # Rock faces first: where a hill begins to rise beside a road
    x, z, d, inland, brook = candidates(60000)
    fine = (d > 56) & (d < 84) & (inland > 70) & (brook > 70)
    x, z, d = x[fine], z[fine], d[fine]
    dx, dz = way_down(x, z)
    rise = land.height(x - 44 * dx, z - 44 * dz) - land.height(x, z)
    # The steepest places first, but not only the ones furthest from the road
    order = np.argsort(-rise - random.uniform(0, 9, len(x)))
    for model, most, half, least in FACES:
        count = 0
        for k in order:
            if count == most or rise[k] < least:
                break
            if not free(x[k], z[k], half + 110):
                continue
            # The foot of both ends has to be in the ground.
            along = np.linspace(-half, half, 7)
            foot = land.height(x[k] + along * dz[k], z[k] - along * dx[k])
            if np.ptp(foot) > 0.36 * half:
                continue
            made.append((model, x[k], (foot.min() + foot[3]) / 2, z[k], np.degrees(np.arctan2(-dx[k], -dz[k])), round(random.uniform(0.92, 1.15), 2)))
            taken.append((x[k], z[k], half))
            count += 1
    # Boulders: more of them near the rock faces and on the banks, none on a road, in a yard or in a stream
    x, z, d, inland, brook = candidates(24000)
    steep = np.abs(land.height(x + 8, z) - land.height(x - 8, z)) + np.abs(land.height(x, z + 8) - land.height(x, z - 8))
    fine = (d > 38) & (d < 330) & (inland > 14) & (brook > 20) & (steep < 14) & (random.uniform(0, 1, len(x)) < 0.25 + (d < 120) * 0.75)
    x, z, d = x[fine], z[fine], d[fine]
    k = 0
    for model, count, wide in BOULDERS:
        while count:
            if d[k] > 34 + wide and free(x[k], z[k], wide * 0.8 + 3):
                size = round(random.uniform(0.8, 1.25), 2)
                around = [land.height(x[k] + a * wide * 0.4, z[k] + b * wide * 0.4) for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1))]
                made.append((model, x[k], (float(min(around)) + float(around[0])) / 2, z[k], random.uniform(0, 360), size))
                taken.append((x[k], z[k], wide / 2))
                count -= 1
            k += 1
    return [(m, round(float(a), 1), round(float(b), 2), round(float(c), 1), round(float(turn) % 360, 1), s) for m, a, b, c, turn, s in made]


# The far hills stand around the whole map of file 03, 8000 x 6000 studs, so they can stay when the map grows.
HILLS = 18
AROUND = (4900, 3950)


def hills():
    """The ridges in a ring, each a little in front of the next one. Over the lake the high bare ones stand."""
    turns = np.linspace(0, 2 * np.pi, 4001)
    ring = np.stack([4000 + AROUND[0] * np.sin(turns), 3000 + AROUND[1] * np.cos(turns)], 1)
    along = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(ring, axis=0).T))])
    made = []
    for k in range(HILLS):
        part = np.interp((k + 0.5) / HILLS * along[-1], along, turns)
        east, north = 4000 + (AROUND[0] + 130 * (k % 2)) * np.sin(part), 3000 + (AROUND[1] + 130 * (k % 2)) * np.cos(part)
        x, z = t.at(east, north)
        # The way square to the ring, back to the map
        way = np.array((-np.sin(part) / AROUND[0], np.cos(part) / AROUND[1]))
        far_north = north > 3600
        model = ("hills_2", "hills_3")[k % 2] if far_north else ("hills_1", "hills_3", "hills_1", "hills_2")[k % 4]
        # Only the height grows, because a mesh in Roblox can't be longer than 2048 studs.
        size = (1.9, 1.7)[k % 2] if far_north else (1.5, 1.35, 1.6, 1.3)[k % 4]
        made.append((model, round(float(x), 1), 0.0, round(float(z), 1), round(float(np.degrees(np.arctan2(-way[0], -way[1]))) % 360, 1), size))
    return made


if __name__ == "__main__":
    from collections import Counter

    print(Counter(r[0] for r in rocks()))
    print(*[r for r in rocks() if "face" in r[0]], sep="\n")
