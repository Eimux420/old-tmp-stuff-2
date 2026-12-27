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

const FitRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/FitRules")
const PartSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartSharedService"
)

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const KnowHowDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/Implementation/KnowHowDrawer"
)
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")

type Items = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
))
type Service = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
))
type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))
type Uses = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
))

const TIGHTEN, LOOSEN = PartSharedService.Tighten, PartSharedService.Loosen

-- Up in the air, away from everything the open place holds.
const CAR = Vector3.new(4000, 800, 4000)
const NEAR_CAR = CAR + Vector3.new(0, 0, 4)
const FAR_AWAY = CAR + Vector3.new(0, 0, 40)

local items: Items
local service: Service
local uses: Uses
-- What a test made, to destroy after it.
local made: { Instance } = {}
local playerCount = 0

beforeEach(function()
	jest.useFakeTimers()
	-- The service remembers its cars, parts and players.
	jest.resetModules()
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/Implementation/_NetSetup"):Init()
	require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	):Init()
	items = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
	)
	service = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
	)
	uses = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
	)
	service:Init()
	table.insert(made, ReplicatedStorage:FindFirstChild("Remotes") :: Folder)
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

local function addPart(
	uid: string,
	partType: string,
	at: string,
	bolts: string?,
	condition: number?
): Model
	local part, root = newModel("Body", NEAR_CAR)
	addPoint(root, "Mount", Vector3.new(0, 0, 0.5))
	for bolt = 1, FitRules.boltCount(partType) do
		addPoint(root, `Bolt{bolt}`, Vector3.zero)
	end
	service:AddPart({ u = uid, t = partType, at = at, b = bolts, c = condition or 100 }, part)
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
local function addFittedWheel(bolts: string, condition: number?): Model
	addCar("v1", CAR, { "corner_fl" })
	return addPart("w1", "wheel_steel", "car:v1:wheel_fl", bolts, condition)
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
		Name = `Player{playerCount}`,
		Parent = game,
		Kick = function() end,
		CharacterRemoving = Instance.new("BindableEvent").Event,
		SetAttribute = function(_self: any, name: string, value: any)
			attributes:SetAttribute(name, value)
		end,
		GetAttribute = function(_self: any, name: string): any
			return attributes:GetAttribute(name)
		end,
	}
	items:AddPlayer(player :: any)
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

-- How far a part is from this place.
local function distance(part: Model, position: Vector3): number
	return (part:GetPivot().Position - position).Magnitude
end

describe("PartServerService on a car that nobody may work on", function()
	it("does nothing, and says why", function()
		addCar("a.1", CAR, { "corner_fl" })
		local wheel = addPart("w1", "wheel_steel", "car:a.1:wheel_fl", "1000")
		local alice = addPlayer(NEAR_CAR)
		local hud = require(
			"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
		) :: any
		hud.Refuse = jest.fn()
		require("@game/ServerScriptService/Modules/Utilities/Permissions"):SetRule(function()
			return false, "Its owner has left"
		end)

		service:Bolt(alice, "a.1", "wheel_fl", 2, TIGHTEN)
		service:Bolt(alice, "a.1", "wheel_fl", 1, LOOSEN)
		pass(3)

		expect(bolts(wheel)).toBe("1000")
		expect(hud.Refuse).toHaveBeenCalledTimes(2)
		expect(hud.Refuse).toHaveBeenLastCalledWith(hud, alice, "Its owner has left")
	end)
end)

