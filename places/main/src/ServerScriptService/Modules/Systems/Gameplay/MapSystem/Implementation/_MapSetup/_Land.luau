--!strict

const Ground = require("./_Ground")
const Ice = require("../../SystemPackage/Ice")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const Shapes = require("../../SystemPackage/Shapes")
const TerrainWriter = require("../../SystemPackage/TerrainWriter")

const VOXEL, CHUNK = TerrainWriter.Voxel, TerrainWriter.Chunk
-- Studs along the side of one piece of land
const TILE = VOXEL * CHUNK
-- Land is built around everything that is closer than this to a road, a plot or
-- the village. The hills hide its edge.
const REACH = 520
-- The ice goes on without land under it, so the lake has no edge either.
const ICE_REACH = 1300
const SHEET = 64
const WALL = Vector3.new(4, 400, TILE)
const SIDES = { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }

--[[
	The land itself: the terrain, the ice on the lake, and invisible walls that
	keep everybody on it.
]]
local Module = {}

Module.Tile = TILE

export type Tile = Vector3

local tiles: { Tile } = {}
local isLand: { [Tile]: boolean } = {}

local function middleOf(tile: Tile): Vector2
	return TILE * Vector2.new(tile.X + 0.5, tile.Z + 0.5)
end

local function plan()
	local least, most = Vector2.one * math.huge, -Vector2.one * math.huge
	for _, road in MapCatalog.Roads do
		for _, point in road.Points do
			least, most = least:Min(point), most:Max(point)
		end
	end
	local from, to = least - REACH * Vector2.one, most + REACH * Vector2.one
	for column = from.X // TILE, to.X // TILE do
		for row = from.Y // TILE, to.Y // TILE do
			local tile = Vector3.new(column, 0, row)
			if Ground.getDistance(middleOf(tile)) < REACH then
				table.insert(tiles, tile)
				isLand[tile] = true
			end
		end
	end
	local village = MapCatalog.Village.Middle
	table.sort(tiles, function(a: Tile, b: Tile): boolean
		return (middleOf(a) - village).Magnitude < (middleOf(b) - village).Magnitude
	end)
end
plan()

-- Every piece of land, the village's first. A tile counts pieces to the east
-- (X) and to the south (Z).
function Module.getTiles(): { Tile }
	return tiles
end

function Module.isOnLand(place: Vector2): boolean
	return isLand[Vector3.new(place.X // TILE, 0, place.Y // TILE)] == true
end

--[[
	Writes the pieces of land from the first to the last number into the
	terrain, and calls rest between two of them.
]]
function Module.write(first: number, last: number, rest: () -> ())
	for number = first, math.min(last, #tiles) do
		local tile = tiles[number]
		local corner = TILE * Vector2.new(tile.X, tile.Z)
		TerrainWriter.write(corner, CHUNK, CHUNK, MapCatalog.Water, function(column, row)
			return Ground.read(corner + VOXEL * Vector2.new(column + 0.5, row + 0.5))
		end)
		rest()
	end
	TerrainWriter.styleWater()
end

local function hasWater(middle: Vector2, size: number): boolean
	for east = -1, 1 do
		for south = -1, 1 do
			if Ground.getInland(middle + size / 2 * Vector2.new(east, south)) < 4 then
				return true
			end
		end
	end
	return false
end

function Module.layIce(parent: Instance)
	local ice = Shapes.folder(parent, "LakeIce")
	local function lay(middle: Vector2, size: number)
		if hasWater(middle, size) then
			Ice.lay(ice, Vector3.new(middle.X, MapCatalog.Ice, middle.Y), size, middle)
		end
	end
	local lake = MapCatalog.Lake
	local from, to = lake.Middle - lake.Radius, lake.Middle + lake.Radius
	for column = from.X // TILE, to.X // TILE do
		for row = from.Y // TILE, to.Y // TILE do
			local tile = Vector3.new(column, 0, row)
			local middle = middleOf(tile)
			if isLand[tile] then
				for east = -1.5, 1.5 do
					for south = -1.5, 1.5 do
						lay(middle + SHEET * Vector2.new(east, south), SHEET)
					end
				end
			elseif Ground.getDistance(middle) < ICE_REACH and Ground.getInland(middle) < -TILE then
				lay(middle, TILE)
			end
		end
	end
	ice:AddTag(SeasonSharedService.Tags.Winter.Things)
end

function Module.buildWalls(parent: Instance)
	local walls = Shapes.folder(parent, "Edge")
	for _, tile in tiles do
		for _, side in SIDES do
			if not isLand[tile + side] then
				local middle = middleOf(tile)
				local wall = Shapes.box(
					walls,
					"Wall",
					WALL,
					CFrame.new(middle.X, WALL.Y / 2 - 30, middle.Y)
						* CFrame.fromMatrix(Vector3.zero, side, Vector3.yAxis)
						* CFrame.new(TILE / 2 - WALL.X / 2, 0, 0),
					Color3.new()
				)
				wall.Transparency = 1
				wall.CastShadow = false
				wall.CanQuery = false
			end
		end
	end
end

return Module
