--!strict

const BackDoor = require("./_BackDoor")
const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const Ground = require("./_Ground")
const Houses = require("../../SystemPackage/Houses")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const MapSharedService = require("../../SystemPackage/MapSharedService")
const PetrolPump = require("./_PetrolPump")
const Roads = require("../../SystemPackage/Roads")
const Rooms = require("../../SystemPackage/Rooms")
const Shapes = require("../../SystemPackage/Shapes")
const ShopRoom = require("./_ShopRoom")

const Material = Enum.Material
const rgb = Color3.fromRGB

const WHITE = rgb(238, 236, 228)
const GREY = rgb(150, 152, 156)
const ROOF = rgb(70, 66, 68)
const IRON = rgb(60, 64, 70)
const PAPER = rgb(244, 238, 214)
const CORK = rgb(170, 126, 82)
const WOOD = rgb(94, 72, 52)
const POST_RED = rgb(178, 46, 38)

-- Sides of the street, for somebody who drives west
const RIGHT, LEFT = 1, -1

-- West is in studs of road from the middle of the village, and Off in studs
-- from the middle of the street to the middle of the house.
type Place = { West: number, Side: number, Off: number }

const SHOP_MODEL = "shop"
const SHOP: Place & { House: Houses.House } = {
	West = -14,
	Side = RIGHT,
	Off = 58,
	House = {
		Size = Vector3.new(60, 15, 40),
		Rise = 11,
		Colour = rgb(178, 142, 84),
		DoorId = "shop-door",
		Look = {
			Model = SHOP_MODEL,
			Door = "shop_door",
			-- The foot of its hinge, from the middle of the leaf it was made for
			DoorAt = CFrame.new(2.4, -3.7, 0),
		},
	},
}
-- Where Mirja sells
const COUNTER = Vector3.new(16, 3.2, 3)
-- Studs from the middle of the shop to the back
const COUNTER_BACK = 6
-- The back door is in the side wall that looks at the petrol pump, so many studs behind the
-- middle of that wall
const BACK_DOOR_BACK = 4
-- The trodden snow in front of it: along the wall, and away from it. It reaches to the car
-- park, so its middle is nearer to the street than the door.
const BACK_ROOM = Vector2.new(26, 20)
const BACK_ROOM_ASIDE = 5
-- Beside the shop's door
const JOB_BOARD = { West = 28, Side = RIGHT, Off = 34 }
-- Past the shop, at the edge of the street and near a street lamp. Behind it is a car
-- park of flat snow.
const PETROL_PUMP = { West = -70, Side = RIGHT, Off = 21 }
const CAR_PARK = { West = -72, Side = RIGHT, Off = 30 }
const CAR_PARK_SIZE = Vector2.new(48, 32)
const CHURCH = { West = 214, Side = RIGHT, Off = 84 }

-- In the order of the numbers on their mailboxes
const HOUSES: { Place & { House: Houses.House } } = {
	{
		West = -262,
		Side = LEFT,
		Off = 50,
		House = {
			Size = Vector3.new(30, 11, 22),
			Rise = 9,
			Colour = rgb(138, 60, 50),
			Look = { Model = "house_1" },
		},
	},
	{
		West = -168,
		Side = RIGHT,
		Off = 52,
		House = {
			Size = Vector3.new(28, 13, 24),
			Rise = 9,
			Colour = rgb(196, 188, 166),
			Look = { Model = "house_2" },
		},
	},
	{
		West = -120,
		Side = LEFT,
		Off = 48,
		House = {
			Size = Vector3.new(32, 11, 22),
			Rise = 8,
			Colour = rgb(112, 132, 144),
			Look = { Model = "house_3", Door = "home_door" },
			DoorId = "house3-door",
		},
	},
	{
		West = 112,
		Side = LEFT,
		Off = 50,
		House = {
			Size = Vector3.new(28, 12, 24),
			Rise = 10,
			Colour = rgb(198, 166, 96),
			Look = { Model = "house_4", Door = "home_door" },
			DoorId = "house4-door",
		},
	},
	{
		West = 236,
		Side = LEFT,
		Off = 52,
		House = {
			Size = Vector3.new(34, 11, 22),
			Rise = 9,
			Colour = rgb(106, 122, 98),
			Look = { Model = "house_5" },
		},
	},
	{
		West = 318,
		Side = RIGHT,
		Off = 50,
		House = {
			Size = Vector3.new(28, 11, 22),
			Rise = 9,
			Colour = rgb(160, 92, 66),
			Look = { Model = "house_6" },
		},
	},
}

