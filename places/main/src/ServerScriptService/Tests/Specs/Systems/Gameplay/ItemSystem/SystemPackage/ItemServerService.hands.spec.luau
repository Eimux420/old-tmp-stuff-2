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
type Uses = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
))

-- Up in the air, away from everything the open place holds.
const HERE = Vector3.new(4000, 800, -4000)
const FAR_AWAY = HERE + Vector3.new(0, 0, 40)
const FARM = "a"
const VAN = "a.van"

local items: Items
local parts: PartService
local saves: Saves
local uses: Uses
-- What a test made, to destroy after it.
local made: { Instance } = {}
local playerCount = 0

beforeEach(function()
	-- The services remember their things and players.
	jest.resetModules()
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/Implementation/_NetSetup"):Init()
	require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	):Init()
	table.insert(made, ReplicatedStorage:FindFirstChild("Remotes") :: Folder)
	parts = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
	)
	items = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
	)
	saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	uses = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
	)
	items:SetModels(ItemModels.build)
	parts:Init()
	playerCount = 0
end)

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function newModel(rootName: string, position: Vector3): (Model, Part)
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = rootName
	root.Size = Vector3.one
	root.Position = position
	root.Parent = model
	model.PrimaryPart = root
	table.insert(made, model)
	return model, root
end

local function addWheel(uid: string): Model
	local wheel = ItemModels.build("wheel_steel")
	wheel:PivotTo(CFrame.new(HERE))
	table.insert(made, wheel)
	items:Adopt({ u = uid, t = "wheel_steel", at = "world", c = 100 }, wheel)
	-- The service makes a folder for its things.
	table.insert(made, wheel.Parent :: Instance)
	return wheel
end

-- The model that stands for a thing now.
local function findPart(uid: string): Model
	for _, model in CollectionService:GetTagged(ItemSharedService.Tag) do
		if
			model:GetAttribute("Uid") == uid
			and model.Parent
			and model.Parent.Name == "CarParts"
		then
			return model :: Model
		end
	end
	error("no model stands for this thing")
end

-- A van with its four cargo places, two behind the other two.
local function addVan(uid: string, position: Vector3): Model
	local van, root = newModel("MassBlock", position)
	root.Anchored = true
	for number = 1, 4 do
		local point = Instance.new("Attachment")
		point.Name = `cargo_{number}`
		point.Position =
			Vector3.new(if number % 2 == 1 then -1 else 1, 0, math.ceil(number / 2) * 2)
		point.Parent = root
	end
	van.Parent = workspace
	items:AddCargo(uid, van)
	return van
end

-- A car with places for a wheel and a battery.
local function addCar(uid: string): Model
	local car, root = newModel("Body", HERE)
	root.Anchored = true
	for _, slotId in { "corner_fl", "wheel_fl", "battery" } do
		local slot = Instance.new("Attachment")
		slot.Name = slotId
		slot.Parent = root
	end
	car.Parent = workspace
	parts:AddCar(uid, car, { "corner_fl" })
	return car
end

-- A table that stands in for a player, as specs cannot make a real one. The
-- first one's user id is 1, the next one's 2.
local function addPlayer(position: Vector3): Player
	playerCount += 1
	local character = newModel("HumanoidRootPart", position)
	Instance.new("Humanoid").Parent = character
	local attributes = Instance.new("Folder")
	local player = {
		UserId = playerCount,
		Name = `Player{playerCount}`,
		Parent = game,
		Kick = function() end,
		Character = character,
		CharacterRemoving = Instance.new("BindableEvent").Event,
		SetAttribute = function(_self: any, name: string, value: any)
			attributes:SetAttribute(name, value)
		end,
		GetAttribute = function(_self: any, name: string): any
			return attributes:GetAttribute(name)
		end,
	}
	items:AddPlayer(player :: any)
	return player :: any
end

local function moveTo(player: Player, position: Vector3)
	local character = player.Character :: Model
	character:PivotTo(CFrame.new(position))
end

local function sitDown(player: Player)
	local character = player.Character :: any
	character.Humanoid.Sit = true
end

local function at(model: Model): any
	return model:GetAttribute("At")
end

local function speed(model: Model): Vector3
	return (model.PrimaryPart :: BasePart).AssemblyLinearVelocity
end

-- How far a thing is from this place.
local function distance(model: Model, position: Vector3): number
	return (model:GetPivot().Position - position).Magnitude
end

