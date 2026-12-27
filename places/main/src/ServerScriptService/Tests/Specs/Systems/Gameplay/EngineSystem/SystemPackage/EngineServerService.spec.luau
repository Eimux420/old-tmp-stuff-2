--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const FuelRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/FuelRules"
)

type Service =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/EngineServerService"
	))

const SETUP: ColdStart.Setup = {
	Air = -10,
	Oil = "Winter",
	Weather = 1,
	HasChokeHelper = true,
	SoonestCatch = 0,
}

local service: Service
local model: Model
local engine: any

beforeEach(function()
	-- The service remembers its engines.
	jest.resetModules()
	service = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/EngineServerService"
	)
	model = Instance.new("Model")
	model:SetAttribute("Uid", "a.2")
	local seat = Instance.new("Seat")
	seat.Parent = model
	engine = service:Add(model, seat, ColdStart.new(-10, 100, { Choke = 60 }), table.clone(SETUP))
end)

afterEach(function()
	model:Destroy()
end)

-- Every change of an engine brings it up to this moment first. This one is the air.
local function passSecond()
	engine.SteppedAt = os.clock() - 1
	service:SetAir(engine, engine.Setup.Air + 1)
end

describe("an engine's tank", function()
	it("has the petrol of a new van, and says so on the model", function()
		expect(engine.Fuel).toBe(FuelRules.New)
		expect(service:ReadFuel(model)).toBe(FuelRules.New)
	end)

	it("takes no more than it holds", function()
		service:SetFuel(engine, 1000)
		expect(engine.Fuel).toBe(FuelRules.Tank)
		expect(service:ReadFuel(model)).toBe(FuelRules.Tank)
	end)

	it("burns petrol only while the engine runs, and more on the road", function()
		service:SetSpeedReader(function(): number
			return 20
		end)
		passSecond()
		expect(engine.Fuel).toBe(FuelRules.New)

		engine.State.Phase = "Running"
		passSecond()
		expect(FuelRules.New - engine.Fuel).toBeCloseTo(0.12 / 60 + 1.1 * 20 / 1000, 3)
	end)

	it("stops the engine once it is empty", function()
		engine.State.Phase = "Running"
		service:SetFuel(engine, 0)
		passSecond()
		expect(engine.State.Phase).toBe("Stalled")
	end)

	it("stays as full as it is when the engine is swapped for a fresh one", function()
		service:SetFuel(engine, 7)
		service:Renew(engine, ColdStart.new(-10, 100), table.clone(SETUP))
		expect(engine.Fuel).toBe(7)
		expect(service:ReadFuel(model)).toBeCloseTo(7)
	end)
end)

describe("Find", function()
	it("finds the engine in a model, and none in another", function()
		local other = Instance.new("Model")

		expect(service:Find(model)).toBe(engine)
		expect(service:Find(other)).toBeNil()
	end)
end)