describe("PartServerService fitting", function()
	it("puts a part on its slot, with its bolts loose", function()
		local car = addCar("v1", CAR, { "corner_fl" })
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		items:PickUp(alice, "w1")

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
		items:PickUp(alice, "w1")

		service:Fit(alice, "w1", "wheel_fl")

		expect(at(wheel)).toBe("hands:1")
	end)

	it("takes the nearer of two cars", function()
		addCar("v1", NEAR_CAR + Vector3.new(0, 0, 5), { "corner_fl" })
		addCar("v2", NEAR_CAR + Vector3.new(0, 0, -3), { "corner_fl" })
		addCar("v3", NEAR_CAR + Vector3.new(0, 0, 6), { "corner_fl" })
		local wheel = addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		items:PickUp(alice, "w1")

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
		service:SetTool(alice, row.Tool)

		turn(alice, 1, TIGHTEN)
		pass(0.75)

		expect(bolts(wheel)).toBe(`{row.Steps}000`)
	end)

	it("turns a bolt slower for a player with cold hands", function()
		service:SetSlowness({ Attribute = "Cold", Factors = { Shivering = 1.3 } })
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)
		alice:SetAttribute("Cold", "Shivering")

		-- With the wrench a step takes 0.3 seconds, and 0.39 now.
		turn(alice, 1, TIGHTEN)
		pass(0.75)
		service:SetSlowness(nil)

		expect(bolts(wheel)).toBe("1000")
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

	it("stops a turn when its player faints", function()
		local wheel = addFittedWheel("0000")
		local alice = addPlayer(NEAR_CAR)
		turn(alice, 1, TIGHTEN)
		pass(0.35)

		uses:SetState(alice, "Survival", "Down")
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

	it("stops saying that a player bolts when the next bolt is a friend's", function()
		addFittedWheel("7000")
		local alice, bob = addPlayer(NEAR_CAR), addPlayer(NEAR_CAR)
		turn(bob, 1, TIGHTEN)
		turn(alice, 2, TIGHTEN)
		-- Bob's last step is over, and no Update has counted it yet.
		jest.advanceTimersByTime(310)
		turn(bob, 2, TIGHTEN)
		pass(0.1)
		expect(uses:GetState(bob)).toBe("Walking")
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
		items:PickUp(alice, "w1")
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
		items:PickUp(alice, "w1")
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

describe("PartServerService Know-how of a part from a save", function()
	it("counts for who finishes it", function()
		addFittedWheel("8880")
		local alice = addPlayer(NEAR_CAR)

		turn(alice, 4, TIGHTEN)
		pass(2.5)

		expect(PartSharedService:FitsOf(alice, "wheel_steel")).toBe(1)
	end)

	it("counts nothing for a broken one", function()
		addFittedWheel("8880", 0)
		local alice = addPlayer(NEAR_CAR)

		turn(alice, 4, TIGHTEN)
		pass(2.5)

		expect(PartSharedService:FitsOf(alice, "wheel_steel")).toBe(0)
	end)

	it("counts nothing for one that was tight already", function()
		addFittedWheel("8888")
		local alice = addPlayer(NEAR_CAR)

		turn(alice, 4, LOOSEN)
		pass(2.5)
		turn(alice, 4, TIGHTEN)
		pass(2.5)

		expect(PartSharedService:FitsOf(alice, "wheel_steel")).toBe(0)
	end)
end)

describe("PartServerService Know-how that is kept", function()
	local saves: Saves

	beforeEach(function()
		saves = require(
			"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
		)
		saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
		service:UseKnowHow(KnowHowDrawer)
	end)

	-- Fits this wheel, tightens its four nuts, and takes it off again.
	local function fitAndTakeOff(player: Player, uid: string)
		items:PickUp(player, uid)
		service:Fit(player, uid, "wheel_fl")
		for bolt = 1, 4 do
			turn(player, bolt, TIGHTEN)
			pass(2.5)
		end
		for bolt = 1, 4 do
			turn(player, bolt, LOOSEN)
			pass(2.5)
		end
		service:LiftOff(player, "v1", "wheel_fl")
		items:Drop(player)
	end

	it("counts the same part once per hour of the game", function()
		addCar("v1", CAR, { "corner_fl" })
		addLooseWheel("w1")
		addLooseWheel("w2")
		local alice = addPlayer(NEAR_CAR)

		fitAndTakeOff(alice, "w1")
		fitAndTakeOff(alice, "w1")
		expect(PartSharedService:FitsOf(alice, "wheel_steel")).toBe(1)

		fitAndTakeOff(alice, "w2")
		expect(PartSharedService:FitsOf(alice, "wheel_steel")).toBe(2)
	end)

	it("keeps a fit in the player's record", function()
		addCar("v1", CAR, { "corner_fl" })
		addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		saves:OpenAsync(alice)

		fitAndTakeOff(alice, "w1")

		expect(saves:PlayerDrawer(alice, KnowHowDrawer)).toEqual({ wheel_steel = 1 })
	end)

	it("adds what was learned before the record was open", function()
		addCar("v1", CAR, { "corner_fl" })
		addLooseWheel("w1")
		local alice = addPlayer(NEAR_CAR)
		fitAndTakeOff(alice, "w1")

		saves:OpenAsync(alice)

		expect(saves:PlayerDrawer(alice, KnowHowDrawer)).toEqual({ wheel_steel = 1 })
		expect(PartSharedService:FitsOf(alice, "wheel_steel")).toBe(1)
	end)
end)

describe("PartServerService cars", function()
	it("finds a slot on any part of the car", function()
		local car, root = newModel("Body", CAR)
		root.Anchored = true
		local arm = Instance.new("Part")
		arm.Size = Vector3.one
		arm.Position = CAR + Vector3.new(2, 0, 0)
		arm.Anchored = true
		arm.Parent = car
		addPoint(arm, "wheel_fl", Vector3.new(1, 0, 0))
		service:AddCar("v1", car, { "corner_fl" })
		local wheel = addPart("w1", "wheel_steel", "car:v1:wheel_fl")

		local mount = (wheel.PrimaryPart :: BasePart):FindFirstChild("Mount") :: Attachment
		expect((mount.WorldPosition - (CAR + Vector3.new(3, 0, 0))).Magnitude < 0.01).toBe(true)
	end)

	it("refuses a car with two places for one slot", function()
		local car, root = newModel("Body", CAR)
		addPoint(root, "wheel_fl", Vector3.zero)
		addPoint(root, "wheel_fl", Vector3.xAxis)

		expect(function()
			service:AddCar("v1", car, {})
		end).toThrow("two places for wheel_fl")
	end)

	it("forgets one car and leaves the other", function()
		addFittedWheel("8888")
		addCar("v2", CAR + Vector3.new(0, 0, 20), { "corner_fl" })
		addPart("w2", "wheel_steel", "car:v2:wheel_fl", "8888")

		service:RemoveCar("v1")

		expect(service:HasRoomAt("car:v1:wheel_fl")).toBe(false)
		expect(service:IsTight("v1", "wheel_fl")).toBe(false)
		expect(service:IsTight("v2", "wheel_fl")).toBe(true)
	end)

	it("says when a slot changes", function()
		addCar("v1", CAR, { "corner_fl" })
		local heard: { string } = {}
		service.SlotChanged:Connect(function(carUid: string, slotId: string)
			table.insert(heard, `{carUid} {slotId} {service:IsTight(carUid, slotId)}`)
		end)
		addPart("w1", "wheel_steel", "car:v1:wheel_fl", "8880")
		local alice = addPlayer(NEAR_CAR)

		turn(alice, 4, TIGHTEN)
		pass(2.5)
		turn(alice, 4, LOOSEN)
		pass(2.5)

		expect(heard).toEqual({
			"v1 wheel_fl false",
			"v1 wheel_fl true",
			"v1 wheel_fl false",
		})
	end)

	it("keeps on what carries the car", function()
		local wheel = addFittedWheel("8880")
		service:HoldParts("v1", { "wheel_fl" })
		local alice = addPlayer(NEAR_CAR)

		turn(alice, 1, LOOSEN)
		pass(2.5)
		expect(wheel:GetAttribute("Bolts")).toBe("8880")

		turn(alice, 4, TIGHTEN)
		pass(2.5)
		expect(wheel:GetAttribute("Bolts")).toBe("8888")
	end)

	it("loosens no bolt further once the part carries the car", function()
		local wheel = addFittedWheel("8888")
		local alice = addPlayer(NEAR_CAR)
		turn(alice, 1, LOOSEN)

		service:HoldParts("v1", { "wheel_fl" })
		pass(2.5)

		expect(wheel:GetAttribute("Bolts")).toBe("8888")
	end)
end)

-- An engine stand with the bare block, and places for the first parts on it.
local function addStand(uid: string)
	local stand, root = newModel("Block", CAR)
	root.Anchored = true
	for number, slotId in { "pistons", "cam", "oilpump", "gasket", "head" } do
		addPoint(root, slotId, Vector3.new(0, number * 0.2, 0))
	end
	stand.Parent = workspace
	service:AddStand(uid, stand, { "block" })
end

describe("PartServerService engine stand", function()
	it("takes a part as a car does, and writes the stand into its place", function()
		addStand("s1")
		local pistons = addPart("p1", "pistons_1300", "world")
		local alice = addPlayer(NEAR_CAR)
		items:PickUp(alice, "p1")

		service:Fit(alice, "p1", "pistons")

		expect(at(pistons)).toBe("stand:s1:pistons")
		expect(bolts(pistons)).toBe("00000000")
	end)

	it("keeps a part in the hands that comes too early", function()
		addStand("s1")
		local head = addPart("h1", "head_1300", "world")
		local alice = addPlayer(NEAR_CAR)
		items:PickUp(alice, "h1")

		service:Fit(alice, "h1", "head")

		expect(at(head)).toBe("hands:1")
	end)

	it("counts the gasket as done once it is on, as it has no bolts", function()
		addStand("s1")
		addPart("p1", "pistons_1300", "stand:s1:pistons", "88888888")
		addPart("c1", "cam_stock", "stand:s1:cam", "8888")
		addPart("g1", "headgasket", "world")
		local alice = addPlayer(NEAR_CAR)
		items:PickUp(alice, "g1")

		service:Fit(alice, "g1", "gasket")

		expect(service:IsTight("s1", "gasket")).toBe(true)
	end)

	it("has no room for a part that belongs on a car with the same id", function()
		addStand("s1")

		expect(service:HasRoomAt("stand:s1:pistons")).toBe(true)
		expect(service:HasRoomAt("car:s1:pistons")).toBe(false)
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
		items:PickUp(picker, "w1")
		if at(loose) ~= "world" then
			table.insert(work, "PickUp")
		end

		local held = addLooseWheel("w2")
		local fitter = addPlayer(NEAR_CAR)
		items:PickUp(fitter, "w2")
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

	it("does nothing for a player who has fainted", function()
		local work = whichWork(function(player: Player)
			uses:SetState(player, "Survival", "Down")
		end)

		expect(work).toEqual({})
	end)
end)

describe("taking a part out of the world", function()
	it("takes a part out of somebody's hands", function()
		addLooseWheel("w1")
		local player = addPlayer(NEAR_CAR)
		items:PickUp(player, "w1")

		items:Remove("w1")

		expect(service:IsCarrying(player)).toBe(false)
		expect(uses:GetState(player)).toBe("Walking")
		expect(items:Find("w1")).toBeNil()
	end)

	it("empties the slot of a part on a car, also while somebody turns its bolt", function()
		addFittedWheel("0000")
		local player = addPlayer(NEAR_CAR)
		turn(player, 1, TIGHTEN)

		items:Remove("w1")
		pass(0.5)
		addLooseWheel("w2")
		items:PickUp(player, "w2")
		service:Fit(player, "w2", "wheel_fl")

		expect(at(findPart("w2"))).toBe("car:v1:wheel_fl")
	end)
end)