-- Studs of trodden snow around a house that players go into, and the width of
-- the way to its door. The land is made of cells of 4 studs.
const TRODDEN = 3
const WAY = 10

const MAILBOX_OFF = 21
-- The mailbox stands beside the way to the door.
const MAILBOX_ASIDE = 7

-- A garden fence on both sides of the way to a door
const FENCE = { Off = 26, Aside = 7, Steps = 3, Step = 10, Height = 3.9, Thickness = 0.6 }

const LAMP_GAP = 60
const LAMP_OFF = 18
const LAMP_HEIGHT = 15
const LAMP_RANGE = 46

--[[
	The village street of Frostvik in plain shapes: the shop with its back door and the
	job board, the petrol pump, the church, six houses with their mailboxes, and the street
	lamps.
]]
local Module = {}

-- A place beside the street that looks at it
local function beside(place: Place): CFrame
	local spot = Roads.at("Loop", MapCatalog.VillageAlong + place.West)
	local ground = Ground.beside(spot, place.Side, place.Off)
	return CFrame.lookAlong(ground, place.Side * Vector3.new(spot.Way.Y, 0, -spot.Way.X))
end

-- Grass grows on the land beside the street, and would grow through a floor.
local function tread(place: Place & { House: Houses.House })
	if place.House.DoorId then
		local size = place.House.Size
		local around = 2 * TRODDEN
		Ground.tread(beside(place), Vector2.new(size.X + around, size.Z + around))
		-- From the middle of the street to the middle of the house
		local way = { West = place.West, Side = place.Side, Off = place.Off / 2 }
		Ground.tread(beside(way), Vector2.new(WAY, place.Off))
	end
end

tread(SHOP)
for _, place in HOUSES do
	tread(place)
end
Ground.tread(beside(CAR_PARK), CAR_PARK_SIZE)

-- On the ground at the foot of the wall, and it looks away from the shop
const AT_BACK_DOOR = beside(SHOP)
	* CFrame.new(-SHOP.House.Size.X / 2, 0, BACK_DOOR_BACK)
	* CFrame.Angles(0, math.pi / 2, 0)
Ground.tread(AT_BACK_DOOR * CFrame.new(BACK_ROOM_ASIDE, 0, -BACK_ROOM.Y / 2), BACK_ROOM)

-- An empty counter. The shop's own system puts things on it, at the attachment
-- in the middle of its top, which looks at the customer.
local function buildCounter(shop: Model, place: CFrame)
	local block = Shapes.box(
		shop,
		"CounterBlock",
		COUNTER,
		place * CFrame.new(0, Rooms.FloorHeight + COUNTER.Y / 2, COUNTER_BACK),
		WOOD,
		Material.Wood
	)
	local top = Instance.new("Attachment")
	top.Name = "Counter"
	top.Position = Vector3.new(0, COUNTER.Y / 2, 0)
	top.Parent = block
end

local function buildShop(parent: Instance)
	local place = beside(SHOP)
	local size = SHOP.House.Size
	local shop = Houses.build(parent, "Shop", SHOP.House, place)
	buildCounter(shop, place)
	local front = place * CFrame.new(0, 0, -size.Z / 2)
	Shapes.board(
		shop,
		"MIRJA'S SHOP",
		front * CFrame.new(0, size.Y - 1.6, -0.6),
		Vector2.new(26, 4)
	)
	local porch = Shapes.box(
		shop,
		"Porch",
		Vector3.new(16, 0.5, 7),
		front * CFrame.new(0, 9, -3.6),
		ROOF,
		Material.Slate
	)
	if FinishedBody.has(SHOP_MODEL) then
		FinishedBody.cover({ porch })
	end
	ShopRoom.furnish(shop, place)
end

