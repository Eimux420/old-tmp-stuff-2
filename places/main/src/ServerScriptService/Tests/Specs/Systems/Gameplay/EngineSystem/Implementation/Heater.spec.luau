--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const Heater =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/Heater")
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

describe("Heater", function()
	it("is normal until somebody turns it up, and after they turn it down", function()
		local van = Instance.new("Model")
		expect(Heater.isHigh(van)).toBe(false)

		Heater.set(van, true)
		expect(Heater.isHigh(van)).toBe(true)

		Heater.set(van, false)
		expect(Heater.isHigh(van)).toBe(false)
		van:Destroy()
	end)

	it("has a clear glass for its sliders on the finished van only", function()
		local plain = buildStandInValko()
		local takeAway = FinishedModels.put({ "van_body", "van_inside", "van_wheel" })
		local finished = buildStandInValko()
		takeAway()

		expect(plain:FindFirstChild("HeaterPanel", true)).toBeNil()
		local glass = finished:FindFirstChild("HeaterPanel", true) :: BasePart
		expect(glass.Transparency).toBe(1)
		-- Its sliders look at the seats, which are behind the dashboard.
		expect(glass.CFrame.ZVector.Z).toBeGreaterThan(0.9)
		plain:Destroy()
		finished:Destroy()
	end)
end)