describe("carrying", function()
	it("puts a part in the hands of a player who is near it", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)

		items:PickUp(alice, "w1")

		expect(at(wheel)).toBe("hands:1")
	end)

	it("puts a part that somebody gets in their hands, however far away it is", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(FAR_AWAY)

		items:PickUp(alice, "w1")
		expect(at(wheel)).toBe("world")
		items:Give(alice, "w1")
		expect(at(wheel)).toBe("hands:1")
	end)

	it("lets a player carry one part at a time", function()
		local first, second = addWheel("w1"), addWheel("w2")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")

		items:PickUp(alice, "w2")

		expect(at(first)).toBe("hands:1")
		expect(at(second)).toBe("world")
	end)

	it("leaves a part with the player who carries it", function()
		local wheel = addWheel("w1")
		local alice, bob = addPlayer(HERE), addPlayer(HERE)
		items:PickUp(alice, "w1")

		items:PickUp(bob, "w1")

		expect(at(wheel)).toBe("hands:1")
	end)

	it("puts a dropped part in front of its player", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")
		moveTo(alice, FAR_AWAY)

		items:Drop(alice)

		local place = wheel:GetPivot().Position - FAR_AWAY
		expect(at(wheel)).toBe("world")
		expect(place.Magnitude).toBeLessThan(5)
		-- A character that is not turned looks along -Z.
		expect(place.Z).toBeLessThan(0)
	end)

	it("leaves a part with a player who faints, until the server puts it down", function()
		local first, second = addWheel("w1"), addWheel("w2")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")

		uses:SetState(alice, "Survival", "Down")
		items:Update()
		expect(at(first)).toBe("hands:1")
		items:Drop(alice)
		expect(at(first)).toBe("world")

		items:PickUp(alice, "w2")
		expect(at(second)).toBe("world")
	end)

	it("puts a dropped part behind its player when a wall is in front", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(FAR_AWAY)
		moveTo(alice, HERE)
		items:PickUp(alice, "w1")
		moveTo(alice, FAR_AWAY)
		local room, wall = newModel("Wall", FAR_AWAY - Vector3.new(0, 0, 2))
		wall.Anchored = true
		wall.Size = Vector3.new(8, 8, 1)
		room.Parent = workspace

		items:Drop(alice)

		expect(wheel:GetPivot().Position.Z).toBeGreaterThan(FAR_AWAY.Z)
	end)

	-- A part without any speed stays asleep, and hangs in the air.
	it("lets a part fall that is dropped by a player who stands still", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")

		items:Drop(alice)

		expect(speed(wheel).Y).toBeLessThan(0)
	end)

	it("puts down what a leaving player carries", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")

		items:RemovePlayer(alice)

		expect(at(wheel)).toBe("world")
	end)

	it("puts down what a dying player carries", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")
		local character = alice.Character :: any
		character.Humanoid.Health = 0

		items:Update()

		expect(at(wheel)).toBe("world")
	end)

	it("leaves a part with a player who sits down, until they drop it", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")

		sitDown(alice)
		items:Update()
		local inTheSeat = at(wheel)
		items:Drop(alice)

		expect(inTheSeat).toBe("hands:1")
		expect(at(wheel)).toBe("world")
	end)

	it("says that a player carries, and makes them slower with a wheel", function()
		require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/Implementation/_UseSetup"):Init()
		addWheel("w1")
		local alice = addPlayer(HERE)

		items:PickUp(alice, "w1")
		expect(uses:GetState(alice)).toBe("Carrying")
		expect(alice:GetAttribute("SpeedFactor")).toBeCloseTo(0.8)
		expect(alice:GetAttribute("NoRun")).toBe(true)

		items:Drop(alice)
		expect(uses:GetState(alice)).toBe("Walking")
		expect(alice:GetAttribute("SpeedFactor")).toBe(1)
		expect(alice:GetAttribute("NoRun")).toBe(false)
	end)

	it("makes a part again that Roblox destroyed below the world", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1");
		(wheel.PrimaryPart :: BasePart):Destroy()

		items:BringBackLost()

		local new = findPart("w1")
		expect(at(new)).toBe("world")
		expect(distance(new, HERE)).toBeLessThan(0.01)
	end)

	it("brings back a part that fell off the world", function()
		local wheel = addWheel("w1")
		wheel:PivotTo(CFrame.new(HERE - Vector3.new(0, 50, 0)))

		items:BringBackLost()

		expect(distance(wheel, HERE)).toBeLessThan(0.01)
	end)

	it("brings back a part that fell together with its player", function()
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")
		moveTo(alice, HERE - Vector3.new(0, 50, 0))
		wheel:PivotTo(CFrame.new(HERE - Vector3.new(0, 50, 0)))

		local body = (alice.Character :: Model).PrimaryPart :: BasePart
		body.AssemblyLinearVelocity = Vector3.new(0, -60, 0);
		(wheel.PrimaryPart :: BasePart).AssemblyLinearVelocity = Vector3.new(0, -60, 0)

		items:BringBackLost()

		expect(at(wheel)).toBe("world")
		expect(distance(wheel, HERE)).toBeLessThan(0.01)
	end)
