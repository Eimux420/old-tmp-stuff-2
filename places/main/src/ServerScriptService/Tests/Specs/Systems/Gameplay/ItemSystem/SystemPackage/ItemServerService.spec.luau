--!strict

const CollectionService = game:GetService("CollectionService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const ItemModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
)
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const PartsDrawer =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/PartsDrawer")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

type Items = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
))
type PartService = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
))
type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))

const ANNA_FARM = "a"
const BEN_FARM = "b"
const CAR = "a.kettu"

-- Up in the air, away from everything the open place holds.
const MIDDLE = Vector3.new(-4000, 900, 4000)
const YARD = { Middle = CFrame.new(MIDDLE), Size = Vector2.new(100, 60) }
const IN_YARD = MIDDLE + Vector3.new(20, 5, -10)
const OUTSIDE = MIDDLE + Vector3.new(0, 5, 45)

local items: Items
local parts: PartService
local saves: Saves
local anna: Player
local ben: Player
-- What a test made, to destroy after it.
local made: { Instance } = {}

-- A table that stands in for a player, as specs cannot make a real one.
local function newPlayer(userId: number): Player
	return {
		UserId = userId,
		Name = `Player{userId}`,
		Parent = game,
		Kick = function() end,
		GetAttribute = function() end,
	} :: any
end

beforeEach(function()
	-- The services remember their farms and parts.
	jest.resetModules()
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/Implementation/_NetSetup"):Init()
	require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	):Init()
	table.insert(made, ReplicatedStorage:FindFirstChild("Remotes") :: Folder)
	items = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
	)
	parts = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
	)
	saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	items:SetModels(ItemModels.build)
	items:Init()
	parts:Init()
	anna, ben = newPlayer(10), newPlayer(11)
	saves:OpenAsync(anna)
end)

afterEach(function()
	items:TakeAway(ANNA_FARM)
	items:TakeAway(BEN_FARM)
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function addCar(): Model
	local car = Instance.new("Model")
	local root = Instance.new("Part")
	root.Anchored = true
	root.Position = IN_YARD
	root.Parent = car
	car.PrimaryPart = root
	for _, slotId in { "wheel_fl", "wheel_fr" } do
		local slot = Instance.new("Attachment")
		slot.Name = slotId
		slot.Parent = root
	end
	car.Parent = workspace
	table.insert(made, car)
	parts:AddCar(CAR, car, { "corner_fl", "corner_fr" })
	return car
end

local function addFloor(top: Vector3)
	local floor = Instance.new("Part")
	floor.Anchored = true
	floor.Size = Vector3.new(40, 2, 40)
	floor.Position = top - Vector3.yAxis
	floor.Parent = workspace
	table.insert(made, floor)
end

local function find(farmId: string, uid: string): Types.PartRecord
	for _, record in items:List(farmId) do
		if record.u == uid then
			return record
		end
	end
	error(`{uid} is not in the list`)
end

local function positionOf(record: Types.PartRecord): Vector3
	local numbers = record.p :: { number }
	return Vector3.new(numbers[1], numbers[2], numbers[3])
end

local function drawerOf(farmId: string): { Types.PartRecord }
	return saves:FarmDrawer(farmId, PartsDrawer) :: { Types.PartRecord }
end

describe("Add", function()
	it("puts a new thing into the world, under an id of its farm", function()
		local uid = items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })

		local place = items:Find(uid) :: CFrame
		expect(uid).toBe("a.1")
		expect((place.Position - IN_YARD).Magnitude).toBeLessThan(0.1)
	end)

	it("fits a new thing on a car", function()
		addCar()

		local uid = items:Add(ANNA_FARM, {
			Type = "wheel_steel",
			At = Places.onCar(CAR, "wheel_fl"),
			Bolts = "8888",
			Condition = 60,
		})

		expect(find(ANNA_FARM, uid)).toEqual({
			u = uid,
			t = "wheel_steel",
			at = "car:a.kettu:wheel_fl",
			b = "8888",
			c = 60,
		})
		expect(parts:HasRoomAt("car:a.kettu:wheel_fl")).toBe(false)
		expect(parts:HasRoomAt("car:a.kettu:wheel_fr")).toBe(true)
	end)

	it("refuses a place in somebody's hands", function()
		expect(function()
			items:Add(ANNA_FARM, { Type = "battery_std", At = Places.inHands(10) })
		end).toThrow("a new thing can't be at")
	end)
end)

