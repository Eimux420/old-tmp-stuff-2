--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LettersRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/LettersRules"
)
const LogsRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/LogsRules")

-- When the board has new logs
const MORNING = 1797994215

describe("LogsRules", function()
	it("counts the logs of this day, and none of them the next morning", function()
		local memory = { n = 2, back = MORNING, did = 5 }

		expect(LogsRules.brought(memory, false)).toBe(5)
		expect(LogsRules.brought(memory, true)).toBe(0)
		expect(LogsRules.brought(nil, true)).toBe(0)
	end)

	it("remembers each log, and the job as done only with the last one", function()
		local round: LogsRules.Round = { Brought = 0 }
		local memory: LettersRules.Memory = { n = 2, back = 0, did = 8 }
		for number = 1, LogsRules.Count do
			expect(LogsRules.isDone(round)).toBe(false)
			memory = LogsRules.bring(memory, round, MORNING)
			expect(memory).toEqual({
				n = if number == LogsRules.Count then 3 else 2,
				back = MORNING,
				did = number,
			})
		end
		expect(LogsRules.isDone(round)).toBe(true)
	end)

	it("starts to remember with the first log of a player's life", function()
		expect(LogsRules.bring(nil, { Brought = 0 }, MORNING)).toEqual({
			n = 0,
			back = MORNING,
			did = 1,
		})
	end)

	it.each({
		{
			Now = "nothing is fetched",
			Brought = 0,
			Loaded = 0,
			Carries = false,
			Pile = true,
			Rack = false,
		},
		{
			Now = "one is in the hands",
			Brought = 0,
			Loaded = 1,
			Carries = true,
			Pile = false,
			Rack = true,
		},
		{
			Now = "some are on the van",
			Brought = 2,
			Loaded = 3,
			Carries = false,
			Pile = true,
			Rack = true,
		},
		{
			Now = "all others are on the van",
			Brought = 4,
			Loaded = 4,
			Carries = false,
			Pile = false,
			Rack = true,
		},
		{
			Now = "all are brought",
			Brought = 8,
			Loaded = 1,
			Carries = false,
			Pile = false,
			Rack = false,
		},
	})("marks the right places while $Now", function(row)
		expect(LogsRules.marks(row.Brought, row.Loaded, row.Carries)).toEqual({
			Pile = row.Pile,
			Rack = row.Rack,
		})
	end)
end)
