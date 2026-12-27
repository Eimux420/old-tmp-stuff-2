--!strict

const Players = game:GetService("Players")

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const Robots = require("@self/_Robots")
const Rowboat = require("@self/_Rowboat")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SeasonMap = require("@self/_SeasonMap")
const SeasonReport = require("./SeasonReport")
const SeasonRun = require("@self/_SeasonRun")
const SeasonServerService = require("../SystemPackage/SeasonServerService")
const SeasonTest = require("./SeasonTest")
const SeasonTestMap = require("./SeasonTestMap")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const Walkers = require("@self/_Walkers")
const movePlayerAsync = require("@self/_movePlayerAsync")
const watchVisit = require("@self/_watchVisit")

const BOARD = CFrame.lookAt(Vector3.new(-47.5, 0, -55.5), Vector3.zero)
const START = CFrame.new(0, 4, 0)
-- By the ramp, with a view over the lake
const ARRIVAL = Vector2.new(56, 0)
-- Seconds from the button until the fade starts
const BUTTON_LEAD = 3
-- Seconds that the first weather after a turn lasts
const FIRST_WEATHER = 40
const CARS = 2

--[[
	The Phase 0 season test (docs/specs/season-test.md): a board on the old
	test grounds that builds the map and takes players there, what their buttons do, and the
	whole test with its pass list (_SeasonRun).
]]
local Module = {}

local rig: SeasonRun.Rig? = nil
local isBuilding = false

local function getArrival(): CFrame
	local ground = SeasonTestMap.toWorld(ARRIVAL, SeasonTestMap.getHeight(ARRIVAL))
	return CFrame.lookAlong(ground + Vector3.new(0, 4, 0), -Vector3.xAxis)
end

local function buildAsync(): SeasonRun.Rig
	local numbers = SeasonMap.buildAsync()
	local cars = SeasonMap.addCars(CARS)
	local boat = Rowboat.build(workspace)
	Rowboat.place(boat, SeasonServerService:GetSeason())
	SeasonServerService:OnLandChange(function(season)
		Rowboat.place(boat, season)
	end)
	print(
		`[Season test] the map took {math.round(numbers.Seconds * 10) / 10} s:`
			.. ` {numbers.Parts} parts, {numbers.Trees} trees in each season`
	)
	return { Cars = cars, Boat = boat, Arrival = getArrival() }
end

local function bringAsync(player: Player, prompt: ProximityPrompt)
	-- The map is thousands of parts that stay until the server closes, so a
	-- visitor can't have them built.
	if isBuilding or (not rig and not DevToolsServerService:IsDeveloper(player)) then
		return
	end
	if not rig then
		isBuilding = true
		prompt.ObjectText = "Building the map..."
		local isBuilt, result = pcall(buildAsync)
		if isBuilt then
			rig = result
		else
			warn(`[Season test] the map could not be built: {result}`)
		end
		prompt.ObjectText = "Season test"
		isBuilding = false
		if not isBuilt then
			return
		end
	end
	movePlayerAsync(player, getArrival(), true)
end

local function buildBoard()
	local folder = Shapes.folder(workspace, "SeasonTestBoard")
	local board = Shapes.sign(folder, "SEASON TEST\nwinter and summer", BOARD, Vector2.new(20, 7))
	-- At the height of the eyes: a prompt only shows while its place is on the
	-- screen.
	local eyes = Instance.new("Attachment")
	eyes.Position = Vector3.new(0, -board.Size.Y / 2, 0)
	eyes.Parent = board
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Go to the lake"
	prompt.ObjectText = "Season test"
	prompt.MaxActivationDistance = 18
	prompt.RequiresLineOfSight = false
	prompt.Parent = eyes
	prompt.Triggered:Connect(function(player: Player)
		bringAsync(player, prompt)
	end)
end

