--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Houses =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Houses")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

const WINTER = SeasonSharedService.Tags.Winter
-- Up in the air, away from everything the open place holds.
const PLACE = CFrame.new(4000, 900, -4000) * CFrame.Angles(0, 0.7, 0)
const SIZE = Vector3.new(30, 12, 24)
-- A player with a wheel in both hands
const BODY = Vector3.new(4.4, 6, 3)
-- The middle of that player, above the ground
const HEIGHT = 0.7 + BODY.Y / 2

local street: Folder

beforeEach(function()
	street = Instance.new("Folder")
	street.Parent = workspace
end)

afterEach(function()
	street:Destroy()
end)

local function build(doorId: string?): Model
	return Houses.build(street, "Shop", {
		Size = SIZE,
		Rise = 8,
		Colour = Color3.new(1, 1, 1),
		DoorId = doorId,
	}, PLACE)
end

-- Uses the button on the door, as a player in the street would.
local function openDoor()
	local character = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.CFrame = PLACE * CFrame.new(0, HEIGHT, -SIZE.Z / 2 - 5)
	root.Parent = character
	character.PrimaryPart = root
	Instance.new("Humanoid").Parent = character
	character.Parent = workspace
	UseServerService:Interact({ Character = character } :: any, "shop-door")
	character:Destroy()
end

-- What a body bumps into on the way from the street to the middle of a house.
local function inTheWay(): { string }
	local names: { string } = {}
	for back = -SIZE.Z / 2 - 6, 0, 0.5 do
		local body = PLACE * CFrame.new(0, HEIGHT, back)
		for _, part in workspace:GetPartBoundsInBox(body, BODY) do
			if part:IsDescendantOf(street) and not table.find(names, part.Name) then
				table.insert(names, part.Name)
			end
		end
	end
	return names
end

describe("Houses.build with a door", function()
	it("lets a player with a wheel walk in from the street once it is open", function()
		build("shop-door")
		expect(inTheWay()).toEqual({ "DoorLeaf" })
		openDoor()
		expect(inTheWay()).toEqual({})
	end)

	it.each({
		{ Case = "left", Way = -Vector3.xAxis, Most = SIZE.X / 2 },
		{ Case = "right", Way = Vector3.xAxis, Most = SIZE.X / 2 },
		{ Case = "back", Way = Vector3.zAxis, Most = SIZE.Z / 2 },
		{ Case = "up", Way = Vector3.yAxis, Most = SIZE.Y },
		{ Case = "down", Way = -Vector3.yAxis, Most = SIZE.Y },
	})("is closed to the $Case", function(row)
		build("shop-door")
		local middle = PLACE * CFrame.new(0, HEIGHT, 0)
		local way = PLACE:VectorToWorldSpace(row.Way) * row.Most
		expect(workspace:Raycast(middle.Position, way)).never.toBeNil()
	end)

	it("is closed beside the door", function()
		build("shop-door")
		for _, side in { -1, 1 } do
			local beside = PLACE * CFrame.new(side * 4, HEIGHT, 0)
			local way = -PLACE:VectorToWorldSpace(Vector3.zAxis) * SIZE.Z / 2
			expect(workspace:Raycast(beside.Position, way)).never.toBeNil()
		end
	end)

	it("keeps the rain and the snow out", function()
		build("shop-door")
		local inside = PLACE * Vector3.new(0, HEIGHT, 0)
		local outside = PLACE * Vector3.new(0, HEIGHT, -SIZE.Z / 2 - 3)
		expect(SeasonSharedService:IsIndoors(inside)).toBe(true)
		expect(SeasonSharedService:IsIndoors(outside)).toBe(false)
	end)

	it("has a room light at night, and the street has none", function()
		build("shop-door")
		local inside = PLACE * Vector3.new(0, HEIGHT, 0)
		local outside = PLACE * Vector3.new(0, HEIGHT, -SIZE.Z / 2 - 3)
		expect(SeasonSharedService:GetRoomLight(inside)).toEqual(SeasonSharedService.LampLight)
		expect(SeasonSharedService:GetRoomLight(outside)).toBeNil()
	end)

	it("has a light inside", function()
		local light = build("shop-door"):FindFirstChildWhichIsA("PointLight", true)
		assert(light, "no light")
		expect(light.Enabled).toBe(true)
	end)
end)

describe("Houses.build", function()
	it("makes a solid house when there is no door to open", function()
		build(nil)
		expect(inTheWay()).toEqual({ "Door", "Walls" })
	end)

	it("makes one model that a device gets whole", function()
		expect(build("shop-door").ModelStreamingMode).toBe(Enum.ModelStreamingMode.Atomic)
	end)

	it("keeps the snow out of the house's own model", function()
		local house = build("shop-door")
		for _, thing in house:GetDescendants() do
			expect(thing:HasTag(WINTER.Things) or thing:HasTag(WINTER.Far)).toBe(false)
		end
		local snow = street:FindFirstChild("SnowOnShop")
		assert(snow, "no snow on the roof")
		expect(snow:HasTag(WINTER.Far)).toBe(true)
	end)
end)
