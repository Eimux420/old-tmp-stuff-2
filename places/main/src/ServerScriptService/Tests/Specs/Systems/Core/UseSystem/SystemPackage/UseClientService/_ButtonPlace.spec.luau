--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ButtonPlace = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService/_ButtonPlace"
)

-- A small phone, with 70 pixels of button and 6 of room under "View".
const PHONE: ButtonPlace.Free = {
	View = Vector2.new(705, 338),
	Edge = 10,
	Top = 58,
	Bottom = 102,
	Corner = Vector2.new(108, 86),
}
const SIZE = Vector2.new(200, 70)

local function find(x: number, y: number): Vector2
	return ButtonPlace.find(Vector2.new(x, y), SIZE, PHONE)
end

describe("ButtonPlace.find", function()
	it("puts the button on its thing where there is room", function()
		expect(find(300, 150)).toEqual(Vector2.new(300, 150))
	end)

	it("keeps it on the screen, below the bar and above what is at the bottom", function()
		expect(find(-500, 150)).toEqual(Vector2.new(110, 150))
		expect(find(300, -500)).toEqual(Vector2.new(300, 58 + 10 + 35))
		expect(find(300, 900)).toEqual(Vector2.new(300, 338 - 102 - 35))
	end)

	it("goes below what stands in the top right corner", function()
		-- Its right edge would be 1 pixel in that corner, and then all of it.
		expect(find(498, 0)).toEqual(Vector2.new(498, 58 + 86 + 35))
		expect(find(900, 0)).toEqual(Vector2.new(595, 58 + 86 + 35))
		-- One pixel farther left it has the whole height again.
		expect(find(497, 0)).toEqual(Vector2.new(497, 58 + 10 + 35))
	end)

	it("stays on its thing below that corner", function()
		expect(find(900, 190)).toEqual(Vector2.new(595, 190))
	end)

	it("takes the middle where there is no room at all", function()
		local small = table.clone(PHONE)
		small.View = Vector2.new(150, 200)
		expect(ButtonPlace.find(Vector2.new(0, 0), SIZE, small).X).toBe(75)
	end)
end)

describe("ButtonPlace.isInCorner", function()
	-- Jump and Run on a small phone, and a dot that a finger can hit.
	local CORNER, DOT = Vector2.new(177, 90), Vector2.new(44, 44)

	it.each({
		{ Case = "on Jump", X = 650, Y = 290, Is = true },
		{ Case = "beside Run, so that they touch", X = 507, Y = 290, Is = true },
		{ Case = "left of Run", X = 506, Y = 290, Is = false },
		{ Case = "over them", X = 650, Y = 226, Is = false },
		{ Case = "in the middle of the screen", X = 350, Y = 170, Is = false },
	})("answers $Is $Case", function(row)
		local at = Vector2.new(row.X, row.Y)
		expect(ButtonPlace.isInCorner(at, DOT, PHONE.View, CORNER)).toBe(row.Is)
	end)
end)
