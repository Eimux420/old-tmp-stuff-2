--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LogsPaper =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/Implementation/LogsPaper")
const UseRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseRules")

-- High up, away from everything that stands in a place
const GROUND = Vector3.new(0, 2000, 0)
const BODY, EYES = 3, 4.5
-- Halvor's notes hang on this part of the board and outwards, on both sides.
const NOTES_FROM = 2.3

local board: Part
local paper: BasePart

-- What somebody gets who stands so many studs in front of the board and looks at a place.
-- The button of the letters is the board's.
local function pick(studs: number, target: Vector3): string?
	local ground = GROUND + board.CFrame.LookVector * studs
	local choices: { UseRules.Choice } = {
		{ Key = "Letters", At = board.Position, Weight = nil, Group = nil },
		{ Key = "Logs", At = paper.Position, Weight = nil, Group = nil },
	}
	local view = CFrame.lookAt(ground + EYES * Vector3.yAxis, target)
	return UseRules.choose(choices, ground + BODY * Vector3.yAxis, view, nil)
end

beforeEach(function()
	board = Instance.new("Part")
	board.Anchored = true
	board.Size = Vector3.new(10, 5, 0.4)
	board.Position = GROUND + Vector3.new(0, 5, 0)
	board.Parent = workspace
	paper = LogsPaper.hang(board)
end)

afterEach(function()
	board:Destroy()
end)

describe("the paper about the logs", function()
	it("leaves the letters to somebody who looks at the middle of the board", function()
		for studs = 7, 3, -1 do
			expect(pick(studs, board.Position)).toBe("Letters")
		end
	end)

	it("gives the logs to somebody who looks at it", function()
		for studs = 7, 3, -1 do
			expect(pick(studs, paper.Position)).toBe("Logs")
		end
	end)

	it("hangs on the board, beside Halvor's notes", function()
		local at = board.CFrame:ToObjectSpace(paper.CFrame)
		local half = at:VectorToWorldSpace(paper.Size / 2):Abs()
		expect(math.abs(at.X) + half.X).toBeLessThan(NOTES_FROM)
		expect(math.abs(at.Y) + half.Y).toBeLessThan(board.Size.Y / 2)
		-- In front of it, for whoever stands there
		expect(at.Z).toBeLessThan(-board.Size.Z / 2)
	end)
end)
