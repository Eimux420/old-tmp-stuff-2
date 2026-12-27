--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const EngineSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/EngineSharedService"
)

describe("EngineSharedService", function()
	local model: Model

	beforeEach(function()
		model = Instance.new("Model")
	end)

	afterEach(function()
		model:Destroy()
	end)

	it("reads back the state the server wrote", function()
		local state = ColdStart.new(-20, 62.5, { Choke = 80, IsFirstColdStart = true })
		state.Phase = "Cranking"
		state.Wetness = 70
		state.IsFlooded = true
		state.Coughs = 3
		EngineSharedService:WriteState(model, state, 0, 0)

		local read = EngineSharedService:ReadState(model)
		expect(read.Phase).toBe("Cranking")
		expect(read.Temperature).toBeCloseTo(-20)
		expect(read.Charge).toBe(62.5)
		expect(read.Choke).toBe(80)
		expect(read.Wetness).toBe(70)
		expect(read.IsFlooded).toBe(true)
		expect(read.FirstTry).toBe(1)
		expect(read.Coughs).toBe(3)
	end)

	it("shows everybody the smoke and the splutter that the driver sees", function()
		local state = ColdStart.new(-20, 100, { Choke = 100 })
		state.Phase = "Running"
		state.RunTime = 200
		state.LeanTime = 0.4
		state.RichTime = 70
		EngineSharedService:WriteState(model, state, 0, 0)

		local read = EngineSharedService:ReadState(model)
		expect(ColdStart.smoke(read, -20)).toBe(ColdStart.smoke(state, -20))
		expect(read.LeanTime).toBeGreaterThan(0)
	end)

	it("lets everybody follow the revs in the first seconds after the catch", function()
		local state = ColdStart.new(-20, 100, { Choke = 80 })
		state.Phase = "Running"
		for _, seconds in { 0.5, 1.2, 4.9, 30 } do
			state.RunTime = seconds
			EngineSharedService:WriteState(model, state, 0, 0)
			local read = EngineSharedService:ReadState(model)
			expect(math.abs(read.RunTime - seconds)).toBeLessThan(0.2)
		end
	end)

	it("finds the driver's seat by the name the server wrote", function()
		local seat = Instance.new("Seat")
		seat.Name = "Front left"
		seat.Parent = model
		expect(EngineSharedService:FindSeat(model)).toBeNil()
		EngineSharedService:WriteSeat(model, seat)
		expect(EngineSharedService:FindSeat(model)).toBe(seat)
	end)

	it("reads back the setup the server wrote", function()
		local setup: ColdStart.Setup = {
			Air = -30,
			Oil = "Summer",
			Weather = 0.6,
			HasChokeHelper = false,
			SoonestCatch = 1.5,
		}
		EngineSharedService:WriteSetup(model, setup)
		expect(EngineSharedService:ReadSetup(model)).toEqual(setup)
	end)

	it("reads back the petrol, and an empty tank only without a last drop", function()
		EngineSharedService:WriteFuel(model, 18.43)
		expect(EngineSharedService:ReadFuel(model)).toBeCloseTo(18.4)
		EngineSharedService:WriteFuel(model, 0.01)
		expect(EngineSharedService:ReadFuel(model)).toBeGreaterThan(0)
		EngineSharedService:WriteFuel(model, 0)
		expect(EngineSharedService:ReadFuel(model)).toBe(0)
	end)

	it("reads an engine that stands still from a model without any numbers", function()
		local read = EngineSharedService:ReadState(model)
		expect(read.Phase).toBe("Off")
		expect(read.IsFlooded).toBe(false)
		expect(EngineSharedService:GetUid(model)).toBe("")
	end)
end)
