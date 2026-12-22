--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SeasonReport = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/Implementation/SeasonReport"
)

-- The Dev remote carries this many characters.
const REMOTE_LENGTH = 200

describe("SeasonReport", function()
	it("reads what it wrote", function()
		local report: SeasonReport.Report = {
			Kind = "Shown",
			Id = 3,
			First = 0.125,
			Second = 2,
			Text = "Ice,Trees",
		}

		expect(SeasonReport.read(SeasonReport.write(report))).toEqual(report)
	end)

	it("keeps the bars in an error's text", function()
		local line = SeasonReport.write({
			Kind = "Error",
			Id = 1,
			First = 0,
			Second = 0,
			Text = "a | b | c",
		})

		local report = SeasonReport.read(line)
		expect(report and report.Text).toBe("a | b | c")
	end)

	it("tells names apart that have a comma", function()
		local names = { "Packed snow", "Mud, level 1" }

		expect(SeasonReport.split(SeasonReport.join(names))).toEqual({
			"Mud, level 1",
			"Packed snow",
		})
		expect(SeasonReport.split(SeasonReport.join({}))).toEqual({})
	end)

	it("fits into the remote with the longest text", function()
		local line = SeasonReport.write({
			Kind = "Arrived",
			Id = 999999,
			First = -999999.999,
			Second = -999999.999,
			Text = string.rep("x", 1000),
		})

		expect(#line).toBeLessThanOrEqual(REMOTE_LENGTH)
	end)

	it("turns down what is no report", function()
		for _, line in
			{
				"",
				"Shown",
				"Shown|1|2|3",
				"Hacked|1|2|3|",
				"Shown|one|2|3|",
				"Shown|1|nan|3|",
				"Shown|1|2|inf|",
				"Shown|1|2|1e300|",
			}
		do
			expect(SeasonReport.read(line)).toBeNil()
		end
	end)
end)
