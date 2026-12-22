--!strict

const Players = game:GetService("Players")

const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const SeasonMap = require("@self/_SeasonMap")
const SeasonServerService = require("../SystemPackage/SeasonServerService")
const SeasonTest = require("./SeasonTest")
const SeasonTestMap = require("./SeasonTestMap")
const Shapes = require("@self/_Shapes")

const BOARD = CFrame.lookAt(Vector3.new(-47.5, 0, -55.5), Vector3.zero)
const START = CFrame.new(0, 4, 0)
-- By the ramp, with a view over the lake
const ARRIVAL = Vector2.new(56, 0)
-- Seconds from the button until the fade starts
const BUTTON_LEAD = 3
-- Seconds that the first weather after a turn lasts
const FIRST_WEATHER = 40
const STREAM_SECONDS = 10
const CARS = 2

--[[
	The Phase 0 season test (docs/specs/season-test.md): a board near the start
	that builds the map and takes players there, and what their buttons do.
]]
local Module = {}

local isBuilt = false
local isBuilding = false

local function setBoard(prompt: ProximityPrompt, text: string)
	prompt.ObjectText = text
end

local function getArrival(): CFrame
	local ground = SeasonTestMap.toWorld(ARRIVAL, SeasonTestMap.getHeight(ARRIVAL))
	return CFrame.lookAlong(ground + Vector3.new(0, 4, 0), -Vector3.xAxis)
end

local function moveAsync(player: Player, place: CFrame, isThere: boolean)
	if workspace.StreamingEnabled then
		player:RequestStreamAroundAsync(place.Position, STREAM_SECONDS)
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character and humanoid then
		humanoid.Sit = false
		player:SetAttribute(SeasonTest.IsThere, if isThere then true else nil)
		character:PivotTo(place)
	end
end

local function bringAsync(player: Player, prompt: ProximityPrompt)
	if isBuilding then
		return
	end
	if not isBuilt then
		isBuilding = true
		setBoard(prompt, "Building the map...")
		local numbers = SeasonMap.buildAsync()
		SeasonMap.addCars(CARS)
		print(
			`[Season test] the map took {math.round(numbers.Seconds * 10) / 10} s:`
				.. ` {numbers.Parts} parts, {numbers.Trees} trees in each season`
		)
		setBoard(prompt, "Season test")
		isBuilt = true
		isBuilding = false
	end
	moveAsync(player, getArrival(), true)
end

local function buildBoard()
	local folder = Shapes.folder(workspace, "SeasonTestBoard")
	local board = Shapes.sign(folder, "SEASON TEST\nwinter and summer", BOARD, Vector2.new(20, 7))
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Go to the lake"
	prompt.ObjectText = "Season test"
	prompt.MaxActivationDistance = 18
	prompt.RequiresLineOfSight = false
	prompt.Parent = board
	prompt.Triggered:Connect(function(player: Player)
		bringAsync(player, prompt)
	end)
end

local function onCommand(player: Player, command: string, args: string?)
	if not player:GetAttribute(SeasonTest.IsThere) then
		return
	end
	if command == SeasonTest.Commands.Leave then
		moveAsync(player, START, false)
		return
	end
	if not SeasonTest.isTester(player) then
		return
	end
	if command == SeasonTest.Commands.Turn then
		SeasonServerService:TurnYear(BUTTON_LEAD)
	elseif command == SeasonTest.Commands.Hour then
		SeasonServerService:SetHour(math.clamp(tonumber(args) or SeasonTest.Day, 0, 24))
	elseif command == SeasonTest.Commands.Weather then
		SeasonServerService:SetWeather(if args == "Wet" then "Wet" else "Clear")
	end
end

local function clearUpLater()
	local turn = SeasonServerService:GetTurn()
	task.delay(FIRST_WEATHER, function()
		if SeasonServerService:GetTurn() == turn then
			SeasonServerService:SetWeather("Clear")
		end
	end)
end

function Module:Init()
	NetServerService:On("Dev", function(player: Player, ...: any)
		onCommand(player, ...)
	end)
end

function Module:Start()
	buildBoard()
	SeasonServerService:OnTurned(clearUpLater)
	-- Somebody who comes back to life is at the start again.
	local function watch(player: Player)
		player.CharacterAdded:Connect(function()
			player:SetAttribute(SeasonTest.IsThere, nil)
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end

return Module
