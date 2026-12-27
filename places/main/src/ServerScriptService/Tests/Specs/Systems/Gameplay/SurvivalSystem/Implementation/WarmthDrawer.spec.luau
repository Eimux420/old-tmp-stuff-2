--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const WarmthDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/Implementation/WarmthDrawer"
)

local function problemWith(name: string, value: any): string?
	local contents: any = WarmthDrawer.Blank()
	contents[name] = value
	return WarmthDrawer.Problem(contents)
end

describe("WarmthDrawer", function()
	it("starts a new player half warm, a little hungry and without any time played", function()
		expect(WarmthDrawer.Blank()).toEqual({ warmth = 55, hunger = 75, played = 0 })
	end)

	it("takes everything a player's bars can be", function()
		expect(WarmthDrawer.Problem({ warmth = 0, hunger = 0, played = 0 })).toBeNil()
		expect(WarmthDrawer.Problem({ warmth = 100, hunger = 33.3, played = 9e6 })).toBeNil()
	end)

	it.each({
		{ "warmth", -1 },
		{ "warmth", 100.1 },
		{ "warmth", 0 / 0 },
		{ "warmth", "50" },
		{ "hunger", 0 / 0 },
		{ "hunger", 101 },
		{ "played", -1 },
		{ "played", math.huge },
	} :: { { any } })("doesn't take a %s of %s", function(name: string, value: any)
		expect(problemWith(name, value)).toContain(name)
	end)
end)
