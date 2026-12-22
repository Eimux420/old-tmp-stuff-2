--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Places = require("@game/ServerScriptService/Modules/Shared/Places")

-- What a record says, and what it means.
const KNOWN: { { any } } = {
	{ "car:v1:carb", { Kind = "car", Holder = "v1", Spot = "carb" } },
	{ "stand:s1:carb", { Kind = "stand", Holder = "s1", Spot = "carb" } },
	{ "cargo:4ldqpds.2:1", { Kind = "cargo", Holder = "4ldqpds.2", Spot = "1" } },
	{ "cargo:v2:4", { Kind = "cargo", Holder = "v2", Spot = "4" } },
	{ "box:c4", { Kind = "box", Holder = "c4" } },
	{ "bp:12345", { Kind = "bp", Holder = "12345" } },
	{ "hands:12345", { Kind = "hands", Holder = "12345" } },
	{ "world", { Kind = "world" } },
	{ "ground", { Kind = "ground" } },
	{ "lost", { Kind = "lost" } },
}

const UNKNOWN: { any } = {
	"",
	"car",
	"car:v1",
	"car:v1:",
	"car::carb",
	"car:v1:carb:2",
	"box",
	"box:",
	"world:1",
	"moon",
	-- The van has four cargo places.
	"cargo:v2:0",
	"cargo:v2:5",
	"cargo:v2:1.5",
	"cargo:v2",
	12,
	true,
}

describe("Places.read", function()
	it.each(KNOWN)("knows %s", function(at: any, place: any)
		expect(Places.read(at)).toEqual(place)
	end)

	it("gives nil for a place that is not in the list", function()
		for _, at in UNKNOWN do
			expect(Places.read(at)).toBeNil()
		end
		expect(Places.read(nil)).toBeNil()
	end)
end)

describe("Places.canBeSaved", function()
	it("is true for every place but somebody's hands", function()
		for _, known in KNOWN do
			expect(Places.canBeSaved(known[1])).toBe(known[2].Kind ~= "hands")
		end
	end)

	it("is false for a place that is not in the list", function()
		expect(Places.canBeSaved("moon")).toBe(false)
	end)
end)

describe("Places.needsPosition", function()
	it("is true only for what lies on the ground", function()
		for _, known in KNOWN do
			local kind = known[2].Kind
			expect(Places.needsPosition(known[1])).toBe(kind == "world" or kind == "ground")
		end
	end)
end)

describe("the places written by code", function()
	it("read back as what went in", function()
		expect(Places.read(Places.onCar("v1", "carb"))).toEqual(KNOWN[1][2])
		expect(Places.read(Places.onStand("s1", "carb"))).toEqual(KNOWN[2][2])
		expect(Places.read(Places.inCargo("v2", 4))).toEqual(KNOWN[4][2])
		expect(Places.read(Places.inBox("c4"))).toEqual(KNOWN[5][2])
		expect(Places.read(Places.inBackpack(12345))).toEqual(KNOWN[6][2])
		expect(Places.read(Places.inHands(12345))).toEqual(KNOWN[7][2])
	end)

	it("are a coder's mistake when no such place exists", function()
		expect(function()
			Places.inCargo("v2", 5)
		end).toThrow("cargo:v2:5")
		expect(function()
			Places.onCar("a:b", "carb")
		end).toThrow("car:a:b:carb")
	end)

	it("know players of Studio's own tests, whose ids are below zero", function()
		expect(Places.read(Places.inHands(-1))).toEqual({ Kind = "hands", Holder = "-1" })
	end)
end)