end)

describe("a loose thing", function()
	it("stays where it was put, however far that is", function()
		local wheel = addWheel("w1")
		local place = HERE + Vector3.new(3000, 0, 0)
		wheel:PivotTo(CFrame.new(place))

		items:BringBackLost()

		expect(distance(wheel, place)).toBeLessThan(1)
	end)

	it("comes back to where it lay last when it falls off the world", function()
		local wheel = addWheel("w1")
		local root = wheel.PrimaryPart :: BasePart
		root.AssemblyLinearVelocity = Vector3.zero
		wheel:PivotTo(CFrame.new(FAR_AWAY))
		items:BringBackLost()
		wheel:PivotTo(CFrame.new(FAR_AWAY - Vector3.new(0, 50, 0)))
		root.AssemblyLinearVelocity = Vector3.new(0, -60, 0)

		items:BringBackLost()

		expect(distance(wheel, FAR_AWAY)).toBeLessThan(1)
	end)
end)

describe("cargo places", function()
	-- A wheel in the first place, and the player who put it there.
	local function load(): (Model, Player, Model)
		local van = addVan(VAN, HERE)
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")
		items:Store(alice, "w1", "cargo:a.van:1")
		return wheel, alice, van
	end

	it("hold what is loaded fast, and it weighs nothing", function()
		local wheel, alice, van = load()
		local root = wheel.PrimaryPart :: BasePart
		local place = (van.PrimaryPart :: any).cargo_1.WorldPosition

		expect(at(wheel)).toBe("cargo:a.van:1")
		expect((root:FindFirstChild("Held") :: Weld).Part0).toBe(van.PrimaryPart)
		expect(root.Massless).toBe(true)
		expect(root.CanCollide).toBe(false)
		expect(distance(wheel, place)).toBeLessThan(1)
		expect(items:GetCarried(alice)).toBeNil()
		expect(uses:GetState(alice)).toBe("Walking")
	end)

	-- Otherwise the nearest device moves the van against the server, and it tips
	-- over.
	it("leave the van with the one who moves it", function()
		local root = addVan(VAN, HERE).PrimaryPart :: BasePart
		root.Anchored = false
		root:SetNetworkOwner(nil)
		addWheel("w1")
		local alice = addPlayer(HERE + Vector3.new(0, 0, 2))
		items:PickUp(alice, "w1")
		moveTo(alice, HERE + Vector3.new(0, 0, 8))

		items:Store(alice, "w1", "cargo:a.van:1")

		expect(root:GetNetworkOwnershipAuto()).toBe(false)
		expect(root:GetNetworkOwner()).toBeNil()
	end)

	it("give a thing back into empty hands", function()
		local wheel, alice = load()

		items:Take(alice, "w1", "cargo:a.van:1")

		expect(at(wheel)).toBe("hands:1")
	end)

	it("take one thing each", function()
		local first, alice = load()
		local second = addWheel("w2")
		items:PickUp(alice, "w2")

		items:Store(alice, "w2", "cargo:a.van:1")
		expect(at(second)).toBe("hands:1")

		items:Store(alice, "w2", "cargo:a.van:2")
		expect(at(second)).toBe("cargo:a.van:2")
		expect(at(first)).toBe("cargo:a.van:1")
	end)

	it("can all be reached from the nearest one", function()
		addVan(VAN, HERE)
		local wheel = addWheel("w1")
		-- 7 studs from the last place, and 9 from the first
		local alice = addPlayer(HERE + Vector3.new(0, 0, 2))
		items:PickUp(alice, "w1")
		moveTo(alice, HERE + Vector3.new(0, 0, 11))

		items:Store(alice, "w1", "cargo:a.van:1")

		expect(at(wheel)).toBe("cargo:a.van:1")

		items:Take(alice, "w1", "cargo:a.van:1")

		expect(at(wheel)).toBe("hands:1")
	end)

	it("give nothing from a van that is gone", function()
		local wheel, alice, van = load()
		van:Destroy()

		items:Take(alice, "w1", "cargo:a.van:1")
		expect(items:GetCarried(alice)).toBeNil()

		items:BringBackLost()
		items:PickUp(alice, "w1")
		expect(at(wheel)).toBe("hands:1")
		expect((wheel.PrimaryPart :: BasePart).CanQuery).toBe(true)
	end)

	it("are free again once their thing is out", function()
		local wheel, alice = load()
		items:Take(alice, "w1", "cargo:a.van:1")

		items:Store(alice, "w1", "cargo:a.van:1")

		expect(at(wheel)).toBe("cargo:a.van:1")
	end)

	it("do nothing for a player who is too far away, sits, or has full hands", function()
		local wheel = load()
		addWheel("w2")
		local far, sitting, full = addPlayer(FAR_AWAY), addPlayer(HERE), addPlayer(HERE)
		sitDown(sitting)
		items:PickUp(full, "w2")

		for _, player in { far, sitting, full } do
			items:Take(player, "w1", "cargo:a.van:1")
		end

		expect(at(wheel)).toBe("cargo:a.van:1")
	end)

	it("do nothing for a place that no van has", function()
		addVan(VAN, HERE)
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")

		for _, place in { "cargo:a.van:5", "cargo:b.van:1", "world", "car:a.van:cargo_1" } do
			items:Store(alice, "w1", place)
		end

		expect(at(wheel)).toBe("hands:1")
	end)

	it("lay their things down when their van is gone", function()
		local wheel, _, van = load()
		items:BringBackLost()
		van:Destroy()

		items:BringBackLost()

		expect(at(wheel)).toBe("world")
		expect(distance(wheel, HERE)).toBeLessThan(6)
	end)
end)

