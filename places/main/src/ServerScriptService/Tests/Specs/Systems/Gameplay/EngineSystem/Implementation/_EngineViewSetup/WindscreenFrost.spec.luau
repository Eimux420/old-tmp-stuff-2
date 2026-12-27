--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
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
