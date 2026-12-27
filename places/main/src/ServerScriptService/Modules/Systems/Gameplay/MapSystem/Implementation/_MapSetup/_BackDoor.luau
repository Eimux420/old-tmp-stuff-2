--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const Logs = require("../../SystemPackage/Logs")
const MapSharedService = require("../../SystemPackage/MapSharedService")
const Rooms = require("../../SystemPackage/Rooms")
const Shapes = require("../../SystemPackage/Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

const WOOD = rgb(94, 72, 52)
const DOOR_WOOD = rgb(112, 74, 48)
const IRON = rgb(60, 64, 70)
const STONE = rgb(150, 152, 156)

const DOOR = Vector3.new(4.8, 7.4, 0.4)
-- The doors of the houses in the village
const DOOR_MODEL = "home_door"
const STEP = Vector3.new(6, Rooms.FloorHeight, 2.4)
const LAMP = Vector3.new(0.7, 0.8, 0.7)
const LAMP_RANGE = 26

const RACK_MODEL = "log_rack"
-- Along the wall there is room for so many logs beside each other.
const RACK_LOGS = 8
const BED_HEIGHT = 0.6
const POST_HEIGHT, POST_WIDTH = 4.2, 0.45
-- Studs from the middle of the door to the middle of the rack
const RACK_ASIDE = 9.5

--[[
	Mirja's back door on the side wall of the shop, with a lamp over it, and beside it the
	rack where people put the logs that they bring her. Nobody goes through this door.
]]
local Module = {}

local function buildDoor(parent: Model, place: CFrame)
	local middle = place * CFrame.new(0, Rooms.FloorHeight + DOOR.Y / 2, -DOOR.Z / 2)
	local leaf = Shapes.box(parent, "BackDoor", DOOR, middle, DOOR_WOOD, Material.Wood)
	Finished.put({
		Name = DOOR_MODEL,
		At = middle,
		Parent = parent,
		Blocks = { leaf } :: { Instance },
	})
	local step = place * CFrame.new(0, STEP.Y / 2, -STEP.Z / 2)
	Shapes.box(parent, "Step", STEP, step, STONE, Material.Concrete)
	local head = Shapes.box(
		parent,
		"BackLamp",
		LAMP,
		place * CFrame.new(0, Rooms.FloorHeight + DOOR.Y + 1.4, -LAMP.Z / 2),
		IRON
	)
	-- The clock switches it on with the street lamps.
	local light = Instance.new("PointLight")
	light.Enabled = false
	light.Range = LAMP_RANGE
	light.Brightness = 1.6
	light.Color = rgb(255, 214, 150)
	light.Parent = head
	head:AddTag(MapSharedService.StreetLampTag)
end

-- The jobs put the logs on it. Its bed looks away from the wall, as the door does.
local function buildRack(parent: Instance, place: CFrame)
	local rack = Instance.new("Model")
	rack.Name = "LogRack"
	local width = RACK_LOGS * Logs.Width
	local bed = Vector3.new(width, 0.3, 0.8 * Logs.Length)
	rack.PrimaryPart = Shapes.box(
		rack,
		"Bed",
		bed,
		place * CFrame.new(0, BED_HEIGHT - bed.Y / 2, 0),
		WOOD,
		Material.Wood
	)
	for _, side in { -1, 1 } do
		for _, back in { -1, 1 } do
			local across = side * (width + POST_WIDTH) / 2
			local foot = place * CFrame.new(across, 0, 0.35 * back * Logs.Length)
			Shapes.box(
				rack,
				"Post",
				Vector3.new(POST_WIDTH, POST_HEIGHT, POST_WIDTH),
				foot * CFrame.new(0, POST_HEIGHT / 2, 0),
				WOOD,
				Material.Wood
			)
		end
	end
	if FinishedBody.has(RACK_MODEL) then
		FinishedBody.cover(rack:GetChildren())
		FinishedBody.stand(RACK_MODEL, place, rack)
	end
	rack.Parent = parent
end

--[[
	Builds both at a wall. place is on the ground at the foot of the wall, in the middle of
	the door, and looks away from the wall. The rack is to its right.
]]
function Module.build(parent: Instance, place: CFrame)
	local door = Instance.new("Model")
	door.Name = "ShopBackDoor"
	buildDoor(door, place)
	door.Parent = parent
	buildRack(parent, place * CFrame.new(RACK_ASIDE, 0, -Logs.Length / 2 - 0.2))
end

return Module
