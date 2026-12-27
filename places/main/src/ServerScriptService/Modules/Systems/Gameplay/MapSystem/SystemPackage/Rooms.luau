--!strict

const DoorServerService = require("./DoorServerService")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const Shapes = require("./Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

const WHITE = rgb(238, 236, 228)
const PLASTER = rgb(226, 220, 206)
const BOARDS = rgb(134, 100, 70)
const DOOR = rgb(72, 54, 42)
const BULB = rgb(255, 226, 180)
const GLASS = rgb(255, 226, 150)

const WALL = 1
-- Wide and high enough for a player with a wheel, and for a camera behind them
const DOORWAY = Vector2.new(5, 7.6)
-- Studs of air around a shut leaf. The finished door is as big as its leaf, so with
-- more than this a gap shows.
const AIR = { Side = 0.02, Over = 0.04, Under = 0.06 }
-- One lamp lights so many studs of a room's width.
const LAMP_GAP = 30
const LAMP_RANGE = 40

--[[
	The inside of a house that players can go into: one empty room behind a
	door in the middle of the front, with lamps and windows. What stands in it
	comes from whoever the house belongs to.
]]
local Module = {}

-- How high the floor is above the ground. The step outside is as high.
Module.FloorHeight = 0.6
-- How thick the ceiling is. It reaches to the top of the walls.
Module.CeilingThickness = 0.4

local function buildWalls(model: Model, size: Vector3, colour: Color3, place: CFrame)
	local function wall(extent: Vector3, middle: Vector3)
		Shapes.box(model, "Wall", extent, place * CFrame.new(middle), colour, Material.WoodPlanks)
	end
	local top = Module.FloorHeight + DOORWAY.Y
	local back = (size.Z - WALL) / 2
	local beside = (size.X - DOORWAY.X) / 2
	wall(Vector3.new(size.X, size.Y, WALL), Vector3.new(0, size.Y / 2, back))
	for _, side in { -1, 1 } do
		wall(
			Vector3.new(WALL, size.Y, size.Z - 2 * WALL),
			Vector3.new(side * (size.X - WALL) / 2, size.Y / 2, 0)
		)
		wall(
			Vector3.new(beside, size.Y, WALL),
			Vector3.new(side * (DOORWAY.X + beside) / 2, size.Y / 2, -back)
		)
	end
	wall(Vector3.new(DOORWAY.X, size.Y - top, WALL), Vector3.new(0, (size.Y + top) / 2, -back))
end

-- The wood around the doorway stands out of the wall on both sides.
local function buildFrame(model: Model, doorway: CFrame)
	local depth = WALL + 0.3
	for _, side in { -1, 1 } do
		Shapes.box(
			model,
			"DoorFrame",
			Vector3.new(0.5, DOORWAY.Y, depth),
			doorway * CFrame.new(side * (DOORWAY.X / 2 + 0.2), DOORWAY.Y / 2, 0),
			WHITE,
			Material.Wood
		)
	end
	Shapes.box(
		model,
		"DoorFrame",
		Vector3.new(DOORWAY.X + 0.9, 0.5, depth),
		doorway * CFrame.new(0, DOORWAY.Y + 0.2, 0),
		WHITE,
		Material.Wood
	)
	Shapes.box(
		model,
		"DoorSill",
		Vector3.new(DOORWAY.X, 0.3, depth),
		doorway * CFrame.new(0, -0.1, 0),
		BOARDS,
		Material.Wood
	)
end

local function buildDoor(model: Model, doorway: CFrame, id: string)
	local size = Vector3.new(DOORWAY.X - 2 * AIR.Side, DOORWAY.Y - AIR.Over - AIR.Under, 0.3)
	local leaf = Shapes.box(
		model,
		"DoorLeaf",
		size,
		doorway * CFrame.new(0, AIR.Under + size.Y / 2, 0),
		DOOR,
		Material.Wood
	)
	local hinge = Instance.new("Attachment")
	hinge.Name = "Hinge"
	hinge.Position = Vector3.new(size.X / 2, 0, 0)
	hinge.Parent = leaf
	DoorServerService:Add({ Id = id, Leaves = { leaf } })
end

local function buildWindows(model: Model, size: Vector3, place: CFrame)
	for _, side in { -1, 1 } do
		for _, face in { 0, math.pi } do
			local at = place
				* CFrame.Angles(0, face, 0)
				* CFrame.new(side * size.X * 0.31, size.Y * 0.52, WALL - size.Z / 2)
			Shapes.box(model, "Frame", Vector3.new(4.4, 4.4, 0.2), at, WHITE)
			local pane = Shapes.box(
				model,
				"Window",
				Vector3.new(3.6, 3.6, 0.2),
				at * CFrame.new(0, 0, 0.1),
				GLASS,
				Material.Neon
			)
			pane.CastShadow = false
		end
	end
end

local function buildLamps(model: Model, size: Vector3, place: CFrame)
	local count = math.max(1, math.floor(size.X / LAMP_GAP))
	for number = 1, count do
		local across = (number - (count + 1) / 2) * size.X / count
		local cord = place * CFrame.new(across, size.Y - 1, 0)
		Shapes.box(model, "Cord", Vector3.new(0.1, 2, 0.1), cord, WHITE)
		local lamp = Shapes.ball(
			model,
			"Lamp",
			Vector3.one,
			cord * CFrame.new(0, -1.4, 0),
			BULB,
			Material.Neon
		)
		lamp.CastShadow = false
		local light = Instance.new("PointLight")
		light.Range = LAMP_RANGE
		light.Brightness = 1.2
		light.Color = BULB
		-- Only the lights of a player's own car throw shadows (file 04, section
		-- 8.4). So these shine through the walls, onto the snow around the house.
		light.Shadows = false
		light.Parent = lamp
	end
end

-- Nobody sees or feels it. It keeps the rain and the snow out, and says how light it
-- is in there at night.
local function fillRoom(model: Model, size: Vector3, place: CFrame)
	local room = Shapes.box(model, "Room", size, place * CFrame.new(0, size.Y / 2, 0), WHITE)
	room.Transparency = 1
	room.CanCollide = false
	room.CanQuery = false
	room.CastShadow = false
	room:SetAttribute(SeasonSharedService.RoomLightAttribute, SeasonSharedService.LampLight)
	room:AddTag(SeasonSharedService.RoomTag)
end

--[[
	Builds the walls of a house of this size and what is between them, with a
	door of this id. Answers the floor. Its middle is the middle of the room, and
	its front looks to the door.
]]
function Module.build(
	model: Model,
	size: Vector3,
	colour: Color3,
	place: CFrame,
	doorId: string
): Part
	buildWalls(model, size, colour, place)
	local doorway = place * CFrame.new(0, Module.FloorHeight, (WALL - size.Z) / 2)
	buildFrame(model, doorway)
	buildDoor(model, doorway, doorId)
	buildWindows(model, size, place)
	buildLamps(model, size, place)
	fillRoom(model, size, place)
	Shapes.box(
		model,
		"Ceiling",
		Vector3.new(size.X - 2 * WALL, Module.CeilingThickness, size.Z - 2 * WALL),
		place * CFrame.new(0, size.Y - Module.CeilingThickness / 2, 0),
		PLASTER
	)
	return Shapes.box(
		model,
		"Floor",
		Vector3.new(size.X - 0.2, 0.4, size.Z - 0.2),
		place * CFrame.new(0, Module.FloorHeight - 0.2, 0),
		BOARDS,
		Material.WoodPlanks
	)
end

return Module
