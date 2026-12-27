--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PointerPlace = require("@game/ServerScriptService/Modules/Shared/Look/PointerPlace")

-- A small screen, and a tape of 200 x 60 with an arrow of 40
const ROOM = Rect.new(10, 10, 790, 390)

local function find(thing: Rect, taken: { Rect }?, side: PointerPlace.Side?): PointerPlace.Place?
	return PointerPlace.find({
		Thing = thing,
		Size = Vector2.new(200, 60),
		Arrow = 40,
		Room = ROOM,
		Taken = taken or {},
		Side = side,
	})
end

describe("PointerPlace.find", function()
	it("lies at the left, and its arrow goes straight to the thing", function()
		expect(find(Rect.new(500, 180, 580, 220))).toEqual({
			Side = "Left",
			Middle = Vector2.new(500 - 40 - 100, 200),
			From = Vector2.new(460, 200),
			To = Vector2.new(500, 200),
		})
	end)

	it("lies at the right of something at the left edge", function()
		local place = find(Rect.new(20, 180, 100, 220))
		assert(place, "there is room")
		expect(place.Side).toBe("Right")
		expect(place.Middle).toEqual(Vector2.new(100 + 40 + 100, 200))
		expect(place.From).toEqual(Vector2.new(140, 200))
		expect(place.To).toEqual(Vector2.new(100, 200))
	end)

	it("goes below when something else is beside it", function()
		local card = Rect.new(300, 0, 520, 90)
		local place = find(Rect.new(620, 20, 700, 80), { card })
		assert(place, "there is room")
		expect(place.Side).toBe("Below")
		expect(place.Middle).toEqual(Vector2.new(660, 80 + 40 + 30))
	end)

	it("stays on the screen, and its arrow goes there at an angle", function()
		-- A thing in the top corner
		local place = find(Rect.new(700, 10, 780, 30), { Rect.new(300, 0, 680, 60) })
		assert(place, "there is room")
		expect(place.Middle).toEqual(Vector2.new(790 - 100, 30 + 40 + 30))
		expect(place.To).toEqual(Vector2.new(740, 30))
		-- Not from the very corner of the tape
		expect(place.From).toEqual(Vector2.new(740, 70))
		local corner = find(Rect.new(770, 10, 790, 30), { Rect.new(300, 0, 760, 60) })
		assert(corner, "there is room")
		expect(corner.From).toEqual(Vector2.new(750, 70))
		expect(corner.To).toEqual(Vector2.new(780, 30))
	end)

	it("slides to the end of the thing where that side is free", function()
		-- Something high, with a button beside its upper half and another one under it
		local thing = Rect.new(500, 100, 580, 220)
		local taken = { Rect.new(260, 90, 450, 155), Rect.new(400, 240, 700, 390) }
		expect(find(thing, taken)).toEqual({
			Side = "Left",
			Middle = Vector2.new(500 - 40 - 100, 220 - 30),
			From = Vector2.new(460, 172),
			To = Vector2.new(500, 160),
		})
	end)

	it("stays at the side where it is", function()
		local thing = Rect.new(400, 180, 480, 220)
		local at = find(thing, {}, "Right")
		expect(at and at.Side).toBe("Right")
		-- Until something comes there
		at = find(thing, { Rect.new(560, 100, 700, 300) }, "Right")
		expect(at and at.Side).toBe("Left")
	end)

	it("hides where nothing is free", function()
		expect(find(Rect.new(500, 180, 580, 220), { ROOM })).toBeNil()
	end)
end)