describe("a car that is gone", function()
	it("leaves somebody else's part behind", function()
		local car = addCar("b.kettu")
		local wheel = addWheel("w1")
		local alice = addPlayer(HERE)
		items:PickUp(alice, "w1")
		parts:Fit(alice, "w1", "wheel_fl")
		expect(at(wheel)).toBe("car:b.kettu:wheel_fl")

		car:Destroy()
		-- What the car's own signal does in the game
		parts:AddCar("b.kettu", newModel("Body", FAR_AWAY), {})

		expect(at(wheel)).toBe("world")
	end)
end)

describe("the save of a farm", function()
	const YARD =
		{ Middle = CFrame.new(HERE), Size = Vector2.new(20, 20), Return = HERE + Vector3.xAxis * 5 }

	local alice: Player

	beforeEach(function()
		saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
		alice = addPlayer(HERE)
		-- The farm of the player with the user id 10
		saves:OpenAsync({
			UserId = 10,
			Name = "Owner",
			Parent = game,
			Kick = function() end,
			GetAttribute = function() end,
		} :: any)
		items:PutBack(FARM, YARD)
	end)

	local function add(): string
		local uid = items:Add(FARM, { Type = "battery_std", At = CFrame.new(HERE) })
		table.insert(made, findPart(uid).Parent :: Instance)
		return uid
	end

	local function record(): Types.PartRecord
		return items:List(FARM)[1]
	end

	it("has what somebody holds at the place where the farm wants it", function()
		local uid = add()
		items:PickUp(alice, uid)
		moveTo(alice, FAR_AWAY)

		expect(record().at).toBe("world")
		expect(record().p).toEqual({ 5, 0, 0 })
	end)

	it("keeps what lies in the farm's own van in its place", function()
		addVan(VAN, HERE)
		local uid = add()
		items:PickUp(alice, uid)
		items:Store(alice, uid, "cargo:a.van:3")

		expect(record().at).toBe("cargo:a.van:3")
		expect(record().p).toBeNil()
	end)

	it("has what lies in another van where that van stands", function()
		addVan("stray1", HERE)
		local uid = add()
		items:PickUp(alice, uid)
		items:Store(alice, uid, "cargo:stray1:3")

		expect(record().at).toBe("world")
	end)

	it("brings what was in the van as soon as the van is there", function()
		local van = addVan(VAN, HERE)
		local uid = add()
		items:PickUp(alice, uid)
		items:Store(alice, uid, "cargo:a.van:3")
		saves.FarmSaving:Fire(FARM)
		items:TakeAway(FARM)
		van:Destroy()
		expect(items:Find(uid)).toBeNil()

		items:PutBack(FARM, YARD)
		addVan(VAN, FAR_AWAY)

		local place = items:Find(uid) :: CFrame
		expect((place.Position - FAR_AWAY).Magnitude).toBeLessThan(6)
	end)

	it("has a part on somebody else's car at home", function()
		addCar("b.kettu")
		local uid = add()
		items:PickUp(alice, uid)
		parts:Fit(alice, uid, "battery")
		expect(at(findPart(uid))).toBe("car:b.kettu:battery")

		expect(record().at).toBe("world")
		expect(record().p).toEqual({ 5, 0, 0 })
	end)

	it("sends a thing home whose carrier leaves the game", function()
		local uid = add()
		items:PickUp(alice, uid)
		moveTo(alice, FAR_AWAY)

		items:RemovePlayer(alice)

		expect(at(findPart(uid))).toBe("world")
		expect(distance(findPart(uid), YARD.Return)).toBeLessThan(0.1)
	end)
end)

