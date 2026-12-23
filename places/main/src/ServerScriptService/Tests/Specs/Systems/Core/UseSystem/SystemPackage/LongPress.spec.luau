--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LongPress =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/LongPress")

local press: LongPress.LongPress

beforeEach(function()
	press = LongPress.new()
end)

-- Holds for this many seconds, 10 steps in each, while the button is on key.
-- Answers how often the press was full.
local function hold(seconds: number, key: string?): number
	local times = 0
	for _ = 1, math.round(seconds * 10) do
		if press:Update(0.1, key) then
			times += 1
		end
	end
	return times
end

describe("LongPress", function()
	it("counts once, when it has lasted for its time", function()
		press:Begin("car", 3)

		expect(hold(2.9, "car")).toBe(0)
		expect(hold(0.2, "car")).toBe(1)
		-- The player still holds it.
		expect(hold(10, "car")).toBe(0)
	end)

	it("fills up evenly, and is empty again when it is over", function()
		expect(press:Filled()).toBe(0)
		press:Begin("car", 2)
		hold(0.5, "car")
		expect(press:Filled()).toBeCloseTo(0.25)
		hold(1, "car")
		expect(press:Filled()).toBeCloseTo(0.75)
		hold(1, "car")
		expect(press:Filled()).toBe(0)
	end)

	it("starts from zero when the player lets go", function()
		press:Begin("car", 3)
		hold(2.5, "car")
		press:LetGo()
		expect(press:Filled()).toBe(0)
		expect(hold(5, "car")).toBe(0)

		press:Begin("car", 3)
		expect(hold(2.5, "car")).toBe(0)
		expect(hold(1, "car")).toBe(1)
	end)

	it.each({
		{ Case = "the button goes to something else", Key = "door" :: string? },
		{ Case = "nothing is in reach any more", Key = nil :: string? },
	})("is over when $Case, also when the first thing comes back", function(row)
		press:Begin("car", 3)
		hold(2, "car")
		hold(0.1, row.Key)

		expect(press:Filled()).toBe(0)
		expect(hold(5, "car")).toBe(0)
		expect(hold(5, row.Key)).toBe(0)
	end)

	it("knows what is being held", function()
		expect(press:IsOn("car")).toBe(false)
		press:Begin("car", 3)
		expect(press:IsOn("car")).toBe(true)
		expect(press:IsOn("door")).toBe(false)
		press:LetGo()
		expect(press:IsOn("car")).toBe(false)
	end)

	it("tells a press that was too short from one that is over", function()
		expect(press:LetGo()).toBe(false)
		press:Begin("car", 1)
		expect(press:LetGo()).toBe(true)
		press:Begin("car", 1)
		hold(1.5, "car")
		expect(press:LetGo()).toBe(false)
	end)

	it("says its time in words", function()
		expect(LongPress.words(1)).toBe("1 second")
		expect(LongPress.words(3)).toBe("3 seconds")
		expect(LongPress.words(1.5)).toBe("1.5 seconds")
	end)
end)
