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

describe("UseRules.choose, among the seats of a car", function()
	-- The Valko van, which points north. The driver sits on the left, in the
	-- west, and the ground is at 0.
	local DRIVER, MIDDLE = Vector3.new(-1.85, 2.3, -1), Vector3.new(0.1, 2.3, -1)
	local PASSENGER = Vector3.new(1.9, 2.3, -1)
	-- Beside the front wheel on the driver's side, and at the other door.
	local AT_DRIVER, AT_PASSENGER = Vector3.new(-5, 3, -5), Vector3.new(5, 3, -2)

	local function seat(key: string, at: Vector3, weight: number?): UseRules.Choice
		return { Key = key, At = at, Weight = weight, Group = "van" }
	end

	local function eyesOn(from: Vector3, target: Vector3): CFrame
		return CFrame.lookAt(from + Vector3.new(0, 2, 0), target)
	end

	local drive, middle = seat("drive", DRIVER), seat("middle", MIDDLE)
	local ride = seat("ride", PASSENGER)
	local van = { drive, middle, ride }

	it.each({
		{ Case = "it", At = DRIVER },
		{ Case = "the middle one", At = MIDDLE },
		{ Case = "the one on the other side", At = PASSENGER },
	})("takes the driver's one at the driver's door, also when they look at $Case", function(row)
		expect(UseRules.choose(van, AT_DRIVER, eyesOn(AT_DRIVER, row.At), nil)).toBe("drive")
	end)

	it("needs the group for that", function()
		local loose: { UseRules.Choice } =
			{ { Key = "drive", At = DRIVER }, { Key = "middle", At = MIDDLE } }
		expect(UseRules.choose(loose, AT_DRIVER, eyesOn(AT_DRIVER, MIDDLE), nil)).toBe("middle")
	end)

	it("takes the passenger's one at the other door", function()
		expect(UseRules.choose(van, AT_PASSENGER, eyesOn(AT_PASSENGER, DRIVER), nil)).toBe("ride")
	end)

	it("takes the next one once somebody sits in the nearest", function()
		local view = eyesOn(AT_DRIVER, DRIVER)
		expect(UseRules.choose({ middle, ride }, AT_DRIVER, view, nil)).toBe("middle")
	end)

	it("takes another one after a tap on its dot", function()
		local tapped = seat("ride", PASSENGER, -1000)
		local view = eyesOn(AT_DRIVER, DRIVER)
		expect(UseRules.choose({ drive, middle, tapped }, AT_DRIVER, view, "drive")).toBe("ride")
	end)

	it("lets a head start of half a stud decide in front of the car", function()
		local front = Vector3.new(0, 3, -10)
		local first = seat("drive", DRIVER, -0.5)
		local view = eyesOn(front, MIDDLE)

		expect(UseRules.choose(van, front, view, nil)).toBe("middle")
		expect(UseRules.choose({ first, middle, ride }, front, view, nil)).toBe("drive")
	end)

	it("still lets something else win that the player looks at", function()
		local wheel: UseRules.Choice = { Key = "wheel", At = Vector3.new(-5, 0.8, -9) }
		local choices = { drive, middle, ride, wheel }

		expect(UseRules.choose(choices, AT_DRIVER, eyesOn(AT_DRIVER, wheel.At), nil)).toBe("wheel")
		expect(UseRules.choose(choices, AT_DRIVER, eyesOn(AT_DRIVER, MIDDLE), nil)).toBe("drive")
	end)

	it("keeps two cars apart", function()
		local other: UseRules.Choice =
			{ Key = "kettu", At = Vector3.new(-9, 2.3, -5), Group = "kettu" }
		local choices = { drive, middle, ride, other }

		expect(UseRules.choose(choices, AT_DRIVER, eyesOn(AT_DRIVER, other.At), nil)).toBe("kettu")
		expect(UseRules.choose(choices, AT_DRIVER, eyesOn(AT_DRIVER, DRIVER), nil)).toBe("drive")
	end)
end)

describe("UseRules.isFaced", function()
	it.each({
		{ Case = "straight ahead", At = NORTH * 4, Is = true },
		{ Case = "a little to the side", At = NORTH * 4 + EAST * 2, Is = true },
		{ Case = "far down, but ahead", At = NORTH * 2 - Vector3.yAxis * 4, Is = true },
		{ Case = "at the player's feet", At = Vector3.new(0, -3, 0), Is = true },
		{ Case = "halfway to the side", At = NORTH * 4 + EAST * 4, Is = true },
		{ Case = "far to the side", At = NORTH * 2 + EAST * 4, Is = false },
		{ Case = "beside the player", At = EAST * 4, Is = false },
		{ Case = "behind the player", At = -NORTH * 4, Is = false },
	})("answers $Is for something $Case", function(row)
		expect(UseRules.isFaced(BODY + row.At, BODY, NORTH)).toBe(row.Is)
		-- A camera from behind looks down as well.
		expect(UseRules.isFaced(BODY + row.At, BODY, fromBehind(NORTH).LookVector)).toBe(row.Is)
	end)
end)