describe("a box", function()
	const YARD = { Middle = CFrame.new(HERE), Size = Vector2.new(20, 20), Return = HERE }
	const BOX = "a.motor"
	const IN_BOX = "box:a.motor"

	local alice: Player
	local crate: Part

	beforeEach(function()
		saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
		alice = addPlayer(HERE)
		saves:OpenAsync({
			UserId = 10,
			Name = "Owner",
			Parent = game,
			Kick = function() end,
			GetAttribute = function() end,
		} :: any)
		items:PutBack(FARM, YARD)
		local model
		model, crate = newModel("Crate", HERE)
		crate.Anchored = true
		model.Parent = workspace
		items:AddBox({ Id = BOX, At = crate, Title = "MOTOR" })
	end)

	local function inside(): { ItemSharedService.Inside }
		return ItemSharedService:ReadInside(crate:GetAttribute("BoxInside") :: string)
	end

	local function put(partType: string, condition: number): string
		return items:Add(FARM, { Type = partType, At = IN_BOX, Condition = condition })
	end

	it("tells what is in it, the good things first", function()
		local cracked = put("pistons_1300", 0)
		local good = put("cam_stock", 75)

		expect(inside()).toEqual({
			{ Uid = good, Type = "cam_stock", State = "good" },
			{ Uid = cracked, Type = "pistons_1300", State = "broken" },
		})
	end)

	it("gives a thing into empty hands, and has it no more", function()
		local uid = put("battery_std", 75)

		items:Take(alice, uid, IN_BOX)
		table.insert(made, findPart(uid).Parent :: Instance)

		expect(at(findPart(uid))).toBe("hands:1")
		expect(inside()).toEqual({})
	end)

	it("gives a thing to one player only", function()
		local bob = addPlayer(HERE)
		local uid = put("battery_std", 75)
		items:Take(alice, uid, IN_BOX)
		table.insert(made, findPart(uid).Parent :: Instance)

		items:Take(bob, uid, IN_BOX)

		expect(at(findPart(uid))).toBe("hands:1")
	end)

	it("gives nothing to a player who is too far away, sits, or has full hands", function()
		local uid, other = put("battery_std", 75), put("battery_std", 75)
		moveTo(alice, FAR_AWAY)
		items:Take(alice, uid, IN_BOX)
		expect(#inside()).toBe(2)

		moveTo(alice, HERE)
		items:Take(alice, other, IN_BOX)
		table.insert(made, findPart(other).Parent :: Instance)
		items:Take(alice, uid, IN_BOX)
		expect(#inside()).toBe(1)

		items:Drop(alice)
		sitDown(alice)
		items:Take(alice, uid, IN_BOX)
		expect(#inside()).toBe(1)
	end)

	it("gives nothing once it is gone", function()
		local uid = put("battery_std", 75)
		crate:Destroy()

		items:Take(alice, uid, IN_BOX)

		expect(items:Find(uid)).toBeNil()
		expect(items:List(FARM)[1].at).toBe(IN_BOX)
	end)

	it("lets what is in it be read, in a copy", function()
		local uid = put("battery_std", 75);
		(items:Read(uid) :: any).c = 1

		expect((items:Read(uid) :: any).c).toBe(75)
		expect(items:Read("a.none")).toBeNil()
	end)
end)
