--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MarkPlace = require("@game/ServerScriptService/Modules/Shared/Look/MarkPlace")

const VIEW = Vector2.new(800, 400)

type Case = { IsInSeat: boolean?, Width: number?, Taken: { Rect }? }

local function find(point: Vector3, isRight: boolean, case: Case?): Vector2
	local given: Case = case or {}
	return MarkPlace.find(point, isRight, {
		View = VIEW,
		IsInSeat = given.IsInSeat == true,
		Size = Vector2.new(given.Width or 40, 48),
		Taken = given.Taken or {},
	})
end

describe("MarkPlace", function()
	it("stands on a place that you see", function()
		expect(find(Vector3.new(300, 200, 50), false)).toEqual(Vector2.new(300, 200))
	end)

	it("stays clear of the edges, and of the buttons at the top", function()
		expect(find(Vector3.new(790, -90, 50), true)).toEqual(Vector2.new(760, 110))
		expect(find(Vector3.new(5, 900, 50), false)).toEqual(Vector2.new(40, 370))
	end)

	it("waits under a phone's buttons for a place beside the screen", function()
		expect(find(Vector3.new(2000, -90, 50), true)).toEqual(Vector2.new(760, 260))
		expect(find(Vector3.new(-2000, 900, 50), false)).toEqual(Vector2.new(40, 260))
	end)

	it("waits at the side to turn to for a place behind you", function()
		-- Behind the camera, a point's X is mirrored and says nothing.
		expect(find(Vector3.new(100, 200, -50), true).X).toBe(760)
		expect(find(Vector3.new(700, 200, -50), false).X).toBe(40)
	end)

	it("knows what is beside the screen or behind the camera", function()
		expect(MarkPlace.isUnseen(Vector3.new(300, 200, 50), VIEW)).toBe(false)
		expect(MarkPlace.isUnseen(Vector3.new(900, 200, 50), VIEW)).toBe(true)
		expect(MarkPlace.isUnseen(Vector3.new(300, 200, -50), VIEW)).toBe(true)
	end)

	it("waits higher in a seat, over the pedals", function()
		local at = find(Vector3.new(2000, 0, 50), true, { IsInSeat = true })
		expect(at).toEqual(Vector2.new(760, 200))
	end)

	it("keeps all of a wide one on the screen", function()
		local wide: Case = { Width = 160 }
		expect(find(Vector3.new(2000, 0, 50), true, wide).X).toBe(700)
		expect(find(Vector3.new(790, 200, 50), true, wide).X).toBe(700)
		expect(find(Vector3.new(5, 200, 50), false, wide).X).toBe(100)
	end)

	it("waits under the thermometer, and not on it or under a thumb", function()
		local needs, stick = Rect.new(10, 64, 122, 252), Rect.new(32, 302, 102, 372)
		local at = find(Vector3.new(-2000, 0, 50), false, { Taken = { needs, stick } })
		expect(at).toEqual(Vector2.new(40, 252 + 48))
		-- On a smaller phone the stick begins higher.
		stick = Rect.new(32, 290, 102, 360)
		at = find(Vector3.new(-2000, 0, 50), false, { Taken = { needs, stick } })
		expect(at).toEqual(Vector2.new(102 + 20, 252 + 48))
	end)

	it("doesn't go down onto the pedals in a seat", function()
		local case: Case = { IsInSeat = true, Taken = { Rect.new(10, 100, 122, 220) } }
		expect(find(Vector3.new(-2000, 0, 50), false, case)).toEqual(Vector2.new(122 + 20, 200))
	end)

	it("hangs under the page with the goal, and not behind it", function()
		local page = Rect.new(300, 0, 500, 100)
		local at = find(Vector3.new(400, -50, 50), true, { Taken = { page } })
		expect(at).toEqual(Vector2.new(400, 100 + 48))
	end)

	it("goes farther down than to the side", function()
		-- The page of a part, beside the thermometer and the button for the bag. The nearest
		-- free place is to the side, and too far there.
		local needs, bag = Rect.new(10, 64, 122, 400), Rect.new(600, 64, 790, 200)
		local at = find(Vector3.new(330, 100, 50), false, {
			Taken = { needs, bag, Rect.new(130, 90, 550, 315) },
		})
		expect(at).toEqual(Vector2.new(330, 315 + 48))
	end)

	it("goes over the button Drive, and stands on its upper edge", function()
		local case: Case = { Taken = { Rect.new(560, 220, 760, 276) } }
		expect(find(Vector3.new(700, 250, 50), true, case)).toEqual(Vector2.new(700, 220))
		expect(find(Vector3.new(2000, 0, 50), true, case)).toEqual(Vector2.new(760, 220))
	end)

	it("stays behind the buttons rather than leading to another place", function()
		-- The right side of the smallest phone is full of them.
		local case: Case = { Taken = { Rect.new(500, 100, 770, 390) } }
		expect(find(Vector3.new(2000, 0, 50), true, case)).toEqual(Vector2.new(760, 260))
	end)
end)
