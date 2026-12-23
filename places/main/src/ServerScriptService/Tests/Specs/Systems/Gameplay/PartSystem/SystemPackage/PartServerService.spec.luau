--!strict

const CollectionService = game:GetService("CollectionService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FitRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/FitRules")
const PartSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartSharedService"
)

type Service = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
))
type Uses = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
))

const TIGHTEN, LOOSEN = PartSharedService.Tighten, PartSharedService.Loosen

-- Up in the air, away from everything the open place holds.
const CAR = Vector3.new(4000, 800, 4000)
const NEAR_CAR = CAR + Vector3.new(0, 0, 4)
const FAR_AWAY = CAR + Vector3.new(0, 0, 40)

local service: Service
local uses: Uses
-- What a test made, to destroy after it.
local made: { Instance } = {}
local playerCount = 0

beforeEach(function()
	jest.useFakeTimers()
	-- The service remembers its cars, parts and players.
	jest.resetModules()
	service = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
	)
	uses = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
	)
	playerCount = 0
end)

afterEach(function()
	jest.useRealTimers()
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

local function addPoint(root: Part, name: string, position: Vector3)
	local point = Instance.new("Attachment")
	point.Name = name
	point.Position = position
	point.Parent = root
end

-- A car with places for the front left corner, its wheel and the grille cover.
local function addCar(uid: string, position: Vector3, builtIn: { string }): Part
	local car, root = newModel("Body", position)
	root.Anchored = true
	addPoint(root, "corner_fl", Vector3.new(0.5, 0, 0))
	addPoint(root, "wheel_fl", Vector3.new(1, 0, 0))
	addPoint(root, "grille", Vector3.new(0, 0, 0.5))
	service:AddCar(uid, car, builtIn)
	return root
end

local function addPart(uid: string, partType: string, at: string, bolts: string?): Model
	local part, root = newModel("Body", NEAR_CAR)
	addPoint(root, "Mount", Vector3.new(0, 0, 0.5))
	for bolt = 1, FitRules.boltCount(partType) do
		addPoint(root, `Bolt{bolt}`, Vector3.zero)
	end
	service:AddPart({ u = uid, t = partType, at = at, b = bolts, c = 100 }, part)
	-- The service makes a folder for its parts.
	table.insert(made, part.Parent :: Instance)
	return part
end

-- The model that stands for a part now.
local function findPart(uid: string): Model
	for _, part in CollectionService:GetTagged(PartSharedService.CarPartTag) do
		if part:GetAttribute("Uid") == uid and part.Parent and part.Parent.Name == "CarParts" then
			return part :: Model
		end
	end
	error("no model stands for this part")
end

local function addLooseWheel(uid: string): Model
	return addPart(uid, "wheel_steel", "world")
end

-- A car that has nothing but a front left wheel on its corner.
local function addFittedWheel(bolts: string): Model
	addCar("v1", CAR, { "corner_fl" })
	return addPart("w1", "wheel_steel", "car:v1:wheel_fl", bolts)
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
		Character = character,
		CharacterRemoving = Instance.new("BindableEvent").Event,
		SetAttribute = function(_self: any, name: string, value: any)
			attributes:SetAttribute(name, value)
		end,
		GetAttribute = function(_self: any, name: string): any
			return attributes:GetAttribute(name)
		end,
	}
	service:AddPlayer(player :: any)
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

-- Lets time go by while the server counts the bolt steps.
local function pass(seconds: number)
	for _ = 1, math.round(seconds * 20) do
		jest.advanceTimersByTime(50)
		service:Update()
	end
end

local function turn(player: Player, bolt: number, mode: string)
	service:Bolt(player, "v1", "wheel_fl", bolt, mode)
end

-- Turns a bolt one step tighter.
local function tap(player: Player, bolt: number)
	turn(player, bolt, TIGHTEN)
	turn(player, bolt, PartSharedService:StopMode(1))
end

local function at(part: Model): any
	return part:GetAttribute("At")