local function buildJobBoard(parent: Instance)
	local board = Instance.new("Model")
	board.Name = "JobBoard"
	local place = beside(JOB_BOARD)
	for _, side in { -1, 1 } do
		local foot = place * CFrame.new(side * 5, 4.5, 0.3)
		Shapes.box(board, "Leg", Vector3.new(0.7, 9, 0.7), foot, WOOD, Material.Wood)
	end
	board.PrimaryPart = Shapes.box(
		board,
		"Cork",
		Vector3.new(10, 5, 0.4),
		place * CFrame.new(0, 5, 0),
		CORK,
		Material.Fabric
	)
	Shapes.board(board, "JOBS", place * CFrame.new(0, 8.6, 0), Vector2.new(10, 2))
	for number = 0, 7 do
		local across, up = number % 4 * 2.3 - 3.45, 5.9 - 2.2 * (number // 4)
		Shapes.box(
			board,
			"Note",
			Vector3.new(1.5, 1.8, 0.1),
			place * CFrame.new(across, up, -0.24) * CFrame.Angles(0, 0, 0.08 * (number % 3 - 1)),
			PAPER
		)
	end
	board.Parent = parent
	if FinishedBody.has("job_board") then
		FinishedBody.cover(board:GetChildren())
		FinishedBody.stand("job_board", place, board)
		Houses.addSnow(parent, "job_board_snow", place)
	end
end

-- The long house stands behind the tower, and the tower at the street.
local function buildChurch(parent: Instance)
	local place = beside(CHURCH)
	local house: Houses.House = {
		Size = Vector3.new(60, 20, 40),
		Rise = 24,
		Colour = WHITE,
		-- The finished one looks at the street, and brings its tower.
		Look = { Model = "church", At = CFrame.Angles(0, -math.pi / 2, 0) },
	}
	local church = Houses.build(parent, "Church", house, place * CFrame.Angles(0, math.pi / 2, 0))
	local tower = place * CFrame.new(0, 0, -34)
	Shapes.box(
		church,
		"Tower",
		Vector3.new(18, 60, 18),
		tower * CFrame.new(0, 29, 0),
		WHITE,
		Material.WoodPlanks
	)
	Shapes.cone(
		church,
		"Spire",
		Vector3.new(24, 29, 24),
		tower * CFrame.new(0, 73, 0),
		ROOF,
		Material.Slate
	)
	Shapes.ball(
		church,
		"Ball",
		2.4 * Vector3.one,
		tower * CFrame.new(0, 88.5, 0),
		rgb(214, 176, 84),
		Material.Metal
	)
	local door = Vector3.new(6, 9, 0.4)
	Shapes.box(
		church,
		"TowerDoor",
		door,
		tower * CFrame.new(0, door.Y / 2, -9.1),
		WOOD,
		Material.Wood
	)
	for quarter = 0, 3 do
		Shapes.box(
			church,
			"Louvre",
			Vector3.new(6, 9, 0.4),
			tower * CFrame.Angles(0, quarter * math.pi / 2, 0) * CFrame.new(0, 49, -9.1),
			IRON
		)
	end
	if FinishedBody.has("church") then
		FinishedBody.cover(church:GetChildren())
	end
end

-- Only the finished village has garden fences. Each step stands on the ground at both
-- of its ends, because the land is not flat.
local function buildFences(parent: Instance, place: Place)
	if not FinishedBody.has("fence_garden", "fence_garden_post") then
		return
	end
	local fences = Instance.new("Model")
	fences.Name = "GardenFence"
	local function at(across: number): Vector3
		-- The right side of somebody who looks from the house to the street
		local west = place.West + place.Side * across
		return beside({ West = west, Side = place.Side, Off = FENCE.Off }).Position
	end
	for _, first in { FENCE.Aside, -FENCE.Aside - FENCE.Steps * FENCE.Step } do
		local step = CFrame.identity
		for number = 0, FENCE.Steps - 1 do
			local from = at(first + number * FENCE.Step)
			local along = at(first + (number + 1) * FENCE.Step) - from
			local out = along:Cross(Vector3.yAxis)
			step = CFrame.fromMatrix(from, along.Unit, out:Cross(along).Unit)
			FinishedBody.stand("fence_garden", step, fences)
			Houses.addSnow(parent, "fence_garden_snow", step)
			local block = Shapes.box(
				fences,
				"FenceBlock",
				Vector3.new(FENCE.Step, FENCE.Height, FENCE.Thickness),
				step * CFrame.new(FENCE.Step / 2, FENCE.Height / 2, 0),
				WHITE
			)
			block.Transparency = 1
			block.CastShadow = false
		end
		local last = step * CFrame.new(FENCE.Step, 0, 0)
		FinishedBody.stand("fence_garden_post", last, fences)
		Houses.addSnow(parent, "fence_garden_post_snow", last)
	end
	fences.Parent = parent
end

local function buildMailbox(parent: Instance, number: number, place: Place)
	local mailbox = Instance.new("Model")
	mailbox.Name = `Mailbox{number}`
	mailbox:SetAttribute("House", number)
	local ground = beside({
		West = place.West + MAILBOX_ASIDE,
		Side = place.Side,
		Off = MAILBOX_OFF,
	})
	Shapes.box(
		mailbox,
		"Post",
		Vector3.new(0.5, 3.4, 0.5),
		ground * CFrame.new(0, 1.7, 0),
		WOOD,
		Material.Wood
	)
	mailbox.PrimaryPart = Shapes.box(
		mailbox,
		"Box",
		Vector3.new(1.8, 1.6, 2.6),
		ground * CFrame.new(0, 4.2, 0),
		POST_RED
	)
	Shapes.board(
		mailbox,
		tostring(number),
		ground * CFrame.new(0, 4.2, -1.2),
		Vector2.new(1.3, 1.3)
	)
	local plate = `mailbox_number_{number}`
	if FinishedBody.has("mailbox", plate) then
		FinishedBody.cover(mailbox:GetChildren())
		FinishedBody.stand("mailbox", ground, mailbox)
		FinishedBody.stand(plate, ground, mailbox)
		Houses.addSnow(parent, "mailbox_snow", ground)
	end
	mailbox.Parent = parent
end

-- The clock lights the glass of the finished lamp, in the place of the plain head.
local function finishLamp(lamp: Model, head: BasePart, light: SpotLight, place: CFrame)
	FinishedBody.cover(lamp:GetChildren())
	local finished = FinishedBody.stand("street_lamp", place, lamp)
	local glass = finished:FindFirstChild("GlowLamp")
	if glass then
		light.Parent = glass
		head:RemoveTag(MapSharedService.StreetLampTag)
		glass:AddTag(MapSharedService.StreetLampTag)
	end
end

local function buildLamps(parent: Instance)
	local lamps = Shapes.folder(parent, "StreetLamps")
	local side = LEFT
	for west = -330, 330, LAMP_GAP do
		side = -side
		local place = beside({ West = west, Side = side, Off = LAMP_OFF })
		local lamp = Instance.new("Model")
		lamp.Name = "Lamp"
		Shapes.post(lamp, "Post", LAMP_HEIGHT, 0.7, place, IRON, Material.Metal)
		Shapes.box(
			lamp,
			"Arm",
			Vector3.new(0.4, 0.4, 5),
			place * CFrame.new(0, LAMP_HEIGHT - 0.3, -2.3),
			IRON,
			Material.Metal
		)
		local head = Shapes.box(
			lamp,
			"Head",
			Vector3.new(1.4, 0.6, 2.4),
			place * CFrame.new(0, LAMP_HEIGHT - 0.8, -4.6),
			GREY
		)
		-- The clock switches it on.
		local light = Instance.new("SpotLight")
		light.Enabled = false
		light.Face = Enum.NormalId.Bottom
		light.Angle = 120
		light.Range = LAMP_RANGE
		light.Brightness = 3
		light.Color = rgb(255, 214, 150)
		light.Parent = head
		head:AddTag(MapSharedService.StreetLampTag)
		if FinishedBody.has("street_lamp") then
			finishLamp(lamp, head, light, place)
			Houses.addSnow(lamps, "street_lamp_snow", place)
		end
		lamp.Parent = lamps
	end
end

function Module.build(parent: Instance)
	local village = Shapes.folder(parent, "Village")
	buildShop(village)
	BackDoor.build(village, AT_BACK_DOOR)
	buildJobBoard(village)
	PetrolPump.build(village, beside(PETROL_PUMP))
	buildChurch(village)
	for number, place in HOUSES do
		Houses.build(village, `House{number}`, place.House, beside(place))
		buildMailbox(village, number, place)
		buildFences(village, place)
	end
	buildLamps(village)
end

return Module
