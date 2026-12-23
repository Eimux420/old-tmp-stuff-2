--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const UseRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseRules")

-- The middle of a player's body, and their eyes.
const BODY = Vector3.new(100, 3, 100)
const EYES = BODY + Vector3.new(0, 2, 0)
const NORTH, EAST = -Vector3.zAxis, Vector3.xAxis

local function throughEyes(way: Vector3): CFrame
	return CFrame.lookAlong(EYES, way)
end

-- A camera 12 studs behind the player, that looks down at them.
local function fromBehind(way: Vector3): CFrame
	return CFrame.lookAt(BODY - way * 12 + Vector3.new(0, 6, 0), BODY)
end

-- Something at the height of the eyes, this far from them.
local function choice(key: string, offset: Vector3, weight: number?): UseRules.Choice
	return { Key = key, At = EYES + offset, Weight = weight }
end

describe("UseRules.choose", function()
	it("has nothing to choose when nothing is in reach", function()
		expect(UseRules.choose({}, BODY, throughEyes(NORTH), nil)).toBeNil()
		expect(UseRules.choose({}, BODY, throughEyes(NORTH), "gone")).toBeNil()
	end)

	it("takes the nearer of two that the player looks at", function()
		local near, far = choice("near", NORTH * 3), choice("far", NORTH * 6)

		expect(UseRules.choose({ near, far }, BODY, throughEyes(NORTH), nil)).toBe("near")
		expect(UseRules.choose({ far, near }, BODY, throughEyes(NORTH), nil)).toBe("near")
	end)

	it.each({
		{ Case = "through the eyes", View = throughEyes(EAST) },
		{ Case = "from behind", View = fromBehind(EAST) },
	})("takes the one the player looks at, not the nearest one, $Case", function(row)
		local beside = choice("beside", NORTH * 2)
		local ahead = choice("ahead", EAST * 6)

		expect(UseRules.choose({ beside, ahead }, BODY, row.View, nil)).toBe("ahead")
	end)

	it("tells two parts side by side on a bench apart", function()
		local left = choice("left", NORTH * 4 - EAST * 1.4)
		local right = choice("right", NORTH * 4 + EAST * 1.4)
		local atLeft = CFrame.lookAt(EYES, left.At)
		local atRight = CFrame.lookAt(EYES, right.At)

		expect(UseRules.choose({ left, right }, BODY, atLeft, nil)).toBe("left")
		expect(UseRules.choose({ left, right }, BODY, atRight, nil)).toBe("right")
	end)

	it("tells two small parts close together in an engine bay apart", function()
		local front = choice("front", Vector3.new(0, -2, -3))
		local deeper = choice("deeper", Vector3.new(0.6, -2.3, -3.2))
		local atFront = CFrame.lookAt(EYES, front.At)
		local atDeeper = CFrame.lookAt(EYES, deeper.At)

		expect(UseRules.choose({ front, deeper }, BODY, atFront, "deeper")).toBe("front")
		expect(UseRules.choose({ front, deeper }, BODY, atDeeper, "front")).toBe("deeper")
	end)

	it("takes a seat straight ahead before a wheel on the ground on the way to it", function()
		local seat = choice("seat", Vector3.new(0, -2.4, -10.4))
		local wheel = choice("wheel", Vector3.new(0, -3.8, -5.2))

		expect(UseRules.choose({ seat, wheel }, BODY, CFrame.lookAt(EYES, seat.At), nil)).toBe(
			"seat"
		)
		expect(UseRules.choose({ seat, wheel }, BODY, CFrame.lookAt(EYES, wheel.At), nil)).toBe(
			"wheel"
		)
	end)

	it("counts a quarter turn like 30 studs, and a half one like 60", function()
		local view = throughEyes(NORTH)
		local ahead = UseRules.weigh(EYES + NORTH * 4, BODY, view)

		expect(UseRules.weigh(EYES + EAST * 4, BODY, view) - ahead).toBeCloseTo(30)
		expect(UseRules.weigh(EYES - NORTH * 4, BODY, view) - ahead).toBeCloseTo(60)
	end)

	it("stays on the present one until another is clearly better", function()
		local first, second = choice("first", NORTH * 4), choice("second", NORTH * 3.5)
		local muchNearer = choice("third", NORTH * 2)
		local view = throughEyes(NORTH)

		expect(UseRules.choose({ first, second }, BODY, view, "first")).toBe("first")
		expect(UseRules.choose({ first, second }, BODY, view, "second")).toBe("second")
		expect(UseRules.choose({ first, muchNearer }, BODY, view, "first")).toBe("third")
	end)

	it("counts a choice's own weight against it", function()
		local taken = choice("taken", NORTH * 3, 4)
		local fits = choice("fits", NORTH * 5)

		expect(UseRules.choose({ taken, fits }, BODY, throughEyes(NORTH), nil)).toBe("fits")
	end)

	it("can choose what the player stands on, whatever they look at", function()
		local under: UseRules.Choice = { Key = "under", At = BODY }

		expect(UseRules.choose({ under }, BODY, fromBehind(NORTH), nil)).toBe("under")
		expect(UseRules.weigh(BODY, BODY, fromBehind(NORTH))).toBe(0)
	end)
end)
