--!strict

const SeasonTest = require("../SeasonTest")

type Line = SeasonTest.Line
type State = SeasonTest.State

type Notes = {
	Title: string,
	Checked: number,
	Problems: { string },
	Skipped: string?,
}

--[[
	Keeps what the season test found, line by line of its pass list (file 06,
	section 13.2), and says which lines are green.
]]
local Module = {}
Module.__index = Module

export type PassList = typeof(setmetatable({} :: { _Notes: { Notes }, _IsDone: boolean }, Module))

function Module.new(titles: { string }): PassList
	local notes: { Notes } = {}
	for index, title in titles do
		notes[index] = { Title = title, Checked = 0, Problems = {}, Skipped = nil }
	end
	return setmetatable({ _Notes = notes, _IsDone = false }, Module)
end

-- Notes one check of a line. The problem says what is wrong when it isn't right.
function Module.Check(self: PassList, line: number, isRight: boolean, problem: string)
	local notes = self._Notes[line]
	notes.Checked += 1
	if not isRight then
		table.insert(notes.Problems, problem)
	end
end

-- Says why a line is not checked in this run.
function Module.Skip(self: PassList, line: number, why: string)
	self._Notes[line].Skipped = why
end

-- Ends the test. A line that nothing was checked for can't be green.
function Module.Finish(self: PassList)
	self._IsDone = true
end

local function read(notes: Notes, isDone: boolean): (State, string)
	local problems = #notes.Problems
	if problems > 0 then
		local more = if problems > 1 then ` (and {problems - 1} more)` else ""
		return "Red", notes.Problems[1] .. more
	elseif notes.Skipped then
		return "Skipped", notes.Skipped
	elseif not isDone then
		return "Waiting", `{notes.Checked} checks right so far`
	elseif notes.Checked == 0 then
		return "Red", "Nothing was checked"
	end
	return "Green", `{notes.Checked} checks, all right`
end

function Module.GetLines(self: PassList): { Line }
	local lines: { Line } = {}
	for index, notes in self._Notes do
		local state: State, text = read(notes, self._IsDone)
		lines[index] = { Title = notes.Title, State = state, Text = text }
	end
	return lines
end

-- Every problem of every line, for the log.
function Module.GetProblems(self: PassList): { string }
	local all: { string } = {}
	for index, notes in self._Notes do
		for _, problem in notes.Problems do
			table.insert(all, `line {index}: {problem}`)
		end
	end
	return all
end

return Module
