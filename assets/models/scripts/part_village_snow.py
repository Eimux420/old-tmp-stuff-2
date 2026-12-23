"""Snow on the small things of the village: the mailbox and the board JOBS."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

from hall import cover
from village_shape import SNOWY, UP, grid, mound


def build():
    caps = mound((-0.92, 4.72, -1.40), (0.92, 5.32, 1.33), 0.34)
    line = ((9.76, -1.12), (9.98, -1.22), (10.26, -0.95), (10.78, 0.05), (10.78, 0.55), (10.26, 1.55), (9.98, 1.82), (9.76, 1.72))
    roof = grid([[Vector((x, y, z)) for x in (5.76, -5.76)] for y, z in line], SNOWY, UP)
    for s in (-1, 1):
        # The snow is a little hollow below, where the roof is.
        roof += cover([Vector((s * 5.76, y, z)) for y, z in (*line, (10.37, 0.3))], (s, 0, 0), [SNOWY], base=9.7)
    return {"mailbox_snow": {"meshes": {"Snow": caps}}, "job_board_snow": {"meshes": {"Snow": roof}}}