describe("a broken thing", function()
	it("has another colour than a whole one", function()
		local function colourOf(condition: number): Color3
			local uid = items:Add(
				ANNA_FARM,
				{ Type = "battery_std", At = CFrame.new(IN_YARD), Condition = condition }
			)
			for _, model in CollectionService:GetTagged(ItemSharedService.Tag) do
				if model:GetAttribute("Uid") == uid then
					return ((model :: Model).PrimaryPart :: BasePart).Color
				end
			end
			error("no model stands for this thing")
		end

		expect(colourOf(0)).never.toEqual(colourOf(100))
	end)
end)

describe("List", function()
	it("says where on the map a thing lies, or where in the yard", function()
		items:PutBack(ANNA_FARM, YARD)
		local near = items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })
		local far = items:Add(ANNA_FARM, { Type = "oilpump", At = CFrame.new(OUTSIDE) })

		local inYard, onGround = find(ANNA_FARM, near), find(ANNA_FARM, far)

		expect(inYard.at).toBe("world")
		expect((positionOf(inYard) - Vector3.new(20, 5, -10)).Magnitude).toBeLessThan(0.1)
		expect(onGround.at).toBe("ground")
		expect((positionOf(onGround) - OUTSIDE).Magnitude).toBeLessThan(0.1)
	end)

	it("has only the things of that farm", function()
		saves:OpenAsync(ben)
		items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })
		items:Add(BEN_FARM, { Type = "oilpump", At = CFrame.new(OUTSIDE) })

		expect(#items:List(ANNA_FARM)).toBe(1)
		expect(#items:List(BEN_FARM)).toBe(1)
		expect(items:List("c")).toEqual({})
	end)

	it("gives copies", function()
		local uid = items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })

		items:List(ANNA_FARM)[1].c = 3

		expect(find(ANNA_FARM, uid).c).toBe(100)
	end)
end)

describe("TakeAway and PutBack", function()
	it("bring everything of a farm out of the world and back", function()
		addCar()
		items:PutBack(ANNA_FARM, YARD)
		local wheel = items:Add(ANNA_FARM, {
			Type = "wheel_steel",
			At = Places.onCar(CAR, "wheel_fl"),
			Bolts = "8840",
		})
		local battery = items:Add(ANNA_FARM, {
			Type = "battery_std",
			At = CFrame.new(IN_YARD),
			Condition = 45,
		})
		local boxed = items:Add(ANNA_FARM, { Type = "headgasket", At = Places.inBox("motor") })
		local before = items:List(ANNA_FARM)

		items:TakeAway(ANNA_FARM)

		expect(items:Find(wheel)).toBeNil()
		expect(items:Find(battery)).toBeNil()
		expect(items:List(ANNA_FARM)).toEqual({})

		expect(items:PutBack(ANNA_FARM, YARD)).toBe(3)

		expect(find(ANNA_FARM, wheel)).toEqual(before[1])
		expect(find(ANNA_FARM, battery).c).toBe(45)
		expect((positionOf(find(ANNA_FARM, battery)) - positionOf(before[2])).Magnitude).toBeLessThan(
			0.1
		)
		expect(find(ANNA_FARM, boxed)).toEqual(before[3])
	end)

	it("move what lies in the yard along to another plot", function()
		items:PutBack(ANNA_FARM, YARD)
		local uid = items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })
		items:TakeAway(ANNA_FARM)

		local moved = Vector3.new(500, 0, 0)
		items:PutBack(ANNA_FARM, { Middle = YARD.Middle + moved, Size = YARD.Size })

		local place = items:Find(uid) :: CFrame
		expect((place.Position - IN_YARD - moved).Magnitude).toBeLessThan(0.1)
	end)

	it("lay a thing on the ground, and not into it", function()
		addFloor(IN_YARD)
		drawerOf(ANNA_FARM)[1] = {
			u = "a.w",
			t = "wheel_steel",
			at = "ground",
			c = 100,
			p = { IN_YARD.X, IN_YARD.Y + 0.1, IN_YARD.Z },
		}

		items:PutBack(ANNA_FARM)

		-- The wheel lies on its side, and is 0.68 studs wide with its hub.
		local place = items:Find("a.w") :: CFrame
		expect(place.Y).toBeCloseTo(IN_YARD.Y + 0.34, 2)
	end)

	it("stand a thing up again that stood in a turned place of the yard", function()
		local leaning = CFrame.new(IN_YARD) * CFrame.Angles(0, 0, math.rad(-14))
		local yard = table.clone(YARD)
		yard.Turned = { { Type = "wheel_steel", At = leaning } }
		items:PutBack(ANNA_FARM, yard)
		local wheel = items:Add(ANNA_FARM, { Type = "wheel_steel", At = leaning })
		local other =
			items:Add(ANNA_FARM, { Type = "wheel_steel", At = leaning + Vector3.new(4, 0, 0) })

		items:TakeAway(ANNA_FARM)
		items:PutBack(ANNA_FARM, yard)

		local place, elsewhere = items:Find(wheel) :: CFrame, items:Find(other) :: CFrame
		expect(place.UpVector:Dot(leaning.UpVector)).toBeGreaterThan(0.99)
		expect(elsewhere.UpVector:Dot(leaning.UpVector)).toBeLessThan(0.99)
	end)

	it("keep the parts of a car that isn't there until it comes", function()
		drawerOf(ANNA_FARM)[1] =
			{ u = "a.w", t = "wheel_steel", at = "car:a.kettu:wheel_fl", b = "8888", c = 100 }

		items:PutBack(ANNA_FARM)
		expect(items:Find("a.w")).toBeNil()
		expect(find(ANNA_FARM, "a.w").at).toBe("car:a.kettu:wheel_fl")

		addCar()
		expect(items:PutBack(ANNA_FARM)).toBe(1)
		expect(items:Find("a.w")).never.toBeNil()
	end)

	it("leave the other farms alone", function()
		saves:OpenAsync(ben)
		local annas = items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })
		local bens = items:Add(BEN_FARM, { Type = "battery_std", At = CFrame.new(OUTSIDE) })

		items:TakeAway(ANNA_FARM)

		expect(items:Find(annas)).toBeNil()
		expect(items:Find(bens)).never.toBeNil()
	end)
