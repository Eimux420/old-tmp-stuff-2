--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PedalPad = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingScreen/PedalPad"
)

-- How much of the whole screen's height the van's dials are wide in the seat view, as
-- measured on a picture of 568 x 320
const DIALS = 0.596

-- Whole is the whole screen, and Free what is left between a phone's notches, below
-- Roblox's bar and above the strip at the bottom.
const SCREENS = {
	{ Name = "a small phone", Whole = Vector2.new(568, 320), Free = Vector2.new(568, 262) },
	{ Name = "one with notches", Whole = Vector2.new(568, 320), Free = Vector2.new(473, 262) },
	{ Name = "a long phone", Whole = Vector2.new(851, 392), Free = Vector2.new(733, 313) },
	{ Name = "a tablet", Whole = Vector2.new(1024, 768), Free = Vector2.new(1024, 710) },
}

describe("the pads under the thumbs", function()
	it.each(SCREENS)("leave the dials free on $Name", function(screen)
		local width = PedalPad.widthFor(screen.Free, screen.Whole.Y)
		local between = screen.Free.X - 2 * (PedalPad.Edge.X + width)
		expect(between).toBeGreaterThan(DIALS * screen.Whole.Y)
	end)

	it("have room for two fingers' widths on every screen", function()
		for _, screen in SCREENS do
			local width = PedalPad.widthFor(screen.Free, screen.Whole.Y)
			expect(width * PedalPad.HalfWidth).toBeGreaterThan(44)
		end
		-- Held upright
		local upright = PedalPad.widthFor(Vector2.new(320, 510), 568)
		expect(upright * PedalPad.HalfWidth).toBeGreaterThan(44)
		expect(2 * (PedalPad.Edge.X + upright)).toBeLessThan(320)
	end)

	it("are as wide as the thumbs like it where there is room", function()
		expect(PedalPad.widthFor(Vector2.new(568, 262), 320)).toBeCloseTo(0.6 * 262)
		expect(PedalPad.widthFor(Vector2.new(1920, 1022), 1080)).toBeCloseTo(0.6 * 460)
	end)
end)
