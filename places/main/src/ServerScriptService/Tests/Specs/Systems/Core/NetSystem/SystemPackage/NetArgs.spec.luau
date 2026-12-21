--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NetArgs =
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetArgs")
const NetTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetTypes")

type Arg = NetTypes.Arg
type Remote = NetTypes.Remote

const matches = NetArgs.matches

local function remote(name: string, args: { Arg }): Remote
	return { Name = name, IsFromClient = true, IsUnreliable = false, PerSecond = 2, Args = args }
end

-- Remotes made for these specs, one for each kind of argument.
const FIT = remote("Fit", {
	{ Name = "partUid", Kinds = { "string" }, IsOptional = false, MaxLength = 12 },
	{ Name = "slotId", Kinds = { "string" }, IsOptional = false, MaxLength = 24 },
})
const NAME = remote("Name", {
	{ Name = "name", Kinds = { "string" }, IsOptional = false, MaxLength = 5 },
})
const NOTE = remote("Note", { { Name = "note", Kinds = { "string" }, IsOptional = false } })
const BOLT = remote("Bolt", {
	{ Name = "bolt", Kinds = { "number" }, IsOptional = false, IsWhole = true, Min = 1, Max = 16 },
})
const STEER = remote("Steer", { { Name = "value", Kinds = { "number" }, IsOptional = false } })
const PING = remote("Ping", { { Name = "position", Kinds = { "Vector3" }, IsOptional = false } })
const CREW = remote("Crew", {
	{ Name = "action", Kinds = { "string" }, IsOptional = false, MaxLength = 16 },
	{ Name = "flag", Kinds = { "boolean" }, IsOptional = true },
})
const SETTING = remote("Setting", {
	{
		Name = "value",
		Kinds = { "boolean", "number", "string" },
		IsOptional = false,
		MaxLength = 16,
	},
})

describe("NetArgs", function()
	it("takes arguments of the remote's kinds and sizes", function()
		expect(matches(FIT, "k3f", "carb")).toBe(true)
	end)

	it("refuses an argument of the wrong kind", function()
		expect(matches(FIT, 5, "carb")).toBe(false)
		expect(matches(FIT, "k3f", true)).toBe(false)
	end)

	it("refuses too few or too many arguments", function()
		expect(matches(FIT, "k3f")).toBe(false)
		expect(matches(FIT, "k3f", "carb", "extra")).toBe(false)
		expect(matches(FIT, "k3f", "carb", nil)).toBe(false)
	end)

	it("refuses text longer than its limit", function()
		expect(matches(FIT, string.rep("a", 12), "carb")).toBe(true)
		expect(matches(FIT, string.rep("a", 13), "carb")).toBe(false)
	end)

	it("counts a text limit in characters, not bytes", function()
		-- "jäätä" (ice) is 5 characters in 8 bytes, "jäätie" 6 characters.
		expect(matches(NAME, "j\u{E4}\u{E4}t\u{E4}")).toBe(true)
		expect(matches(NAME, "j\u{E4}\u{E4}tie")).toBe(false)
	end)

	it("refuses text that is not valid UTF-8", function()
		expect(matches(NAME, "\255")).toBe(false)
		-- Half of a UTF-16 surrogate pair, which no save can hold.
		expect(matches(NAME, "\237\160\128")).toBe(false)
	end)

	it("takes no text for an argument without a limit", function()
		expect(matches(NOTE, "a")).toBe(false)
	end)

	it("refuses a number that is NaN or infinite", function()
		expect(matches(STEER, 0.5)).toBe(true)
		expect(matches(STEER, 0 / 0)).toBe(false)
		expect(matches(STEER, math.huge)).toBe(false)
		expect(matches(STEER, -math.huge)).toBe(false)
	end)

	it("refuses a whole number that is not whole or out of its range", function()
		expect(matches(BOLT, 1)).toBe(true)
		expect(matches(BOLT, 16)).toBe(true)
		expect(matches(BOLT, 0)).toBe(false)
		expect(matches(BOLT, 17)).toBe(false)
		expect(matches(BOLT, 1.5)).toBe(false)
	end)

	it("refuses tables and Instances", function()
		expect(matches(FIT, {}, "carb")).toBe(false)
		expect(matches(SETTING, { "high" })).toBe(false)
		expect(matches(FIT, "k3f", Instance.new("Folder"))).toBe(false)
	end)

	it("takes a Vector3 only when all its parts are finite", function()
		expect(matches(PING, Vector3.new(1, 2, 3))).toBe(true)
		expect(matches(PING, Vector3.new(0 / 0, 0, 0))).toBe(false)
		expect(matches(PING, Vector3.new(0, math.huge, 0))).toBe(false)
	end)

	it("lets a client leave out an optional argument", function()
		expect(matches(CREW, "leave")).toBe(true)
		expect(matches(CREW, "kick", true)).toBe(true)
		expect(matches(CREW, "kick", "yes")).toBe(false)
	end)

	it("takes any of an argument's kinds", function()
		expect(matches(SETTING, true)).toBe(true)
		expect(matches(SETTING, 3)).toBe(true)
		expect(matches(SETTING, "high")).toBe(true)
		expect(matches(SETTING, string.rep("a", 17))).toBe(false)
		expect(matches(SETTING, Vector3.zero)).toBe(false)
	end)
end)