end

local function bolts(part: Model): any
	return part:GetAttribute("Bolts")
end

local function speed(part: Model): Vector3
	return (part.PrimaryPart :: BasePart).AssemblyLinearVelocity
end

-- How far a part is from this place.
local function distance(part: Model, position: Vector3): number
	return (part:GetPivot().Position - position).Magnitude
end

describe("PartServerService carrying", function()
	it("puts a part in the hands of a player who is near it", function()
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)

		service:PickUp(alice, "w1")

		expect(at(wheel)).toBe("hands:1")
	end)

	it("lets a player carry one part at a time", function()
		local first, second = addLooseWheel("w1"), addLooseWheel("w2")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")

		service:PickUp(alice, "w2")

		expect(at(first)).toBe("hands:1")
		expect(at(second)).toBe("world")
	end)

	it("leaves a part with the player who carries it", function()
		local wheel = addLooseWheel("w1")
		local alice, bob = addPlayer(NEAR_CAR), addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")

		service:PickUp(bob, "w1")

		expect(at(wheel)).toBe("hands:1")
	end)

	it("puts a dropped part in front of its player", function()
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")
		moveTo(alice, FAR_AWAY)

		service:Drop(alice)

		local place = wheel:GetPivot().Position - FAR_AWAY
		expect(at(wheel)).toBe("world")
		expect(place.Magnitude).toBeLessThan(5)
		-- A character that is not turned looks along -Z.
		expect(place.Z).toBeLessThan(0)
	end)

	it("puts a dropped part behind its player when a wall is in front", function()
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(FAR_AWAY)
		moveTo(alice, NEAR_CAR)
		service:PickUp(alice, "w1")
		moveTo(alice, FAR_AWAY)
		local room, wall = newModel("Wall", FAR_AWAY - Vector3.new(0, 0, 2))
		wall.Anchored = true
		wall.Size = Vector3.new(8, 8, 1)
		room.Parent = workspace

		service:Drop(alice)

		expect(wheel:GetPivot().Position.Z).toBeGreaterThan(FAR_AWAY.Z)
	end)

	-- A part without any speed stays asleep, and hangs in the air.
	it("lets a part fall that is dropped by a player who stands still", function()
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")

		service:Drop(alice)

		expect(speed(wheel).Y).toBeLessThan(0)
	end)

	it("puts down what a leaving player carries", function()
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")

		service:RemovePlayer(alice)

		expect(at(wheel)).toBe("world")
	end)

	it("puts down what a dying player carries", function()
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")
		local character = alice.Character :: any
		character.Humanoid.Health = 0

		service:Update()

		expect(at(wheel)).toBe("world")
	end)

	it("leaves a part with a player who sits down, until they drop it", function()
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")

		sitDown(alice)
		service:Update()
		local inTheSeat = at(wheel)
		service:Drop(alice)

		expect(inTheSeat).toBe("hands:1")
		expect(at(wheel)).toBe("world")
	end)

	it("says that a player carries, and makes them slower with a wheel", function()
		require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/Implementation/_UseSetup"):Init()
		addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)

		service:PickUp(alice, "w1")
		expect(uses:GetState(alice)).toBe("Carrying")
		expect(alice:GetAttribute("SpeedFactor")).toBeCloseTo(0.8)
		expect(alice:GetAttribute("NoRun")).toBe(true)

		service:Drop(alice)
		expect(uses:GetState(alice)).toBe("Walking")
		expect(alice:GetAttribute("SpeedFactor")).toBe(1)
		expect(alice:GetAttribute("NoRun")).toBe(false)
	end)

	it("makes a part again that Roblox destroyed below the world", function()
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1");
		(wheel.PrimaryPart :: BasePart):Destroy()

		service:BringBackLost()

		local new = findPart("w1")
		expect(at(new)).toBe("world")
		expect(distance(new, NEAR_CAR)).toBeLessThan(0.01)
	end)

	it("brings back a part that fell off the world", function()
		local wheel = addLooseWheel("w1")
		wheel:PivotTo(CFrame.new(NEAR_CAR - Vector3.new(0, 50, 0)))

		service:BringBackLost()

		expect(distance(wheel, NEAR_CAR)).toBeLessThan(0.01)
	end)

	it("brings back a part that fell together with its player", function()
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")
		moveTo(alice, NEAR_CAR - Vector3.new(0, 50, 0))
		wheel:PivotTo(CFrame.new(NEAR_CAR - Vector3.new(0, 50, 0)))

		service:BringBackLost()

		expect(at(wheel)).toBe("world")
		expect(distance(wheel, NEAR_CAR)).toBeLessThan(0.01)
	end)
