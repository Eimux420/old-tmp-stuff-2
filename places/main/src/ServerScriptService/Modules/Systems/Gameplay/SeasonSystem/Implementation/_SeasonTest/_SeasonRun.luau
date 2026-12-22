--!strict

const LogService = game:GetService("LogService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const StudioTestService = game:GetService("StudioTestService")

const ArrivedThings = require("../../SystemPackage/ArrivedThings")
const GroundRides = require("./_GroundRides")
const LakeParty = require("./_LakeParty")
const Robots = require("./_Robots")
const Rowboat = require("./_Rowboat")
const RunState = require("./_RunState")
const SeasonReport = require("../SeasonReport")
const SeasonServerService = require("../../SystemPackage/SeasonServerService")
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTest = require("../SeasonTest")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const Walkers = require("./_Walkers")
const movePlayerAsync = require("./_movePlayerAsync")

type Run = RunState.Run
type Season = SeasonSharedService.Season

export type Rig = {
	Cars: { Model },
	Boat: Rowboat.Rowboat,
	-- Where players stand between two turns
	Arrival: CFrame,
}

const TURNS = 6
-- Players and robots together
const PEOPLE = 8
const TITLES = {
	"Everybody sees the new season",
	"Everybody from the lake is safe",
	"Somebody who joins sees it too",
	"The wheels feel the right ground",
	"Nothing is left over, no red errors",
}
-- The turn whose fade starts as a new player arrives, and the one after which
-- another does
const JOIN_WITH = 3
const JOIN_AFTER = 4
-- The turns between which the memory may grow by a twentieth
const MEMORY_TURNS = { 2, 6 }
-- Frames a second. A picture that was slower before a fade can't come back to
-- them after it. Studio draws about 10 while its window is in the background.
const SMOOTH = 30

-- Seconds
const SETTLE = 5
-- The real game says at midnight. Here the fade comes this long after everybody
-- is in place, so the shore can load for those far out.
const WARNING = 12
const WATCH = 10
const MOST_LATE = 5
const REPORT = 6
const LEAVING = 20
const JOINING = 60

--[[
	Runs the whole season test (file 06, section 13.4): six turns of the year,
	with people on the lake before each, and the pass list after it.
]]
local Module = {}

local current: Run? = nil

function Module.isRunning(): boolean
	return current ~= nil
end

-- Takes in what a player's device says.
function Module.onReport(player: Player, report: SeasonReport.Report)
	local run = current
	if not run then
		return
	elseif report.Kind == "Error" then
		run.List:Check(5, false, `an error at {player.DisplayName}: {report.Text}`)
	end
	RunState.addReport(run, player, report)
end

local function bringPlayersAsync(rig: Rig)
	for _, player in Players:GetPlayers() do
		if not player:GetAttribute(SeasonTest.IsThere) then
			movePlayerAsync(player, rig.Arrival, true)
		end
	end
end

local function gatherPlayersAsync(rig: Rig)
	for index, player in Players:GetPlayers() do
		task.spawn(movePlayerAsync, player, rig.Arrival * CFrame.new(5 * (index - 1), 0, 0), true)
	end
end

-- Line 1, and what the devices know about lines 2 and 5.
local function checkScreensAsync(run: Run, players: { Player })
	local turn = run.Turn
	for _, player in players do
		if not player.Parent then
			continue
		end
		local report = RunState.waitForReportAsync(run, player, "Shown", turn, REPORT)
		local name = `turn {turn}, {player.DisplayName}`
		if report then
			run.List:Check(1, report.Text == "", `{name}: still wrong was {report.Text}`)
			run.List:Check(
				2,
				report.First <= MOST_LATE,
				`{name}: the picture came {report.First} s late`
			)
			run.List:Check(
				5,
				report.Second == 0,
				`{name}: {report.Second} things of the other season were left`
			)
		else
			run.List:Check(1, false, `{name}: the device did not say what it shows`)
		end
	end
	local left = ArrivedThings.countLeft(SeasonServerService:GetSeason())
	run.List:Check(5, left == 0, `turn {turn}: the server still had {left} things on the map`)
end

local function checkNewcomerAsync(run: Run, newcomer: Player?)
	if not newcomer then
		run.List:Check(3, false, `turn {run.Turn}: no new player came`)
		return
	end
	local report = RunState.waitForReportAsync(run, newcomer, "Arrived", run.Turn, JOINING)
	local wrong = if report then report.Text else "everything, because the device said nothing"
	run.List:Check(3, wrong == "", `turn {run.Turn}, the new player: wrong was {wrong}`)
end

local function canSwapPlayers(): boolean
	return RunService:IsStudio() and #Players:GetPlayers() > 1
end

-- Lets one player leave, brings a new one and answers with them. Calls
-- onArrival the moment they are there.
local function swapPlayersAsync(run: Run, onArrival: () -> ()): Player?
	local players = Players:GetPlayers()
	local leaver = players[#players]
	leaver:SetAttribute(SeasonTest.LeaveGame, true)
	local ends = os.clock() + LEAVING
	while leaver.Parent and os.clock() < ends do
		RunState.step(run)
	end

	local newcomer: Player? = nil
	local arriving = Players.PlayerAdded:Once(function(player: Player)
		newcomer = player
		-- Its screen shows the season from its first moment on.
		player:SetAttribute(SeasonTest.IsThere, true)
		onArrival()
	end)
	local isAsked, problem = pcall(function()
		StudioTestService:AddPlayers(1)
	end)
	if not isAsked then
		run.List:Check(3, false, `Studio brings no new player: {problem}`)
	end
	ends = os.clock() + (if isAsked then JOINING else 0)
	while not newcomer and os.clock() < ends do
		RunState.step(run)
	end
	arriving:Disconnect()
	return newcomer
end

local function toText(number: number): string
	return string.format("%.2f", number)
end

-- What lines 7 and 8 ask of a phone, read on whatever this runs on.
local function noteExtras(run: Run)
	local longest, smooth, slow = 0, 0, 0
	local more: { string } = {}
	for _, player in Players:GetPlayers() do
		for turn = 1, run.Turn do
			local frames = RunState.getReport(run, player, "Frames", turn)
			if frames then
				longest = math.max(longest, frames.First)
				if (tonumber(frames.Text) or SMOOTH) < SMOOTH then
					slow += 1
				else
					smooth = math.max(smooth, frames.Second)
				end
			end
		end
		local first = RunState.getReport(run, player, "Memory", MEMORY_TURNS[1])
		local last = RunState.getReport(run, player, "Memory", MEMORY_TURNS[2])
		if first and last then
			local percent = 100 * (last.First / first.First - 1)
			table.insert(
				more,
				`Memory {math.round(first.First)} MB after turn {MEMORY_TURNS[1]},`
					.. ` {string.format("%+.1f", percent)}% after turn {MEMORY_TURNS[2]}`
			)
		end
	end
	if slow > 0 then
		table.insert(more, `Below {SMOOTH} fps before the fade already: {slow} times`)
	end
	run.Extras = {
		`Longest frame {toText(longest)} s, {SMOOTH} fps again after {toText(smooth)} s`,
		table.unpack(more),
	}
end

local function printTurn(run: Run, season: Season)
	local timings = SeasonServerService:GetTimings()
	print(
		`[Season test] turn {run.Turn}, {season}: the server took {toText(timings.People)} ms for`
			.. ` people and cars, {toText(timings.Things)} ms for things and`
			.. ` {toText(timings.Ground)} ms for the ground`
	)
	for _, player in Players:GetPlayers() do
		local shown = RunState.getReport(run, player, "Shown", run.Turn)
		local frames = RunState.getReport(run, player, "Frames", run.Turn)
		local memory = RunState.getReport(run, player, "Memory", run.Turn)
		if shown and frames then
			print(
				`[Season test]   {player.DisplayName}: {toText(shown.First)} s late,`
					.. ` {frames.Text} fps before the fade,`
					.. ` longest frame {toText(frames.First)} s, 30 fps after`
					.. ` {toText(frames.Second)} s,`
					.. ` {if memory then math.round(memory.First) else "?"} MB`
			)
		end
	end
end

local function waitForFade(run: Run)
	local midnight = SeasonServerService:GetMidnight() or 0
	while workspace:GetServerTimeNow() < midnight do
		RunState.step(run)
	end
end

local function waitForTurn(run: Run)
	while SeasonServerService:IsTurning() do
		RunState.step(run)
	end
end

local function turnAsync(run: Run, rig: Rig)
	local season: Season = SeasonServerService:GetSeason()
	local new: Season = SeasonSharedService.other(season)
	RunState.say(
		run,
		if season == "Winter" then "People go onto the ice" else "People go into the water"
	)
	bringPlayersAsync(rig)
	local party = LakeParty.placeAsync(run, SeasonServerService:GetPeople(), rig.Cars[1], rig.Boat)
	RunState.pause(run, SETTLE)
	local driver = LakeParty.getDriver(party)
	if driver then
		GroundRides.rideOnIceAsync(run, driver, rig.Cars[1])
	end

	local players = Players:GetPlayers()
	local newcomer: Player? = nil
	local hasNewcomer = run.Turn == JOIN_WITH and canSwapPlayers()
	RunState.say(run, `{new} comes`)
	if hasNewcomer then
		newcomer = swapPlayersAsync(run, function()
			SeasonServerService:TurnYear(0)
		end)
	end
	if not newcomer then
		SeasonServerService:TurnYear(WARNING)
	end
	waitForFade(run)
	LakeParty.checkOnLake(run, party)
	Walkers.stop()
	rig.Boat.RowsAlone = false
	waitForTurn(run)

	RunState.say(run, "Is everybody from the lake safe?")
	LakeParty.watchAsync(run, party, WATCH)
	checkScreensAsync(run, players)
	if hasNewcomer then
		checkNewcomerAsync(run, newcomer)
	end
	gatherPlayersAsync(rig)
	RunState.pause(run, SeasonTest.MemoryAfter - WATCH + 1)

	RunState.say(run, "The car feels every kind of ground")
	local drivers = Players:GetPlayers()
	GroundRides.rideAllAsync(run, drivers[(run.Turn - 1) % #drivers + 1], rig.Cars[1])
	if run.Turn == JOIN_AFTER and canSwapPlayers() then
		RunState.say(run, "A new player comes")
		checkNewcomerAsync(run, swapPlayersAsync(run, function() end))
	end
	printTurn(run, new)
	noteExtras(run)
end

local function playAsync(run: Run, rig: Rig)
	RunState.say(run, "Everybody comes to the lake")
	if not canSwapPlayers() then
		run.List:Skip(3, "Needs a test with 2 or more players")
	end
	Robots.setCount(math.max(PEOPLE - #Players:GetPlayers(), 0), rig.Arrival)
	waitForTurn(run)
	if SeasonServerService:GetSeason() == "Summer" then
		SeasonServerService:TurnYear(0)
		waitForTurn(run)
	end
	SeasonServerService:SetHour(SeasonTest.Day)
	run.TurnsBefore = SeasonServerService:GetTurn()
	for turn = 1, run.Turns do
		run.Turn = turn
		turnAsync(run, rig)
	end
end

local function clearUp(rig: Rig)
	VehicleServerService:LetGoOfCars()
	Walkers.stop()
	rig.Boat.RowsAlone = false
	Robots.setCount(0, rig.Arrival)
end

local function finish(run: Run, isDone: boolean, problem: unknown)
	run.IsRunning = false
	if isDone then
		run.List:Finish()
	elseif problem ~= RunState.Stopped then
		warn(`[Season test] the run broke: {problem}`)
	end
	for _, line in run.List:GetProblems() do
		print(`[Season test] {line}`)
	end
	for index, line in run.List:GetLines() do
		print(`[Season test] line {index} is {line.State}: {line.Title}. {line.Text}`)
	end
	for _, extra in run.Extras do
		print(`[Season test] {extra}`)
	end
	RunState.say(run, if isDone then "Done" else "Stopped")
end

-- Starts the test, or stops the one that runs.
function Module.toggle(rig: Rig)
	local running = current
	if running then
		running.IsStopping = true
		return
	end
	local run = RunState.new(TITLES, TURNS)
	current = run
	task.spawn(function()
		local errors = LogService.MessageOut:Connect(function(message, kind)
			if kind == Enum.MessageType.MessageError then
				run.List:Check(5, false, `an error on the server: {message}`)
			end
		end)
		local isDone, problem = pcall(function(): string?
			playAsync(run, rig)
			return nil
		end)
		errors:Disconnect()
		clearUp(rig)
		current = nil
		finish(run, isDone, problem)
	end)
end

return Module
