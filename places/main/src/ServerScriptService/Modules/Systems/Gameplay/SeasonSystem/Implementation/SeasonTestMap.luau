--!strict
--!native
--!optimize 2

const GroundCatalog = require("../SystemPackage/GroundCatalog")

export type Path = {
	-- The ground it is made of, by its id in GroundCatalog
	Ground: string,
	Width: number,
	Points: { Vector2 },
}

-- A place on a path, and the way the path goes there.
export type Step = { Place: Vector2, Way: Vector2 }

-- The ground of the whole map in cells of one terrain voxel, row by row from
-- the north-west corner.
export type Plan = {
	-- Cells along one side
	Side: number,
	-- The number of each cell's terrain slot, one byte a cell
	Slots: buffer,
	-- The height of the ground, one 32-bit float a cell
	Heights: buffer,
}

const VOXEL = 4
-- The ground lies this far under the top of the ramp's slabs.
const RAMP_BED = 0.7
-- Roblox's own slots, for the bottom of the lake
const SAND_SLOT = 6
const MUD_SLOT = 12

--[[
	Where everything on the season test's map is (file 06, section 13.3). A
	place is a Vector2 in studs from the middle of the map: x goes east and y
	south, so y is the z of the world. The lake fills the west half.
]]
local Module = {}

-- West of the other tests, further than a device loads the world from there
Module.Middle = Vector3.new(-2400, 0, 0)
-- The map reaches this far to all four sides, and a ridge behind it keeps
-- everybody on it.
Module.Half = 1200
Module.Ridge = 64
Module.Water = 0
Module.Bed = -18
Module.Land = 5
Module.IceSize = 40
-- The top of the ice, high enough to cover the water
Module.Ice = 1

Module.Paths = {
	LoopRoad = {
		Ground = "LoopRoad",
		Width = 30,
		Points = {
			Vector2.new(300, -735),
			Vector2.new(345, -560),
			Vector2.new(312, -340),
			Vector2.new(285, -100),
			Vector2.new(300, 120),
			Vector2.new(335, 330),
			Vector2.new(305, 540),
			Vector2.new(318, 735),
		},
	},
	-- Up the shore from the yard and back to the loop road
	FarmLane = {
		Ground = "Lane",
		Width = 18,
		Points = {
			Vector2.new(140, -50),
			Vector2.new(122, -180),
			Vector2.new(96, -310),
			Vector2.new(135, -430),
			Vector2.new(228, -500),
			Vector2.new(330, -505),
		},
	},
	-- From the yard to the top of the ramp
	RampDrive = {
		Ground = "Lane",
		Width = 18,
		Points = { Vector2.new(42, 21), Vector2.new(74, 21) },
	},
	YardDrive = {
		Ground = "Lane",
		Width = 18,
		Points = { Vector2.new(170, 14), Vector2.new(230, 20), Vector2.new(290, 14) },
	},
	BogTrack = {
		Ground = "BogTrack",
		Width = 14,
		Points = {
			Vector2.new(342, -585),
			Vector2.new(440, -632),
			Vector2.new(540, -612),
			Vector2.new(636, -645),
		},
	},
	VillageStreet = {
		Ground = "VillageStreet",
		Width = 26,
		Points = {
			Vector2.new(322, 250),
			Vector2.new(440, 260),
			Vector2.new(580, 250),
			Vector2.new(710, 260),
		},
	},
	FactoryRoad = {
		Ground = "FactoryRoad",
		Width = 26,
		Points = { Vector2.new(710, 260), Vector2.new(790, 254), Vector2.new(870, 260) },
	},
	DerelictLane = {
		Ground = "DerelictLane",
		Width = 14,
		Points = { Vector2.new(312, 470), Vector2.new(420, 492), Vector2.new(515, 550) },
	},
	GravelTrack = {
		Ground = "GravelTrack",
		Width = 24,
		Points = {},
	},
	TrackDrive = {
		Ground = "Lane",
		Width = 14,
		Points = { Vector2.new(236, 620), Vector2.new(275, 612), Vector2.new(310, 612) },
	},
} :: { [string]: Path }

-- A ring in the fields south of the yard
const TRACK = { Middle = Vector2.new(165, 620), Radius = Vector2.new(72, 118), Points = 16 }
for index = 0, TRACK.Points do
	local turn = 2 * math.pi * index / TRACK.Points
	Module.Paths.GravelTrack.Points[index + 1] = TRACK.Middle
		+ TRACK.Radius * Vector2.new(math.cos(turn), math.sin(turn))
end

-- The stretch of farm lane that can turn to mud, in parts of its length
Module.MuddyFrom = 0.3
Module.MuddyTo = 0.55

