--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MarkRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/MarkRules")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")

const VIEW = Vector2.new(800, 400)

local function place(
	point: Vector3,
	isRight: boolean,
	state: StateRules.State,
	taken: { Rect }?
): Vector2
	return MarkRules.place(point, isRight, {
		View = VIEW,
		State = state,
		Size = Vector2.new(40, 48),
		Taken = taken or {},
	})
end

describe("MarkRules", function()
	it("stands on a place that you see", function()
		local at = place(Vector3.new(300, 200, 50), false, "Walking")
		expect(at).toEqual(Vector2.new(300, 200))
	end)

	it("stays clear of the edges, and of the buttons at the top", function()
		local at = place(Vector3.new(790, -90, 50), true, "Walking")
		expect(at).toEqual(Vector2.new(760, 110))
		at = place(Vector3.new(5, 900, 50), false, "Walking")
		expect(at).toEqual(Vector2.new(40, 370))
	end)

	it("waits under a phone's buttons for a place beside the screen", function()
		local at = place(Vector3.new(2000, -90, 50), true, "Walking")
		expect(at).toEqual(Vector2.new(760, 260))
		at = place(Vector3.new(-2000, 900, 50), false, "Walking")
		expect(at).toEqual(Vector2.new(40, 260))
	end)

	it("waits at the side to turn to for a place behind you", function()
		-- Behind the camera, a point's X is mirrored and says nothing.
		expect(place(Vector3.new(100, 200, -50), true, "Walking").X).toBe(760)
		expect(place(Vector3.new(700, 200, -50), false, "Walking").X).toBe(40)
	end)

	it("knows what is beside the screen or behind the camera", function()
		expect(MarkRules.isUnseen(Vector3.new(300, 200, 50), VIEW)).toBe(false)
		expect(MarkRules.isUnseen(Vector3.new(900, 200, 50), VIEW)).toBe(true)
		expect(MarkRules.isUnseen(Vector3.new(300, 200, -50), VIEW)).toBe(true)
	end)

	it("waits higher in a seat, over the pedals", function()
		local at = place(Vector3.new(2000, 0, 50), true, "Sitting")
		expect(at).toEqual(Vector2.new(760, 200))
	end)

	it("waits under the thermometer, and not on it or under a thumb", function()
		local needs, stick = Rect.new(10, 64, 122, 252), Rect.new(32, 302, 102, 372)
		local at = place(Vector3.new(-2000, 0, 50), false, "Walking", { needs, stick })
		expect(at).toEqual(Vector2.new(40, 252 + 48))
		-- On a smaller phone the stick begins higher.
		stick = Rect.new(32, 290, 102, 360)
		at = place(Vector3.new(-2000, 0, 50), false, "Walking", { needs, stick })
		expect(at).toEqual(Vector2.new(102 + 20, 252 + 48))
	end)

	it("doesn't go down onto the pedals in a seat", function()
		local dial = Rect.new(10, 100, 122, 220)
		local at = place(Vector3.new(-2000, 0, 50), false, "Sitting", { dial })
		expect(at).toEqual(Vector2.new(122 + 20, 200))
	end)

	it("goes over the button Drive, and stands on its upper edge", function()
		local drive = Rect.new(560, 220, 760, 276)
		local at = place(Vector3.new(700, 250, 50), true, "Walking", { drive })
		expect(at).toEqual(Vector2.new(700, 220))
		at = place(Vector3.new(2000, 0, 50), true, "Walking", { drive })
		expect(at).toEqual(Vector2.new(760, 220))
	end)

	it("stays behind the buttons rather than leading to another place", function()
		-- The right side of the smallest phone is full of them.
		local buttons = Rect.new(500, 100, 770, 390)
		local at = place(Vector3.new(2000, 0, 50), true, "Walking", { buttons })
		expect(at).toEqual(Vector2.new(760, 260))
	end)

	it("gives way to the button only where the player can post", function()
		expect(MarkRules.shows(8, true, "Walking")).toBe("Button")
		expect(MarkRules.shows(8, true, "Carrying")).toBe("Button")
		expect(MarkRules.shows(9, true, "Walking")).toBe("Mark")
		-- Right behind their back
		expect(MarkRules.shows(3, false, "Walking")).toBe("Mark")
		expect(MarkRules.shows(3, true, "Reading")).toBe("Mark")
	end)

	it("tells somebody in a seat beside the mailbox to get out", function()
		expect(MarkRules.shows(5, true, "Sitting")).toBe("GetOut")
		expect(MarkRules.shows(5, false, "Sitting")).toBe("GetOut")
		expect(MarkRules.shows(30, true, "Sitting")).toBe("Mark")
	end)
end)
