--!strict
--!native
--!optimize 2

const GroundCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/GroundCatalog"
)
const MapCatalog = require("../../SystemPackage/MapCatalog")
const Roads = require("../../SystemPackage/Roads")

-- Studs between two places where the distance to the roads is worked out
const LATTICE = 32
-- Roblox's own slots, for the bottom of the lake
const SAND_SLOT = 6
const MUD_SLOT = 12

-- The land under the roads goes up and down by at most this much.
const ROLL = 3.5
-- The hills begin this far from a road, and are whole after so much more.
const HILLS_FROM = 80
const HILLS_WHOLE = 260
const SHORE = 34
const BED = -18
-- Studs of packed snow on both sides of the village street
const PAVEMENT = 14
-- From here on trees stand beside a road, give or take
const VERGE = 46

--[[
	How high the land lies and what it is made of, at every place of the map.
	The roads follow the land, so the land under them only rolls.
]]
local Module = {}

-- 0 up to 0, 1 from 1 on, and a soft curve between them.
local function smooth(t: number): number
	local part = math.clamp(t, 0, 1)
	return part * part * (3 - 2 * part)
end

-- Studs from a rectangle, and 0 in it
local function fromBox(place: Vector2, middle: Vector2, size: Vector2): number
	local east = math.max(math.abs(place.X - middle.X) - size.X / 2, 0)
	local south = math.max(math.abs(place.Y - middle.Y) - size.Y / 2, 0)
	return math.sqrt(east * east + south * south)
end

local lattice: { [Vector3]: number } = {}

local function atLattice(column: number, row: number): number
	local key = Vector3.new(column, 0, row)
	local known = lattice[key]
	if known then
		return known
	end
	local place = Vector2.new(column, row) * LATTICE
	local village = MapCatalog.Village
	local distance =
		math.min(Roads.getDistance(place), fromBox(place, village.Middle, village.Size))
	for _, plot in MapCatalog.Plots do
		distance = math.min(distance, fromBox(place, plot.Middle, plot.Size))
	end
	lattice[key] = distance
	return distance
end

-- About how far the nearest road, plot or village is.
function Module.getDistance(place: Vector2): number
	local east, south = place.X / LATTICE, place.Y / LATTICE
	local column, row = math.floor(east), math.floor(south)
	local right, down = east - column, south - row
	local top = atLattice(column, row) * (1 - right) + atLattice(column + 1, row) * right
	local bottom = atLattice(column, row + 1) * (1 - right) + atLattice(column + 1, row + 1) * right
	return top * (1 - down) + bottom * down
end

-- About how far inside an uneven ellipse a place lies. Outside it is negative.
local function inside(place: Vector2, area: MapCatalog.Area, unevenness: number): number
	local offset = place - area.Middle
	local part = (offset / area.Radius).Magnitude
	if part < 0.01 then
		return math.min(area.Radius.X, area.Radius.Y)
	end
	local toEdge = offset.Magnitude * (1 / part - 1)
	return toEdge + unevenness * math.noise(place.X / 90, place.Y / 90, 1.9)
end

-- How far a place is from the shore, over land. On the lake it is negative.
function Module.getInland(place: Vector2): number
	return -inside(place, MapCatalog.Lake, 40)
end

local function getHeight(place: Vector2, distance: number, inland: number): number
	local height = MapCatalog.VillageHeight
		+ ROLL * math.clamp(1.6 * math.noise(place.X / 420, place.Y / 420, 1.3), -1, 1)
	local village = MapCatalog.Village
	local flat = 1 - smooth(fromBox(place, village.Middle, village.Size) / 220)
	height += (MapCatalog.VillageHeight - height) * flat
	for _, plot in MapCatalog.Plots do
		local part = 1 - smooth(fromBox(place, plot.Middle, plot.Size) / 90)
		height += (plot.Height - height) * part
	end
	local rise = smooth((distance - HILLS_FROM) / HILLS_WHOLE) * smooth((inland - 60) / 260)
	if rise > 0 then
		height += rise * (16 + 34 * (0.5 + math.noise(place.X / 190, place.Y / 190, 7.3)))
	end
	if inland < 0 then
		return MapCatalog.Water + (BED - MapCatalog.Water) * smooth(-inland / 90)
	end
	-- The beach lies higher than the ice, so the ice never shows its edge.
	return height + (MapCatalog.Ice + 0.4 - height) * (1 - smooth(inland / 80))
end

-- The height of the ground at a place, without what is built on it.
function Module.getHeight(place: Vector2): number
	return getHeight(place, Module.getDistance(place), Module.getInland(place))
end

function Module.toWorld(place: Vector2, above: number?): Vector3
	return Vector3.new(place.X, Module.getHeight(place) + (above or 0), place.Y)
end

--[[
	A place on the ground so many studs from the middle of a road, on its right
	side for somebody who drives along it (1) or on its left (-1).
]]
function Module.beside(spot: Roads.Spot, side: number, off: number): Vector3
	return Module.toWorld(spot.Place + side * off * Vector2.new(-spot.Way.Y, spot.Way.X))
end

-- Rectangles of trodden snow, each with its middle and half its size
const trodden: { { Middle: CFrame, Half: Vector2 } } = {}

--[[
	Treads the snow down around a middle, so that no grass grows there. It has to
	come before the land is written.
]]
function Module.tread(middle: CFrame, size: Vector2)
	table.insert(trodden, { Middle = middle, Half = size / 2 })
end

local function isTrodden(place: Vector2): boolean
	for _, piece in trodden do
		local offset = piece.Middle:PointToObjectSpace(Vector3.new(place.X, 0, place.Y))
		if math.abs(offset.X) <= piece.Half.X and math.abs(offset.Z) <= piece.Half.Y then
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

const LANE, FIELD, FOREST = slotOf("Lane"), slotOf("Field"), slotOf("ForestFloor")
const SHORE_SLOT, BOG = slotOf("Shore"), slotOf("Bog")
Module.ForestSlot = FOREST

local function getLand(place: Vector2, distance: number, inland: number): number
	if inland < 0 then
		return if inland > -45 then SAND_SLOT else MUD_SLOT
	elseif inland < SHORE then
		return SHORE_SLOT
	end
	if distance < 60 then
		local spot = Roads.find(place)
		if spot then
			return slotOf(spot.Piece.Ground)
		end
		local street = Roads.find(place, PAVEMENT)
		if (street and street.Piece.Ground == "VillageStreet") or isTrodden(place) then
			return LANE
		end
		for _, plot in MapCatalog.Plots do
			if fromBox(place, plot.Middle, plot.Yard) == 0 then
				return LANE
			end
		end
	end
	if inside(place, MapCatalog.Bog, 60) > 0 then
		return BOG
	end
	for _, field in MapCatalog.Fields do
		if inside(place, field, 70) > 0 then
			return FIELD
		end
	end
	local verge = VERGE + 24 * math.noise(place.X / 60, place.Y / 60, 5.1)
	return if distance < verge then FIELD else FOREST
end

-- The height and the terrain slot of the ground at a place.
function Module.read(place: Vector2): (number, number)
	local distance, inland = Module.getDistance(place), Module.getInland(place)
	return getHeight(place, distance, inland), getLand(place, distance, inland)
end

return Module