end)

describe("PartServerService fitting", function()
	it("puts a part on its slot, with its bolts loose", function()
		local car = addCar("v1", CAR, { "corner_fl" })
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")

		service:Fit(alice, "w1", "wheel_fl")

		expect(at(wheel)).toBe("car:v1:wheel_fl")
		expect(bolts(wheel)).toBe("0000")
		-- The two points meet: the wheel's Mount and the car's slot.
		local mount = (wheel.PrimaryPart :: any).Mount.WorldPosition
		local slot = (car :: any).wheel_fl.WorldPosition
		expect((mount - slot).Magnitude).toBeLessThan(0.01)
	end)

	it("leaves a part in the hands when its slot is not ready for it", function()
		-- Without its corner there is nothing to put the wheel on.
		addCar("v1", CAR, {})
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")

		service:Fit(alice, "w1", "wheel_fl")

		expect(at(wheel)).toBe("hands:1")
	end)

	it("takes the nearer of two cars", function()
		addCar("v1", NEAR_CAR + Vector3.new(0, 0, 5), { "corner_fl" })
		addCar("v2", NEAR_CAR + Vector3.new(0, 0, -3), { "corner_fl" })
		addCar("v3", NEAR_CAR + Vector3.new(0, 0, 6), { "corner_fl" })
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")

		service:Fit(alice, "w1", "wheel_fl")

		expect(at(wheel)).toBe("car:v2:wheel_fl")
	end)

	it("wants a point for each bolt of the part", function()
		local wheel, root = newModel("Body", NEAR_CAR)
		addPoint(root, "Mount", Vector3.zero)
		for bolt = 1, 3 do
			addPoint(root, `Bolt{bolt}`, Vector3.zero)
		end

		expect(function()
			service:AddPart({ u = "w1", t = "wheel_steel", at = "world", c = 100 }, wheel)
		end).toThrow("a point for each bolt")
	end)

	it("starts with a part on the car when its record says so", function()
		local wheel = addFittedWheel("8800")

		expect(bolts(wheel)).toBe("8800")
		expect(distance(wheel, CAR)).toBeLessThan(2)
	end)
end)

