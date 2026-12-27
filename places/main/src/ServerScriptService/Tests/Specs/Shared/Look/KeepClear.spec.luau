--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const KeepClear = require("@game/ServerScriptService/Modules/Shared/Look/KeepClear")

-- A phone, with the thermometer at the left and the button Drive at the right
const ROOM = Rect.new(20, 62, 729, 240)
const NEEDS = Rect.new(10, 64, 122, 252)
const DRIVE = Rect.new(564, 184, 734, 240)
const SIZE = Vector2.new(40, 48)

local function find(x: number, y: number): Vector2
	return KeepClear.find(Vector2.new(x, y), SIZE, { NEEDS, DRIVE }, ROOM)
end

describe("KeepClear.find", function()
	it("leaves alone what lies on nothing", function()
		expect(find(300, 150)).toEqual(Vector2.new(300, 150))
		-- Side by side is not on it.
		expect(find(142, 150)).toEqual(Vector2.new(142, 150))
	end)

	it("goes to the nearest side that is free", function()
		expect(find(662, 210)).toEqual(Vector2.new(662, 184 - 24))
		expect(find(560, 214)).toEqual(Vector2.new(564 - 20, 214))
	end)

	it("doesn't leave the room for it", function()
		-- Under the thermometer is the thumb, and left of it the edge.
		expect(find(40, 216)).toEqual(Vector2.new(122 + 20, 216))
	end)

	it("doesn't go from one thing onto another", function()
		local card = Rect.new(122, 64, 290, 230)
		local at = KeepClear.find(Vector2.new(40, 120), SIZE, { NEEDS, card }, ROOM)
		expect(at).toEqual(Vector2.new(290 + 20, 120))
	end)

	it("goes into the corner between two things", function()
		-- The smallest phone, with the card of a wheel open beside the thermometer
		local needs, card = Rect.new(7, 62, 88, 194), Rect.new(88, 68, 257, 177)
		local stick = Rect.new(29, 226, 103, 300)
		local room = Rect.new(20, 62, 453, 289)
		local at = KeepClear.find(Vector2.new(40, 183), SIZE, { needs, card, stick }, room)
		expect(at).toEqual(Vector2.new(88 + 20, 177 + 24))
	end)

	it("stays where it is when nothing is free", function()
		local all = Rect.new(0, 0, 800, 400)
		local at = Vector2.new(300, 150)
		expect(KeepClear.find(at, SIZE, { all }, ROOM)).toEqual(at)
	end)
end)
