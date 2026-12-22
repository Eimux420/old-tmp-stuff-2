--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

-- Each in pixels, with the scale it gets.
const VIEWS: { { any } } = {
	{ "a small phone", Vector2.new(568, 320), 1 },
	{ "a tablet", Vector2.new(1180, 820), 1 },
	{ "a 1080p screen", Vector2.new(1920, 1080), 1 },
	{ "a 4K screen", Vector2.new(3840, 2160), 2 },
	{ "a tall window on a 4K screen", Vector2.new(2160, 3840), 2 },
	{ "an 8K screen, which stops at 3", Vector2.new(7680, 4320), 3 },
}
-- Each in units.
const PHONES: { { any } } = {
	{ "a small phone", Vector2.new(568, 320), true },
	{ "a large phone", Vector2.new(932, 430), true },
	{ "a phone held upright", Vector2.new(390, 844), true },
	{ "a tablet", Vector2.new(1024, 768), false },
	{ "a laptop", Vector2.new(1366, 768), false },
}

describe("Screen.scaleFor", function()
	it.each(VIEWS)("fits what we draw to %s", function(_name, view, scale)
		expect(Screen.scaleFor(view, false)).toBeCloseTo(scale)
	end)

	it("makes everything larger on a TV, which stands far away", function()
		expect(Screen.scaleFor(Vector2.new(1920, 1080), true)).toBeCloseTo(1.25)
	end)
end)

describe("Screen.isPhoneSize", function()
	it.each(PHONES)("knows %s", function(_name, view, isPhone)
		expect(Screen.isPhoneSize(view)).toBe(isPhone)
	end)
end)