describe("PartServerService bolts", function()
	it.each({
		{ Tool = "wrench", Steps = 2 },
		{ Tool = "socket_set", Steps = 4 },
		{ Tool = "ratchet", Steps = 7 },
	})("turns a bolt $Steps steps in 0.75 seconds with the $Tool", function(row)
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)
		service:PickUp(alice, row.Tool)

		turn(alice, 1, TIGHTEN)
		pass(0.75)

		expect(bolts(wheel)).toBe(`{row.Steps}000`)
	end)

	it("loosens a bolt in three quarters of the time", function()
		local wheel = addFittedWheel("8888")
		local alice = addPlayer(NEAR_CAR)

		-- With the wrench a step back takes 0.225 seconds.
		turn(alice, 1, LOOSEN)
		pass(0.7)

		expect(bolts(wheel)).toBe("5888")
	end)

	it("ends a turn at the step the player let go at", function()
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)
		turn(alice, 1, TIGHTEN)
		pass(0.35)

		turn(alice, 1, PartSharedService:StopMode(2))
		pass(2)

		expect(bolts(wheel)).toBe("2000")
	end)

	it("gives no steps for a stop that claims more than there was time for", function()
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)

		turn(alice, 1, TIGHTEN)
		turn(alice, 1, PartSharedService:StopMode(8))
		pass(0.35)

		expect(bolts(wheel)).toBe("1000")
	end)

	it("stops a turn when its player walks away", function()
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)
		turn(alice, 1, TIGHTEN)
		pass(0.35)

		moveTo(alice, FAR_AWAY)
		pass(2)

		expect(bolts(wheel)).toBe("1000")
	end)

	it("stops a turn when its player sits down", function()
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)
		turn(alice, 1, TIGHTEN)
		pass(0.35)

		sitDown(alice)
		pass(2)

		expect(bolts(wheel)).toBe("1000")
	end)

	it("says that a player bolts, until the last turn is over", function()
		addFittedWheel("6000")
		local alice = addPlayer(NEAR_CAR)

		turn(alice, 1, TIGHTEN)
		expect(uses:GetState(alice)).toBe("Bolting")
		pass(0.35)
		expect(uses:GetState(alice)).toBe("Bolting")
		pass(0.35)
		expect(uses:GetState(alice)).toBe("Walking")

		turn(alice, 2, TIGHTEN)
		moveTo(alice, FAR_AWAY)
		pass(0.1)
		expect(uses:GetState(alice)).toBe("Walking")
	end)

	it("keeps a bolt for the player who turns it", function()
		local wheel = addFittedWheel("4000")
		local alice, bob = addPlayer(NEAR_CAR), addPlayer(NEAR_CAR)
		turn(alice, 1, TIGHTEN)

		turn(bob, 1, LOOSEN)
		-- Bob's last step back would come after Alice's first step on.
		pass(0.5)

		expect(bolts(wheel)).toBe("5000")
	end)

	it("lets another player turn a bolt that was let go", function()
		local wheel = addFittedWheel("4000")
		local alice, bob = addPlayer(NEAR_CAR), addPlayer(NEAR_CAR)
		turn(alice, 1, TIGHTEN)
		turn(alice, 1, PartSharedService:StopMode(1))
		pass(0.35)

		turn(bob, 1, LOOSEN)
		pass(0.25)

		expect(bolts(wheel)).toBe("4000")
	end)

	it("takes no fourth bolt while the first one is not done", function()
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)

		for bolt = 1, 4 do
			tap(alice, bolt)
		end
		pass(2)

		expect(bolts(wheel)).toBe("1110")
	end)

	it("takes a fourth bolt as soon as the first one is done", function()
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)
		for bolt = 1, 3 do
			tap(alice, bolt)
		end
		-- The first bolt's step is over at 0.3 seconds, and not counted yet.
		jest.advanceTimersByTime(310)

		tap(alice, 4)
		pass(2)

		expect(bolts(wheel)).toBe("1111")
	end)

	it("lets two players turn two bolts at the same time", function()
		local wheel = addFittedWheel("0000")
		local alice, bob = addPlayer(NEAR_CAR), addPlayer(NEAR_CAR)

		turn(alice, 1, TIGHTEN)
		turn(bob, 2, TIGHTEN)
		pass(0.35)

		expect(bolts(wheel)).toBe("1100")
	end)

	it.each({
		{
			Case = "a bolt the part does not have",
			Car = "v1",
			Slot = "wheel_fl",
			Bolt = 5,
			Mode = TIGHTEN,
		},
		{ Case = "a word that is no turn", Car = "v1", Slot = "wheel_fl", Bolt = 1, Mode = "spin" },
		{
			Case = "a slot with nothing in it",
			Car = "v1",
			Slot = "corner_fl",
			Bolt = 1,
			Mode = TIGHTEN,
		},
		{
			Case = "a car that is not there",
			Car = "v9",
			Slot = "wheel_fl",
			Bolt = 1,
			Mode = TIGHTEN,
		},
	})("does nothing for $Case", function(row)
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)

		service:Bolt(alice, row.Car, row.Slot, row.Bolt, row.Mode)
		pass(1)

		expect(bolts(wheel)).toBe("0000")
	end)