Module.Yard = { From = Vector2.new(66, -56), To = Vector2.new(196, 66) }
Module.Jetty = { From = Vector2.new(-62, -36), To = Vector2.new(18, -28), Top = 3 }
-- Down from the yard onto the ice, and on under the water
Module.Ramp = {
	From = Vector2.new(-52, 12),
	To = Vector2.new(40, 30),
	-- Where it comes out at the top of the ice
	Edge = -8,
	Foot = -5,
}
const BOG = { Middle = Vector2.new(545, -640), Radius = Vector2.new(185, 118) }
const FORESTS = {
	{ Middle = Vector2.new(570, -330), Radius = Vector2.new(170, 120) },
	{ Middle = Vector2.new(610, 30), Radius = Vector2.new(170, 110) },
	{ Middle = Vector2.new(680, 660), Radius = Vector2.new(190, 120) },
	{ Middle = Vector2.new(170, -690), Radius = Vector2.new(110, 90) },
}
-- Behind these lines the forest goes on to the edge of the map, and rises.
const FOREST_EAST = 930
const FOREST_NORTH_SOUTH = 850

-- 0 up to 0, 1 from 1 on, and a soft curve between them.
local function smooth(t: number): number
	local part = math.clamp(t, 0, 1)
	return part * part * (3 - 2 * part)
end

function Module.toMap(position: Vector3): Vector2
	return Vector2.new(position.X - Module.Middle.X, position.Z - Module.Middle.Z)
end

function Module.toWorld(place: Vector2, height: number): Vector3
	return Vector3.new(place.X + Module.Middle.X, height, place.Y + Module.Middle.Z)
end

-- How far east the water reaches here. The ice ends at 0, so the beach always
-- covers its edge.
function Module.getShore(south: number): number
	return -16 + 14 * math.clamp(2 * math.noise(south / 150, 3.7), -1, 0.7)
end

-- The top of the ramp at a place along it.
function Module.getRampHeight(east: number): number
	local ramp = Module.Ramp
	if east < ramp.Edge then
		local part = (east - ramp.From.X) / (ramp.Edge - ramp.From.X)
		return ramp.Foot + (Module.Ice - ramp.Foot) * part
	end
	local part = (east - ramp.Edge) / (ramp.To.X - ramp.Edge)
	return Module.Ice + (Module.Land - Module.Ice) * part
end

local function getHeight(east: number, south: number): number
	local inland = east - Module.getShore(south)
	local height: number
	if inland < 0 then
		height = Module.Water + (Module.Bed - Module.Water) * smooth(-inland / 70)
	else
		height = Module.Water + (Module.Land - Module.Water) * smooth(inland / 40)
		local rise = smooth(
			math.max((east - FOREST_EAST - 30) / 220, (math.abs(south) - FOREST_NORTH_SOUTH) / 260)
		)
		if rise > 0 then
			height += rise * (22 + 34 * (0.5 + math.noise(east / 190, south / 190, 7.3)))
		end
	end
	local ramp = Module.Ramp
	if
		east > ramp.From.X - 4
		and east < ramp.To.X
		and south > ramp.From.Y - 4
		and south < ramp.To.Y + 4
	then
		height = math.min(height, Module.getRampHeight(east) - RAMP_BED)
	end
	-- The ridge starts under the outermost ice, so no gap is left beside it.
	local outside = math.max(math.abs(east), math.abs(south)) - (Module.Half - 24)
	if outside > 0 then
		local ridge = 26 + 10 * math.noise(east / 60, south / 60)
		height += math.max(ridge - height, 0) * smooth(outside / 50)
	end
	return height
end

-- The height of the ground at a place, without what is built on it.
function Module.getHeight(place: Vector2): number
	return getHeight(place.X, place.Y)
end

local function isInside(place: Vector2, area: { From: Vector2, To: Vector2 }): boolean
	return place.X >= area.From.X
		and place.X <= area.To.X
		and place.Y >= area.From.Y
		and place.Y <= area.To.Y
end

--[[
	Whether something at this position stands on the lake: on its ice, in the
	water, or on the part of the ramp that the water covers. The jetty is no
	lake, because it stands all year.
]]
function Module.isOnLake(position: Vector3): boolean
	local place = Module.toMap(position)
	if math.max(math.abs(place.X), math.abs(place.Y)) > Module.Half + Module.Ridge then
		return false
	end
	if Module.getHeight(place) >= Module.Water then
		return false
	end
	return not (isInside(place, Module.Jetty) and position.Y > Module.Jetty.Top)
end

-- Whether a position is anywhere on the map or above it.
function Module.isOnMap(position: Vector3): boolean
	local place = Module.toMap(position)
	return math.max(math.abs(place.X), math.abs(place.Y)) <= Module.Half + Module.Ridge
end

--[[
	The places along a path, about gap studs apart, on a smooth curve through
	its points.
]]
function Module.walk(path: Path, gap: number): { Step }
	local points = path.Points
	local steps: { Step } = {}
	for index = 1, #points - 1 do
		local from, to = points[index], points[index + 1]
		local before = points[index - 1] or from
		local after = points[index + 2] or to
		local count = math.max(math.round((to - from).Magnitude / gap), 1)
		for number = 0, if index == #points - 1 then count else count - 1 do
			local t = number / count
			-- A Catmull-Rom curve, and the way it goes
			local place = 0.5
				* (
					2 * from
					+ (to - before) * t
					+ (2 * before - 5 * from + 4 * to - after) * t ^ 2
					+ (3 * from - before - 3 * to + after) * t ^ 3
				)
			local way = 0.5
				* (
					(to - before)
					+ 2 * (2 * before - 5 * from + 4 * to - after) * t
					+ 3 * (3 * from - before - 3 * to + after) * t ^ 2
				)
			table.insert(steps, { Place = place, Way = way.Unit })
		end
	end
	return steps