end)

describe("Remove", function()
	it("takes a thing out of the world and out of the save for good", function()
		local uid = items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })
		items:Add(ANNA_FARM, { Type = "oilpump", At = CFrame.new(IN_YARD) })
		saves.FarmSaving:Fire(ANNA_FARM)

		items:Remove(uid)
		saves.FarmSaving:Fire(ANNA_FARM)

		expect(items:Find(uid)).toBeNil()
		expect(#items:List(ANNA_FARM)).toBe(1)
		expect(#drawerOf(ANNA_FARM)).toBe(1)
	end)

	it("also takes away what nobody sees", function()
		local uid = items:Add(ANNA_FARM, { Type = "headgasket", At = Places.inBox("motor") })

		items:Remove(uid)

		expect(items:List(ANNA_FARM)).toEqual({})
	end)
end)

describe("a farm's car", function()
	it("gets its parts back when it is made again", function()
		local car = addCar()
		local uid = items:Add(ANNA_FARM, {
			Type = "wheel_steel",
			At = Places.onCar(CAR, "wheel_fl"),
			Bolts = "8840",
		})
		local before = items:List(ANNA_FARM)

		car:Destroy()
		addCar()

		expect(items:Find(uid)).never.toBeNil()
		expect(items:List(ANNA_FARM)).toEqual(before)
	end)
end)

describe("a thing from a save", function()
	it("never falls back to the middle of the map", function()
		items:PutBack(ANNA_FARM, YARD)
		drawerOf(ANNA_FARM)[1] =
			{ u = "a.w", t = "wheel_steel", at = "world", c = 100, p = { 20, 5, -10 } }
		items:PutBack(ANNA_FARM)

		for _ = 1, 2 do
			for _, model in CollectionService:GetTagged("CarPart") do
				if model:GetAttribute("Uid") == "a.w" and model:IsDescendantOf(workspace) then
					(model :: Model):PivotTo(CFrame.new(IN_YARD - Vector3.new(0, 50, 0)))
				end
			end
			items:BringBackLost()
		end

		local place = items:Find("a.w") :: CFrame
		expect((place.Position - IN_YARD).Magnitude).toBeLessThan(1)
	end)
end)

describe("a save", function()
	it("gets where everything lies, and nothing it can't keep", function()
		items:PutBack(ANNA_FARM, YARD)
		items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })

		saves.FarmSaving:Fire(ANNA_FARM)

		local drawer = drawerOf(ANNA_FARM)
		expect(#drawer).toBe(1)
		expect(drawer[1].at).toBe("world")
		expect(PartsDrawer.Problem(drawer)).toBeNil()
	end)

	it("keeps what nobody has put back yet", function()
		drawerOf(ANNA_FARM)[1] = { u = "a.old", t = "oilpump", at = "lost", c = 100 }
		items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })

		saves.FarmSaving:Fire(ANNA_FARM)

		expect(#drawerOf(ANNA_FARM)).toBe(2)
	end)

	it("is the last thing that happens to a farm before its things go", function()
		local uid = items:Add(ANNA_FARM, { Type = "battery_std", At = CFrame.new(IN_YARD) })

		saves:Close(anna)
		expect(items:Find(uid)).toBeNil()

		saves:OpenAsync(anna)
		expect(items:PutBack(ANNA_FARM, YARD)).toBe(1)
		expect(items:Find(uid)).never.toBeNil()
	end)
end)
