--!strict

const HttpService = game:GetService("HttpService")

const PassList = require("./_PassList")
const SeasonReport = require("../SeasonReport")
const SeasonTest = require("../SeasonTest")

export type Run = {
	List: PassList.PassList,
	-- The turn it is at, from 1
	Turn: number,
	Turns: number,
	-- The turns of the year before its first one
	TurnsBefore: number,
	Now: string,
	IsRunning: boolean,
	IsStopping: boolean,
	Extras: { string },
	-- What the devices sent, by player, kind and id. For what is about a turn,
	-- the id is the run's own turn.
	Reports: { [string]: SeasonReport.Report? },
	Rides: number,
}

-- What pause throws to end a test that somebody stopped.
const STOPPED = "The season test was stopped"
-- The devices count every turn of the year.
const IS_ABOUT_TURN: { [string]: boolean } =
	{ Shown = true, Arrived = true, Frames = true, Memory = true }

--[[
	What a season test that runs knows, and how its steps wait.
]]
local Module = {}

Module.Stopped = STOPPED

function Module.new(titles: { string }, turns: number): Run
	return {
		List = PassList.new(titles),
		Turn = 0,
		Turns = turns,
		TurnsBefore = 0,
		Now = "",
		IsRunning = true,
		IsStopping = false,
		Extras = {},
		Reports = {},
		Rides = 0,
	}
end

-- Shows how the test stands on every screen.
function Module.publish(run: Run)
	local results: SeasonTest.Results = {
		Turn = run.Turn,
		Turns = run.Turns,
		Now = run.Now,
		IsRunning = run.IsRunning,
		Lines = run.List:GetLines(),
		Extras = run.Extras,
	}
	workspace:SetAttribute(SeasonTest.Results, HttpService:JSONEncode(results))
end

-- Says on every screen what the test does now.
function Module.say(run: Run, text: string)
	run.Now = text
	Module.publish(run)
end

-- Waits a frame, or ends the test when somebody stopped it.
function Module.step(run: Run)
	if run.IsStopping then
		error(STOPPED, 0)
	end
	task.wait()
end

function Module.pause(run: Run, seconds: number)
	local ends = os.clock() + seconds
	repeat
		Module.step(run)
	until os.clock() >= ends
end

local function keyOf(player: Player, kind: SeasonReport.Kind, id: number): string
	return `{player.UserId} {kind} {id}`
end

function Module.addReport(run: Run, player: Player, report: SeasonReport.Report)
	local id = if IS_ABOUT_TURN[report.Kind] then report.Id - run.TurnsBefore else report.Id
	run.Reports[keyOf(player, report.Kind, id)] = report
end

function Module.getReport(
	run: Run,
	player: Player,
	kind: SeasonReport.Kind,
	id: number
): SeasonReport.Report?
	return run.Reports[keyOf(player, kind, id)]
end

-- Waits for what a player's device has to say, for this many seconds at most.
function Module.waitForReportAsync(
	run: Run,
	player: Player,
	kind: SeasonReport.Kind,
	id: number,
	seconds: number
): SeasonReport.Report?
	local ends = os.clock() + seconds
	local report = Module.getReport(run, player, kind, id)
	while not report and os.clock() < ends and player.Parent do
		Module.step(run)
		report = Module.getReport(run, player, kind, id)
	end
	return report
end

return Module