-- The buttons that change the map for everybody. While the whole test runs,
-- only its own button works.
local function onButton(command: string, args: string?)
	if command == SeasonTest.Commands.Run then
		if rig then
			SeasonRun.toggle(rig)
		end
	elseif SeasonRun.isRunning() then
		return
	elseif command == SeasonTest.Commands.Turn then
		SeasonServerService:TurnYear(BUTTON_LEAD)
	elseif command == SeasonTest.Commands.Hour then
		local hour = tonumber(args)
		-- Not a number fails both comparisons.
		if hour and hour >= 0 and hour <= 24 then
			SeasonServerService:SetHour(hour)
		end
	elseif command == SeasonTest.Commands.Weather then
		SeasonServerService:SetWeather(if args == "Wet" then "Wet" else "Clear")
	end
end

local function isAnybodyThere(): boolean
	for _, player in Players:GetPlayers() do
		if player:GetAttribute(SeasonTest.IsThere) then
			return true
		end
	end
	return false
end

local function isDeveloperHere(): boolean
	for _, player in Players:GetPlayers() do
		if DevToolsServerService:IsDeveloper(player) then
			return true
		end
	end
	return false
end

-- Outside the test the sky follows the clock, and in winter it always snows.
local function giveBackTheSky()
	SeasonServerService:SetHour(nil)
	if SeasonServerService:GetSeason() == "Winter" then
		SeasonServerService:SetWeather("Wet")
	else
		SeasonServerService:TurnYear(0)
	end
end

-- Players also leave the map without the button: they come back to life at the
-- start, or the test panel takes them somewhere else.
local function noteWhoLeft()
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character.PrimaryPart
		if
			root
			and player:GetAttribute(SeasonTest.IsThere)
			and not SeasonTestMap.isOnMap(root.Position)
		then
			player:SetAttribute(SeasonTest.IsThere, nil)
		end
	end
end

local function onCommand(player: Player, command: string, args: string?)
	if not player:GetAttribute(SeasonTest.IsThere) then
		return
	elseif command == SeasonTest.Commands.Report then
		local report = SeasonReport.read(args or "")
		if report then
			SeasonRun.onReport(player, report)
		end
	elseif command == SeasonTest.Commands.Leave then
		if not SeasonRun.isRunning() then
			movePlayerAsync(player, START, false)
		end
	elseif DevToolsServerService:IsDeveloper(player) then
		onButton(command, args)
	end
end

local function clearUpLater()
	local turn = SeasonServerService:GetTurn()
	task.delay(FIRST_WEATHER, function()
		if SeasonServerService:GetTurn() == turn and isAnybodyThere() then
			SeasonServerService:SetWeather("Clear")
		end
	end)
end

-- Somebody who comes back to life is in the village again. During the whole test
-- everybody goes to the lake instead, also those who just joined.
local function watch(player: Player)
	player.CharacterAdded:Connect(function(character: Model)
		if rig and SeasonRun.isRunning() then
			character:WaitForChild("HumanoidRootPart")
			movePlayerAsync(player, rig.Arrival, true)
		else
			player:SetAttribute(SeasonTest.IsThere, nil)
		end
	end)
end

function Module:Init()
	SeasonServerService:SetSeason("Winter")
	for _, command in SeasonTest.Commands :: { [string]: string } do
		DevToolsServerService:OnFromAnybody(command, function(player: Player, args: string?)
			onCommand(player, command, args)
		end)
	end
end

function Module:Start()
	buildBoard()
	Robots.start()
	Walkers.start()
	SeasonServerService:OnTurned(clearUpLater)
	local look = watchVisit({
		IsBusy = function(): boolean
			return SeasonRun.isRunning() or SeasonServerService:IsTurning()
		end,
		IsAnybodyThere = isAnybodyThere,
		GiveBack = giveBackTheSky,
	})
	SchedulerSharedService:Every("SeasonTestVisit", 1, function()
		if not SeasonRun.isRunning() then
			noteWhoLeft()
		elseif rig and not isDeveloperHere() then
			-- Nobody else may stop it, and it takes everybody to the lake.
			SeasonRun.toggle(rig)
		end
		look()
	end)
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end

return Module
