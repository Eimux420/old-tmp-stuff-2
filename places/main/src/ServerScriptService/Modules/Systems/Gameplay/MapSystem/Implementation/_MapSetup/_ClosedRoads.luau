--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const Ground = require("./_Ground")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const Roads = require("../../SystemPackage/Roads")
const Roadside = require("./_Roadside")
const Shapes = require("../../SystemPackage/Shapes")
const buildSign = require("../../SystemPackage/buildSign")

const SNOW = Color3.fromRGB(236, 242, 249)

-- All of these are studs from the middle of the road that it leaves.
const SIGN_AT = 32
const WALL_AT = 44
const POLES_AT = { 38, 72, 106, 140 }
const FOREST_AT = 180
-- Studs from the middle of the side road to its poles, and to the first tree
const TO_POLE = 11
const TO_TREE = 24
const WALL_LENGTH = 34
-- The finished wall is made for the ends of the loop road, 150 long. Here is a
-- smaller one, with its front where the plain heap has it.
const WALL_SCALE = Vector3.new(WALL_LENGTH / 150, 0.4, 0.4)
const WALL_FRONT = 40.5
-- The sign stands beside the opening, turned to whoever drives to the village.
const SIGN_ASIDE = 19
const SIGN_TURN = math.rad(55)

--[[
	The side roads that nobody has ploughed yet: a gap in the forest with marker
	poles leading into it, a heap of snow, and a sign. The places they go to come
	with later pieces of the map.
]]
local Module = {}

local function toFlat(place: Vector3): Vector2
	return Vector2.new(place.X, place.Z)
end

-- Where a side road begins, and which way it goes
local function getStart(closed: MapCatalog.ClosedRoad): (Vector2, Vector2)
	local spot = Roads.at(closed.Road, closed.Along)
	return spot.Place, (toFlat(Ground.beside(spot, closed.Side, 1)) - spot.Place).Unit
end

-- Whether a place is on a closed side road, so that no tree may stand there
function Module.covers(place: Vector2): boolean
	for _, closed in MapCatalog.ClosedRoads do
		local start, out = getStart(closed)
		local offset = place - start
		local along = offset:Dot(out)
		if along > 0 and along < FOREST_AT and math.abs(offset:Cross(out)) < TO_TREE then
			return true
		end
	end
	return false
end

function Module.build(parent: Instance)
	local folder = Shapes.folder(parent, "ClosedRoads")
	local wall = Finished.copier("snow_wall")
	for _, closed in MapCatalog.ClosedRoads do
		local start, out = getStart(closed)
		local across = Vector2.new(-out.Y, out.X)
		local function at(off: number): CFrame
			return CFrame.lookAlong(Ground.toWorld(start + off * out), Vector3.new(out.X, 0, out.Y))
		end
		local road = Instance.new("Model")
		road.Name = closed.Name
		for _, off in POLES_AT do
			for _, side in { -1, 1 } do
				Roadside.buildPole(
					road,
					Ground.toWorld(start + off * out + side * TO_POLE * across)
				)
			end
		end
		for _, bank in { { 0, 0, 9 }, { 5, 1.5, 11 } } do
			local heap = Shapes.bar(
				road,
				"SnowWall",
				WALL_LENGTH,
				bank[3],
				at(WALL_AT + bank[1]) * CFrame.new(0, bank[2], 0),
				SNOW,
				Enum.Material.Snow
			)
			-- Cars still bump into it.
			heap.Transparency = if wall then 1 else 0
		end
		if wall then
			wall(road, at(WALL_FRONT), WALL_SCALE)
		end
		buildSign(
			road,
			"sign_closed",
			"ROAD CLOSED\nSNOW",
			at(SIGN_AT)
				* CFrame.new(closed.Side * SIGN_ASIDE, 0, 0)
				* CFrame.Angles(0, math.pi - closed.Side * SIGN_TURN, 0),
			Vector2.new(20, 6)
		)
		road.Parent = folder
	end
end

return Module