end

function Module.getLength(path: Path): number
	local steps = Module.walk(path, 5)
	local length = 0
	for index = 2, #steps do
		length += (steps[index].Place - steps[index - 1].Place).Magnitude
	end
	return length
end

local function isInEllipse(place: Vector2, area: { Middle: Vector2, Radius: Vector2 }): boolean
	-- An uneven edge, by up to a fifth
	local edge = 1 + 0.4 * math.noise(place.X / 45, place.Y / 45, 1.9)
	return ((place - area.Middle) / area.Radius).Magnitude < edge
end

local function isForest(place: Vector2): boolean
	local edge = 60 * math.noise(place.X / 70, place.Y / 70, 5.1)
	if place.X > FOREST_EAST + edge or math.abs(place.Y) > FOREST_NORTH_SOUTH + edge then
		return true
	end
	for _, forest in FORESTS do
		if isInEllipse(place, forest) then
			return true
		end
	end
	return false
end

local function slotOf(id: string): number
	local ground = GroundCatalog.getById(id)
	assert(ground, `{id} is no ground`)
	return ground.Slot
end

-- The number of the cell that a place lies in, from 0, or nil outside the map.
local function cellOf(side: number, place: Vector2): number?
	local reach = Module.Half + Module.Ridge
	local column = math.floor((place.X + reach) / VOXEL)
	local row = math.floor((place.Y + reach) / VOXEL)
	if math.min(column, row) < 0 or math.max(column, row) >= side then
		return nil
	end
	return row * side + column
end

-- Paints a path's ground over what lies there, between two parts of its length.
local function paint(plan: Plan, path: Path, slot: number, from: number, to: number)
	local steps = Module.walk(path, 3)
	local reach = path.Width / 2
	for index = math.floor(from * #steps) + 1, math.ceil(to * #steps) do
		local middle = steps[index].Place
		for east = -reach, reach, 2 do
			for south = -reach, reach, 2 do
				local cell = if east * east + south * south <= reach * reach
					then cellOf(plan.Side, middle + Vector2.new(east, south))
					else nil
				if cell then
					buffer.writeu8(plan.Slots, cell, slot)
				end
			end
		end
	end
end

--[[
	Works out the ground of the whole map. It takes a fraction of a second, so
	it is asked for once, when the map is built.
]]
function Module.plan(): Plan
	local reach = Module.Half + Module.Ridge
	local side = 2 * reach / VOXEL
	local plan: Plan = {
		Side = side,
		Slots = buffer.create(side * side),
		Heights = buffer.create(4 * side * side),
	}
	local shore, field = slotOf("Shore"), slotOf("Field")
	local forest, bog = slotOf("ForestFloor"), slotOf("Bog")
	for row = 0, side - 1 do
		local south = (row + 0.5) * VOXEL - reach
		local shoreHere = Module.getShore(south)
		for column = 0, side - 1 do
			local east = (column + 0.5) * VOXEL - reach
			local place = Vector2.new(east, south)
			local height = getHeight(east, south)
			local slot = field
			if height < Module.Water then
				slot = if height > Module.Bed / 2 then SAND_SLOT else MUD_SLOT
			elseif isForest(place) and east > 60 or height > Module.Land + 1 then
				slot = forest
			elseif east - shoreHere < 34 then
				slot = shore
			elseif isInEllipse(place, BOG) then
				slot = bog
			end
			local cell = row * side + column
			buffer.writeu8(plan.Slots, cell, slot)
			buffer.writef32(plan.Heights, 4 * cell, height)
		end
	end

	local yard = Module.Yard
	for east = yard.From.X, yard.To.X, VOXEL do
		for south = yard.From.Y, yard.To.Y, VOXEL do
			local cell = cellOf(side, Vector2.new(east, south))
			if cell then
				buffer.writeu8(plan.Slots, cell, slotOf("Lane"))
			end
		end
	end
	for _, name in
		{
			"DerelictLane",
			"BogTrack",
			"TrackDrive",
			"RampDrive",
			"GravelTrack",
			"FarmLane",
			"YardDrive",
			"VillageStreet",
			"FactoryRoad",
			"LoopRoad",
		}
	do
		local path = Module.Paths[name]
		paint(plan, path, slotOf(path.Ground), 0, 1)
	end
	local lane = Module.Paths.FarmLane
	paint(plan, lane, slotOf("MuddyLane"), Module.MuddyFrom, Module.MuddyTo)
	return plan
end

-- The number of the terrain slot at a place, or nil outside the map.
function Module.getSlot(plan: Plan, place: Vector2): number?
	local cell = cellOf(plan.Side, place)
	return if cell then buffer.readu8(plan.Slots, cell) else nil
end

return Module
