--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const measureFrames = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/Implementation/_SeasonTestSetup/measureFrames"
)

const FADE = 3

-- Frames of one length that fill this many seconds
local function add(frames: { number }, rate: number, seconds: number)
	for _ = 1, rate * seconds do
		table.insert(frames, 1 / rate)
	end
end

describe("measureFrames", function()
	it("has nothing to say about a smooth turn", function()
		local frames = {}
		add(frames, 60, 13)

		local measured = measureFrames(frames, FADE)
		expect(measured.Longest).toBeCloseTo(1 / 60)
		expect(measured.SmoothAfter).toBeLessThan(0.05)
	end)

	it("finds the longest hang", function()
		local frames = {}
		add(frames, 60, 1)
		table.insert(frames, 1.4)
		add(frames, 60, 11)

		expect(measureFrames(frames, FADE).Longest).toBeCloseTo(1.4)
	end)

	it("counts from the end of the fade until three smooth seconds have passed", function()
		local frames = {}
		add(frames, 60, FADE)
		add(frames, 15, 4)
		add(frames, 60, 6)

		-- 30 a second on average: 2 of the last 3 seconds at 15 and 1 at 60
		local measured = measureFrames(frames, FADE)
		expect(measured.SmoothAfter).toBeGreaterThan(4.9)
		expect(measured.SmoothAfter).toBeLessThan(5.1)
	end)

	it("says the whole time for a picture that stays slow", function()
		local frames = {}
		add(frames, 20, FADE + 10)

		expect(measureFrames(frames, FADE).SmoothAfter).toBeCloseTo(10)
	end)
end)