end)

describe("PartServerService taking off", function()
	it.each({
		{ Case = "a part with loose bolts", Bolts = "0000", At = "hands:1" },
		{ Case = "a part that one bolt still holds", Bolts = "0001", At = "car:v1:wheel_fl" },
	})("leaves $Case at $At", function(row)
		local wheel = addFittedWheel(row.Bolts)
		local alice = addPlayer(NEAR_CAR)

		service:LiftOff(alice, "v1", "wheel_fl")

		expect(at(wheel)).toBe(row.At)
	end)

	it.each({
		{ Case = "who fitted it, soon after", IsFitter = true, After = 9, At = "hands:1" },
		{ Case = "who fitted it, too late", IsFitter = true, After = 12, At = "car:v1:wheel_fl" },
		{ Case = "somebody else, soon after", IsFitter = false, After = 1, At = "car:v1:wheel_fl" },
	})("leaves a bolted part at $At when it is taken back by $Case", function(row)
		addCar("v1", CAR, { "corner_fl" })
		local wheel = addLooseWheel("w1")
		local alice, bob = addPlayer(NEAR_CAR), addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")
		service:Fit(alice, "w1", "wheel_fl")
		turn(alice, 1, TIGHTEN)
		pass(row.After)

		service:LiftOff(if row.IsFitter then alice else bob, "v1", "wheel_fl")

		expect(at(wheel)).toBe(row.At)
	end)

	it("takes off a part that has no bolts", function()
		addCar("v1", CAR, {})
		local cover = addPart("g1", "grille_cover", "car:v1:grille")
		local alice = addPlayer(NEAR_CAR)

		service:LiftOff(alice, "v1", "grille")

		expect(at(cover)).toBe("hands:1")
	end)

	it("keeps a part on while another player turns one of its bolts", function()
		local wheel = addFittedWheel("0000")
		local alice, bob = addPlayer(NEAR_CAR), addPlayer(NEAR_CAR)
		turn(bob, 1, TIGHTEN)

		service:LiftOff(alice, "v1", "wheel_fl")

		expect(at(wheel)).toBe("car:v1:wheel_fl")
	end)

	it("keeps a part on while another part sits on it", function()
		addCar("v1", CAR, {})
		local corner = addPart("c1", "corner_front", "car:v1:corner_fl", "00000")
		addPart("w1", "wheel_steel", "car:v1:wheel_fl", "0000")
		local alice = addPlayer(NEAR_CAR)

		service:LiftOff(alice, "v1", "corner_fl")

		expect(at(corner)).toBe("car:v1:corner_fl")
	end)

	it("lets the bolts of a part under another one go tighter, but not looser", function()
		addCar("v1", CAR, {})
		local corner = addPart("c1", "corner_front", "car:v1:corner_fl", "44444")
		addPart("w1", "wheel_steel", "car:v1:wheel_fl", "0000")
		local alice = addPlayer(NEAR_CAR)

		service:Bolt(alice, "v1", "corner_fl", 1, LOOSEN)
		pass(0.35)
		service:Bolt(alice, "v1", "corner_fl", 2, TIGHTEN)
		pass(0.35)

		expect(bolts(corner)).toBe("45444")
	end)
end)

