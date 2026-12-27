--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const Heater =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/Heater")
const WarningWords = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_WarningWords"
)
const WindscreenFrost = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineViewSetup/WindscreenFrost"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

local function look(van: Model)
	local pane = van:FindFirstChild("FrostPane") :: BasePart
	expect(pane.Transparency).toBe(1)
	expect(pane.CanCollide).toBe(false)
	-- It looks at the seats, and leans back at the top as the glass does.
	expect(pane.CFrame.ZVector.Z).toBeGreaterThan(0.9)
	expect(pane.CFrame.ZVector.Y).toBeLessThan(-0.3)
	-- Between the glass and the driver
	local driver = van:FindFirstChild("DriverSeat") :: BasePart
	expect(pane.Position.Z).toBeLessThan(driver.Position.Z)
	van:Destroy()
end

describe("The pane for the frost", function()
	it("is an unseen glass behind the windscreen of the plain van", function()
		look(buildStandInValko())
	end)

	it("is there on the finished van as well", function()
		local takeAway = FinishedModels.put({ "van_body", "van_inside", "van_wheel" })
		local finished = buildStandInValko()
		takeAway()

		look(finished)
	end)
end)

describe("What a driver reads behind ice", function()
	it("says what to do in its first sentence, which is all that a small phone shows", function()
		local van = Instance.new("Model")

		expect(WarningWords.write(WindscreenFrost.hint(van)).Main).toBe("Ice: turn the heater up")
		van:Destroy()
	end)

	it("doesn't send them to the heater when that is up already", function()
		local van = Instance.new("Model")
		Heater.set(van, true)

		expect(string.find(WindscreenFrost.hint(van), "turn the heater", 1, true)).toBeNil()
		van:Destroy()
	end)
end)
