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
		local at = MarkRules.place(Vector3.new(300, 200, 50), false, VIEW)
		expect(at).toEqual(Vector2.new(300, 200))
	end)

	it("stays clear of the edges, and of the buttons at the top", function()
		local at = MarkRules.place(Vector3.new(790, -90, 50), true, VIEW)
		expect(at).toEqual(Vector2.new(760, 110))
		at = MarkRules.place(Vector3.new(5, 900, 50), false, VIEW)
		expect(at).toEqual(Vector2.new(40, 370))
	end)

	it("waits at the middle of a side for a place beside the screen", function()
		local at = MarkRules.place(Vector3.new(2000, -90, 50), true, VIEW)
		expect(at).toEqual(Vector2.new(760, 180))
		at = MarkRules.place(Vector3.new(-2000, 900, 50), false, VIEW)
		expect(at).toEqual(Vector2.new(40, 180))
	end)

	it("waits at the side to turn to for a place behind you", function()
		-- Behind the camera, a point's X is mirrored and says nothing.
		expect(MarkRules.place(Vector3.new(100, 200, -50), true, VIEW).X).toBe(760)
		expect(MarkRules.place(Vector3.new(700, 200, -50), false, VIEW).X).toBe(40)
	end)
end)
