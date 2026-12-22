--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")

-- Seconds for a whole bolt of 8 steps with the wrench (file 01, section 5.3),
-- so one step takes 0.3.
const WRENCH = 2.4
-- A time long after every turn here is over.
const LATER = 60

-- A turn that starts at 0 seconds and has something to do.
local function begin(step: number, sign: number): Bolting.Turn
	local turn = Bolting.begin(step, sign, WRENCH, 0)
	assert(turn, "this bolt has nothing to turn")
	return turn
end

local function push(queue: Bolting.Queue, bolt: number, step: number, sign: number, now: number)
	return Bolting.push(queue, "w1", bolt, step, sign, WRENCH, now)
end

describe("Bolting score", function()
	it.each({
		{ Case = "a part without bolts", Bolts = "", Score = 1, State = "Tight" },
		{ Case = "a part with no step done", Bolts = "0000", Score = 0, State = "Resting" },
		{ Case = "a part with one step done", Bolts = "0100", Score = 1 / 32, State = "Loose" },
		{ Case = "a part a step short of half", Bolts = "8700", Score = 15 / 32, State = "Loose" },
		{ Case = "a part that is half done", Bolts = "8800", Score = 0.5, State = "Snug" },
		{ Case = "a part a step short of done", Bolts = "8878", Score = 31 / 32, State = "Snug" },
		{ Case = "a part with every step done", Bolts = "8888", Score = 1, State = "Tight" },
	})("calls $Case $State", function(row)
		expect(Bolting.score(row.Bolts)).toBeCloseTo(row.Score)
		expect(Bolting.state(row.Bolts)).toBe(row.State)
	end)
end)

describe("Bolting turns", function()
	it("does a step in each eighth of the bolt's time, until the bolt is tight", function()
		local turn = begin(0, 1)

		expect(Bolting.stepAt(turn, 0.29)).toBe(0)
		expect(Bolting.stepAt(turn, 0.3)).toBe(1)
		expect(Bolting.stepAt(turn, 2.1)).toBe(7)
		expect(Bolting.stepAt(turn, LATER)).toBe(8)
	end)

	it("loosens a bolt from where it is, until it is loose", function()
		local turn = begin(5, -1)

		expect(Bolting.stepAt(turn, 0.6)).toBe(3)
		expect(Bolting.stepAt(turn, LATER)).toBe(0)
	end)

	it("has nothing to do on a bolt that cannot go further", function()
		expect(Bolting.begin(8, 1, WRENCH, 0)).toBeNil()
		expect(Bolting.begin(0, -1, WRENCH, 0)).toBeNil()
	end)

	it.each({
		{ Case = "a quick tap", At = 0.01, Steps = 1 },
		{ Case = "letting go just after the second click", At = 0.63, Steps = 2 },
		{ Case = "letting go in the third step", At = 0.66, Steps = 3 },
		{ Case = "letting go of a tight bolt", At = LATER, Steps = 8 },
	})("ends $Case after step $Steps", function(row)
		local turn = begin(0, 1)

		Bolting.stopAfter(turn, Bolting.letGo(turn, row.At), row.At)

		expect(Bolting.stepAt(turn, LATER)).toBe(row.Steps)
	end)

	it("takes back no step that is done when a stop comes late", function()
		local turn = begin(0, 1)

		-- Three steps are done by now.
		Bolting.stopAfter(turn, 1, 0.9)

		expect(Bolting.stepAt(turn, LATER)).toBe(3)
	end)

	it("never goes on longer because of a stop", function()
		local turn = begin(0, 1)

		Bolting.stopAfter(turn, 2, 0.1)
		Bolting.stopAfter(turn, 6, 0.2)

		expect(Bolting.stepAt(turn, LATER)).toBe(2)
	end)
end)

describe("Bolting queue", function()
	it("starts the next bolt when the one before is done", function()
		local queue: Bolting.Queue = {}

		-- Three steps, which are done at 0.9.
		local first = push(queue, 1, 5, 1, 0)
		local second = push(queue, 2, 0, 1, 0.8)

		assert(first and second, "both bolts have something to turn")
		expect(Bolting.stepAt(first, LATER)).toBe(8)
		expect(Bolting.stepAt(second, 1.19)).toBe(0)
		expect(Bolting.stepAt(second, 1.2)).toBe(1)
	end)

	it("turns a bolt back from the step it is about to reach", function()
		local queue: Bolting.Queue = {}
		local there = push(queue, 1, 0, 1, 0)
		assert(there, "the bolt has a way to go")
		-- Let go on the way from step 1 to 2, which takes until 0.6.
		Bolting.stopAfter(there, 2, 0.4)

		local back = push(queue, 1, 1, -1, 0.4)

		assert(back, "the bolt has a way back")
		expect(Bolting.stepAt(back, 0.6)).toBe(2)
		expect(Bolting.stepAt(back, LATER)).toBe(0)
	end)

	it("comes back to a bolt at the step its waiting turn ends at", function()
		local queue: Bolting.Queue = {}
		for bolt = 1, 2 do
			local tap = push(queue, bolt, 0, 1, 0)
			assert(tap, "the bolt has a way to go")
			Bolting.stopAfter(tap, 1, 0)
		end

		local again = push(queue, 1, 0, 1, 0.1)

		assert(again, "the bolt has a way to go")
		expect(Bolting.stepAt(again, 0.6)).toBe(1)
	end)

	it("reports each step once, and each bolt that is over", function()
		local queue: Bolting.Queue = {}
		local reports: { string } = {}
		local function run(now: number)
			Bolting.run(queue, now, function(job: Bolting.Job, step: number)
				table.insert(reports, `bolt {job.Bolt} at {step}`)
			end, function(job: Bolting.Job)
				table.insert(reports, `bolt {job.Bolt} over`)
			end)
		end
		push(queue, 1, 6, 1, 0)
		push(queue, 2, 7, 1, 0.5)

		run(0.1)
		run(0.4)
		run(0.4)
		run(1)

		expect(reports).toEqual({
			"bolt 1 at 7",
			"bolt 1 at 8",
			"bolt 1 over",
			"bolt 2 at 8",
			"bolt 2 over",
		})
	end)
end)
