--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MarkRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/MarkRules")

const VIEW = Vector2.new(800, 400)

describe("MarkRules", function()
	it("stands on a place that you see", function()
		local at = MarkRules.place(Vector3.new(300, 200, 50), false, VIEW, "Walking")
		expect(at).toEqual(Vector2.new(300, 200))
	end)

	it("stays clear of the edges, and of the buttons at the top", function()
		local at = MarkRules.place(Vector3.new(790, -90, 50), true, VIEW, "Walking")
		expect(at).toEqual(Vector2.new(760, 110))
		at = MarkRules.place(Vector3.new(5, 900, 50), false, VIEW, "Walking")
		expect(at).toEqual(Vector2.new(40, 370))
	end)

	it("waits under a phone's buttons for a place beside the screen", function()
		local at = MarkRules.place(Vector3.new(2000, -90, 50), true, VIEW, "Walking")
		expect(at).toEqual(Vector2.new(760, 260))
		at = MarkRules.place(Vector3.new(-2000, 900, 50), false, VIEW, "Walking")
		expect(at).toEqual(Vector2.new(40, 260))
	end)

	it("waits at the side to turn to for a place behind you", function()
		-- Behind the camera, a point's X is mirrored and says nothing.
		expect(MarkRules.place(Vector3.new(100, 200, -50), true, VIEW, "Walking").X).toBe(760)
		expect(MarkRules.place(Vector3.new(700, 200, -50), false, VIEW, "Walking").X).toBe(40)
	end)

	it("knows what is beside the screen or behind the camera", function()
		expect(MarkRules.isUnseen(Vector3.new(300, 200, 50), VIEW)).toBe(false)
		expect(MarkRules.isUnseen(Vector3.new(900, 200, 50), VIEW)).toBe(true)
		expect(MarkRules.isUnseen(Vector3.new(300, 200, -50), VIEW)).toBe(true)
	end)

	it("waits higher in a seat, over the pedals", function()
		local at = MarkRules.place(Vector3.new(2000, 0, 50), true, VIEW, "Sitting")
		expect(at).toEqual(Vector2.new(760, 180))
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
