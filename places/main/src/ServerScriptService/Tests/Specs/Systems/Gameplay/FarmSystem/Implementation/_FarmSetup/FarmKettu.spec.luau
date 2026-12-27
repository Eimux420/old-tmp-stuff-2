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
const UseRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseRules")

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
	jest.useRealTimers()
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

local function add(
	typeId: string,
	slotId: string,
	bolts: string,
	farmId: string?,
	more: { Condition: number?, Values: { [string]: number }? }?
): Types.PartRecord
	partCount += 1
	local new: Types.PartRecord = {
		-- As ids are in a save, such as "abc.11"
		u = `{farmId or FARM}.{10 + partCount}`,
		t = typeId,
		at = `car:{KETTU}:{slotId}`,
		b = bolts,
		c = if more and more.Condition then more.Condition else 75,
		x = if more then more.Values else nil,
	}
	parts:AddPart(new, ItemModels.build(typeId))
	return new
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

describe("the cabin of the Kettu", function()
	const DOOR = `door:{KETTU}`
	local WITH_CABIN = table.clone(FITTED)
	WITH_CABIN.door_l = true
	WITH_CABIN.dash = true

	local kettu: Model

	beforeEach(function()
		put(WITH_CABIN)
		kettu = parent:FindFirstChild("Kettu") :: Model
	end)

	local function doorText(): string?
		local door = kettu:FindFirstChild("Door") :: BasePart
		return if CollectionService:HasTag(door, "Use")
			then door:GetAttribute("UseText") :: string?
			else nil
	end

	local function isCovered(): boolean
		local root = kettu.PrimaryPart :: BasePart
		return (root:FindFirstChild("seat_d") :: Attachment):GetAttribute("Covered") == true
	end

	local function sitDown(): Attachment
		local seat = kettu:FindFirstChildOfClass("Seat") :: Seat
		return seat:FindFirstChild("SitDown") :: Attachment
	end

	local function isGlowing(): boolean
		return (kettu:FindFirstChild("Gauge") :: BasePart).Material == Enum.Material.Neon
			and (kettu:FindFirstChild("DashLight", true) :: PointLight).Enabled
	end

	it("has a door that opens and shuts for everybody", function()
		jest.useFakeTimers()
		local player = newPlayer(PLACE.Position + Vector3.new(-4, 3, 0))
		expect(doorText()).toBe("Open door")
		expect(isCovered()).toBe(true)

		uses:Interact(player, DOOR)
		expect(doorText()).toBe("Close door")
		expect(isCovered()).toBe(false)

		jest.advanceTimersByTime(600)
		uses:Interact(player, DOOR)
		expect(doorText()).toBe("Open door")
		expect(isCovered()).toBe(true)
	end)

	it("stays open when two players open it at once", function()
		local place = PLACE.Position + Vector3.new(-4, 3, 0)
		uses:Interact(newPlayer(place), DOOR)
		uses:Interact(newPlayer(place), DOOR)
		expect(doorText()).toBe("Close door")
	end)

	it("opens at once for a loose seat, also right after somebody shut it", function()
		jest.useFakeTimers()
		local player = newPlayer(PLACE.Position + Vector3.new(-4, 3, 0))
		uses:Interact(player, DOOR)
		jest.advanceTimersByTime(600)
		uses:Interact(player, DOOR)
		add("seat_front", "seat_d", "8880")
		expect(isCovered()).toBe(false)
	end)

	it("keeps the door open while the seat is loose", function()
		add("seat_front", "seat_d", "8880")

		expect(isCovered()).toBe(false)
		expect(doorText()).toBeNil()
	end)

	it("lets nobody sit down before the seat is tight", function()
		add("seat_front", "seat_d", "8880")
		expect(kettu:FindFirstChildOfClass("Seat")).toBeNil()
	end)

	it("lets a player sit down on a tight seat", function()
		add("seat_front", "seat_d", "8888")

		expect(sitDown():GetAttribute("UseText")).toBe("Sit down")
		expect(doorText()).toBe("Open door")
	end)

	it("offers its seat to nobody while somebody sits there", function()
		add("seat_front", "seat_d", "8888")
		local seat = kettu:FindFirstChildOfClass("Seat") :: Seat
		local character = newPlayer(seat.Position + Vector3.new(0, 3, 0)).Character :: Model
		local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
		const root = character.PrimaryPart :: BasePart
		root.Anchored = false
		const back = sitDown()

		seat:Sit(humanoid)
		task.wait(0.2)
		expect(seat.Occupant).toBe(humanoid)
		expect(CollectionService:HasTag(back, "Use")).toBe(false)

		const hold = seat:FindFirstChild("SeatWeld") :: Instance
		hold:Destroy()
		task.wait(0.2)
		expect(CollectionService:HasTag(back, "Use")).toBe(true)
	end)

	-- Lets a player sit down with the button. What this gives gets them up again.
	local function seatPlayer(): (Player, () -> ())
		add("seat_front", "seat_d", "8888")
		local seat = kettu:FindFirstChildOfClass("Seat") :: Seat
		local player = newPlayer(seat.Position + Vector3.new(0, 3, 0))
		local character = player.Character :: Model
		const root = character.PrimaryPart :: BasePart
		root.Anchored = false
		uses:Interact(player, `sit:{KETTU}`)
		task.wait(0.2)
		expect(seat.Occupant).toBe(character:FindFirstChildOfClass("Humanoid"))
		local function getOut()
			const hold = seat:FindFirstChild("SeatWeld") :: Instance
			hold:Destroy()
			task.wait(0.2)
			expect(seat.Occupant).toBeNil()
		end
		return player, getOut
	end

	-- Everybody of whom the farm system says that they left a glowing Kettu
	local function hearLeavers(): { Player }
		local leavers: { Player } = {}
		farms.LeftGlowingKettu:Connect(function(farmId: string, player: Player)
			expect(farmId).toBe(FARM)
			table.insert(leavers, player)
		end)
		return leavers
	end

	it("tells who got out of it while the dashboard glowed", function()
		local leavers = hearLeavers()
		add("battery_std", "battery", "888")
		local player, getOut = seatPlayer()
		expect(#leavers).toBe(0)

		getOut()

		expect(#leavers).toBe(1)
		expect(leavers[1]).toBe(player)
	end)

	it("tells nothing when somebody gets out of a dark one", function()
		local leavers = hearLeavers()
		local _, getOut = seatPlayer()

		getOut()

		expect(#leavers).toBe(0)
	end)

	it("tells nothing of somebody who faints in the seat", function()
		local leavers = hearLeavers()
		add("battery_std", "battery", "888")
		local player, getOut = seatPlayer()

		uses:SetState(player, "Survival", "Down")
		getOut()

		expect(#leavers).toBe(0)
	end)

	it("lets a player at the door mean the seat or its bolts", function()
		add("seat_front", "seat_d", "8888")
		local root = kettu.PrimaryPart :: BasePart
		local cushion = (root:FindFirstChild("seat_d") :: Attachment).WorldPosition
		local choices = {
			{
				Key = "sit",
				At = sitDown().WorldPosition,
				Weight = sitDown():GetAttribute("UseWeight") :: number,
			},
			{ Key = "bolts", At = cushion, Weight = 0 },
		}
		local body = PLACE * Vector3.new(-5.5, 3, 0.3)
		local eye = body + Vector3.new(0, 1.5, 0)

		-- What the button is on, when it was on the bolts before
		local function meant(target: Vector3): string?
			return UseRules.choose(choices :: any, body, CFrame.lookAt(eye, target), "bolts")
		end

		expect(meant(Vector3.new(cushion.X, eye.Y, cushion.Z))).toBe("sit")
		expect(meant(cushion)).toBe("bolts")
	end)

	it("gives its place back once the seat gets loose again", function()
		local fitted = add("seat_front", "seat_d", "8888")
		local seat = kettu:FindFirstChildOfClass("Seat") :: Seat
		local button = sitDown()
		local hold = Instance.new("Weld")
		hold.Name = "SeatWeld"
		hold.Parent = seat

		-- As when somebody turns one of its bolts
		fitted.b = "8887"
		parts.SlotChanged:Fire(KETTU, "seat_d")

		expect(CollectionService:HasTag(button, "Use")).toBe(false)
		expect(hold.Parent).toBeNil()
		expect(isCovered()).toBe(false)
	end)

	it("glows once a good battery is tight", function()
		expect(isGlowing()).toBe(false)
		add("battery_std", "battery", "888")
		expect(isGlowing()).toBe(true)
	end)

	it("stays dark with a loose battery", function()
		add("battery_std", "battery", "880")
		expect(isGlowing()).toBe(false)
	end)

	it("stays dark with a dead battery", function()
		add("battery_std", "battery", "888", nil, { Condition = 0 })
		expect(isGlowing()).toBe(false)
	end)

	it("stays dark with an empty battery", function()
		add("battery_std", "battery", "888", nil, { Values = { chg = 0 } })
		expect(isGlowing()).toBe(false)
	end)
end)
