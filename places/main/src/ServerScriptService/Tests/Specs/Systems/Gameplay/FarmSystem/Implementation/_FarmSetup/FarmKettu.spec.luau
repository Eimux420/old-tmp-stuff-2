--!strict

const CollectionService = game:GetService("CollectionService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const ItemModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
)
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

type FarmKettu =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/FarmKettu"
	))
type PartService = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
))

type Farms = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
))
type Uses = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
))

const FARM = "abc"
const KETTU = "abc.1"
-- Up in the air, away from everything the open place holds.
const PLACE = CFrame.new(6000, 800, 6000)
const WHEELS = { "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr" }
const FITTED: { [string]: boolean } =
	{ corner_fl = true, corner_fr = true, axle = true, brakes_r = true }
const WITH_WHEELS = table.clone(FITTED)
for _, slotId in WHEELS do
	WITH_WHEELS[slotId] = true
end

local farmKettu: FarmKettu
local farms: Farms
local uses: Uses
local parts: PartService
local parent: Folder
local record: Types.VehicleRecord
local partCount = 0

beforeEach(function()
	-- The services remember their cars.
	jest.resetModules()
	farmKettu = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/FarmKettu"
	)
	parts = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
	)
	farms = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
	)
	uses = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
	)
	parent = Instance.new("Folder")
	parent.Parent = workspace
	record = { v = KETTU, k = "kettu", x = { blk = 1 } }
end)

afterEach(function()
	parent:Destroy()
	for _, thing in CollectionService:GetTagged("CarPart") do
		thing:Destroy()
	end
end)

local function put(fitted: { [string]: boolean }?)
	farmKettu.put({
		FarmId = FARM,
		Record = record,
		Place = PLACE,
		Fitted = fitted or FITTED,
		Parent = parent,
	})
end

local function add(typeId: string, slotId: string, bolts: string, farmId: string?)
	partCount += 1
	parts:AddPart({
		-- As ids are in a save, such as "abc.11"
		u = `{farmId or FARM}.{10 + partCount}`,
		t = typeId,
		at = `car:{KETTU}:{slotId}`,
		b = bolts,
		c = 75,
	}, ItemModels.build(typeId))
end

local function addWheels(bolts: string)
	add("corner_front", "corner_fl", "88888")
	add("corner_front", "corner_fr", "88888")
	for _, slotId in WHEELS do
		add("wheel_steel", slotId, bolts)
	end
end

-- A table that stands in for a player, as specs cannot make a real one.
local function newPlayer(position: Vector3): Player
	local character = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Position = position
	root.Anchored = true
	root.Parent = character
	character.PrimaryPart = root
	Instance.new("Humanoid").Parent = character
	character.Parent = parent
	return { UserId = 1, Character = character, SetAttribute = function() end } :: any
end

-- What the button at the car says, or nil without one
local function buttonText(): string?
	local kettu = parent:FindFirstChild("Kettu") :: Model
	local handle = (kettu.PrimaryPart :: BasePart):FindFirstChild("Handle")
	return if handle and CollectionService:HasTag(handle, "Use")
		then handle:GetAttribute("UseText") :: string?
		else nil
end

describe("FarmKettu", function()
	it("has a place for each of the four wheels", function()
		put()
		addWheels("0000")
		for _, slotId in WHEELS do
			expect(parts:HasRoomAt(`car:{KETTU}:{slotId}`)).toBe(false)
		end
	end)

	it("stands higher on its blocks than on its wheels", function()
		put()
		local onBlocks = ((parent:FindFirstChild("Kettu") :: Model).PrimaryPart :: BasePart).Position.Y
		farmKettu.takeAway(FARM)

		record.x.blk = 0
		put(WITH_WHEELS)
		local kettu = parent:FindFirstChild("Kettu") :: Model
		expect((kettu.PrimaryPart :: BasePart).Position.Y < onBlocks - 1).toBe(true)
		expect(kettu:FindFirstChild("Blocks")).toBeNil()
	end)

	it("can come down only once all four wheels are tight", function()
		put()
		addWheels("8880")
		expect(buttonText()).toBeNil()
		farmKettu.takeAway(FARM)
		for _, thing in CollectionService:GetTagged("CarPart") do
			thing:Destroy()
		end

		put()
		addWheels("8888")
		expect(buttonText()).toBe("Lower the car")
	end)

	it("comes down for good when somebody lowers it", function()
		put()
		addWheels("8888")
		local lowered = 0
		farms.KettuLowered:Connect(function()
			lowered += 1
		end)

		uses:Interact(newPlayer(PLACE.Position + Vector3.new(0, 2, -10)), `lower:{KETTU}`)

		expect(record.x.blk).toBe(0)
		expect(lowered).toBe(1)
		expect(buttonText()).toBeNil()
		expect((parent:FindFirstChild("Kettu") :: Model):GetAttribute("Held")).toBe(
			"wheel_fl,wheel_fr,wheel_rl,wheel_rr"
		)
	end)

	it("has no button once it is down", function()
		record.x.blk = 0
		put(WITH_WHEELS)
		addWheels("8888")
		expect(buttonText()).toBeNil()
	end)

	it("stands on its blocks again when a wheel is missing from the save", function()
		record.x.blk = 0
		put()
		expect(record.x.blk).toBe(1)
		expect((parent:FindFirstChild("Kettu") :: Model):FindFirstChild("Blocks")).never.toBeNil()
	end)

	it("does not come down on a wheel of another farm", function()
		put()
		add("corner_front", "corner_fl", "88888")
		add("corner_front", "corner_fr", "88888")
		for _, slotId in { "wheel_fl", "wheel_fr", "wheel_rl" } do
			add("wheel_steel", slotId, "8888")
		end
		add("wheel_steel", "wheel_rr", "8888", "xyz")
		expect(buttonText()).toBeNil()
	end)

	it("takes the car of one farm away and leaves the other", function()
		put()
		farmKettu.put({
			FarmId = "xyz",
			Record = { v = "xyz.1", k = "kettu", x = { blk = 1 } },
			Place = PLACE * CFrame.new(60, 0, 0),
			Fitted = FITTED,
			Parent = parent,
		})

		farmKettu.takeAway(FARM)

		expect(parts:HasRoomAt(`car:{KETTU}:wheel_fl`)).toBe(false)
		expect(parts:HasRoomAt("car:xyz.1:wheel_fl")).toBe(true)
		expect(#parent:GetChildren()).toBe(1)
	end)
end)
