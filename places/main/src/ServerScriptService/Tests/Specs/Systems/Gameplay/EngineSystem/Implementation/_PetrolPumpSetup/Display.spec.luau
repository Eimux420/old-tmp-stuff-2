--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Display = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_PetrolPumpSetup/Display"
)

describe("Display", function()
	it("writes the price on the plate, and no sale yet", function()
		local plate = Instance.new("Part")
		local display = Display.new(plate, "2.5 D a litre")

		expect(display.Litres:IsDescendantOf(plate)).toBe(true)
		expect((plate:FindFirstChild("Price", true) :: TextLabel).Text).toBe("2.5 D a litre")
		Display.step(display, 1)
		expect(display.Litres.Text).toBe("0.0")
		expect(display.Cost.Text).toBe("0")
	end)

	it("runs both numbers up to a sale, and leaves them there", function()
		local display = Display.new(Instance.new("Part"), "")
		Display.run(display, 25, 63)

		local last = 0
		for _ = 1, 10 do
			Display.step(display, 0.2)
			local litres = tonumber(display.Litres.Text) :: number
			expect(litres).toBeGreaterThan(last)
			last = litres
		end
		for _ = 1, 10 do
			Display.step(display, 0.2)
		end
		expect(display.Litres.Text).toBe("25.0")
		expect(display.Cost.Text).toBe("63")
	end)

	it("begins again at the next sale", function()
		local display = Display.new(Instance.new("Part"), "")
		Display.run(display, 25, 63)
		Display.step(display, 10)
		Display.run(display, 4, 10)
		expect(display.Litres.Text).toBe("0.0")
		Display.step(display, 10)
		expect(display.Cost.Text).toBe("10")
	end)
end)