describe("PartServerService Know-how", function()
	-- Alice fits the wheel and tightens three bolts, and Bob the last one.
	local function fitTogether(): (Player, Player)
		addCar("v1", CAR, { "corner_fl" })
		addLooseWheel("w1")
		local alice, bob = addPlayer(NEAR_CAR), addPlayer(NEAR_CAR)
		service:PickUp(alice, "w1")
		service:Fit(alice, "w1", "wheel_fl")
		for bolt = 1, 3 do
			turn(alice, bolt, TIGHTEN)
			pass(2.5)
		end
		turn(bob, 4, TIGHTEN)
		pass(2.5)
		return alice, bob
	end

	it("counts a fit for everyone who turned one of its bolts", function()
		local alice, bob = fitTogether()
		local carol = addPlayer(NEAR_CAR)

		local fits = {}
		for _, player in { alice, bob, carol } do
			table.insert(fits, PartSharedService:FitsOf(player, "wheel_steel"))
		end

		expect(fits).toEqual({ 1, 1, 0 })
	end)

	it("counts no second fit for a bolt that is loosened and tightened again", function()
		local _, bob = fitTogether()

		turn(bob, 4, LOOSEN)
		pass(1)
		turn(bob, 4, TIGHTEN)
		pass(2.5)

		expect(PartSharedService:FitsOf(bob, "wheel_steel")).toBe(1)
	end)
end)

describe("PartServerService requests", function()
	-- Which requests work for a player that change did something to.
	local function whichWork(change: (player: Player) -> ()): { string }
		local work: { string } = {}
		addCar("v1", CAR, { "corner_fl" })
		local loose = addLooseWheel("w1")
		local picker = addPlayer(NEAR_CAR)
		change(picker)
		service:PickUp(picker, "w1")
		if at(loose) ~= "world" then
			table.insert(work, "PickUp")
		end

		local held = addLooseWheel("w2")
		local fitter = addPlayer(NEAR_CAR)
		service:PickUp(fitter, "w2")
		change(fitter)
		service:Fit(fitter, "w2", "wheel_fl")
		if at(held) == "car:v1:wheel_fl" then
			table.insert(work, "Fit")
		end

		addCar("v2", CAR, { "corner_fl" })
		local fitted = addPart("w3", "wheel_steel", "car:v2:wheel_fl", "0000")
		local worker = addPlayer(NEAR_CAR)
		change(worker)
		service:Bolt(worker, "v2", "wheel_fl", 1, TIGHTEN)
		pass(0.35)
		if bolts(fitted) ~= "0000" then
			table.insert(work, "Bolt")
		end

		addCar("v3", CAR, { "corner_fl" })
		local resting = addPart("w4", "wheel_steel", "car:v3:wheel_fl", "0000")
		local remover = addPlayer(NEAR_CAR)
		change(remover)
		service:LiftOff(remover, "v3", "wheel_fl")
		if at(resting) ~= "car:v3:wheel_fl" then
			table.insert(work, "LiftOff")
		end
		return work
	end

	it("does nothing for a player who is too far away", function()
		local work = whichWork(function(player: Player)
			moveTo(player, FAR_AWAY)
		end)

		expect(work).toEqual({})
	end)

	it("does nothing for a dead player", function()
		local work = whichWork(function(player: Player)
			local character = player.Character :: any
			character.Humanoid.Health = 0
		end)

		expect(work).toEqual({})
	end)

	it("does nothing for a player who sits", function()
		local work = whichWork(sitDown)

		expect(work).toEqual({})
	end)
end)

describe("RemovePart", function()
	it("takes a part out of somebody's hands", function()
		addLooseWheel("w1")
		local player = addPlayer(NEAR_CAR)
		service:PickUp(player, "w1")

		service:RemovePart("w1")

		expect(service:IsCarrying(player)).toBe(false)
		expect(uses:GetState(player)).toBe("Walking")
		expect(service:FindPart("w1")).toBeNil()
	end)

	it("empties the slot of a part on a car, also while somebody turns its bolt", function()
		addFittedWheel("0000")
		local player = addPlayer(NEAR_CAR)
		turn(player, 1, TIGHTEN)

		service:RemovePart("w1")
		pass(0.5)
		addLooseWheel("w2")
		service:PickUp(player, "w2")
		service:Fit(player, "w2", "wheel_fl")

		expect(at(findPart("w2"))).toBe("car:v1:wheel_fl")
	end)
end)
