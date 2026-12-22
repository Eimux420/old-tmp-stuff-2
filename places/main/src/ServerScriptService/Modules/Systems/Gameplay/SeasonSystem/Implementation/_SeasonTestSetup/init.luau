--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const SeasonClientService = require("../SystemPackage/SeasonClientService")
const SeasonSharedService = require("../SystemPackage/SeasonSharedService")
const SeasonTest = require("./SeasonTest")
const Vide = require("@game/ReplicatedStorage/Packages/vide")
Vide.strict = RunService:IsStudio()

const isIceRight = require("@self/isIceRight")
const mountScreenAsync = require("@self/screen")

type Season = SeasonSharedService.Season
type Weather = SeasonSharedService.Weather

const Commands = SeasonTest.Commands

-- Seconds that a player hangs in the air at most until the map has come
const MOST_HOLD = 30
const GROUND_BELOW = 40

--[[
	The player's side of the season test: it shows the season while they are on
	the season map, and the buttons that turn it.
]]
local Module = {}

local isThere = Vide.source(false)
local season = Vide.source("Winter" :: Season)
local weather = Vide.source("Clear" :: Weather)
local hour = Vide.source(SeasonTest.Day)
local secondsLeft = Vide.source(nil :: number?)

local function send(command: string, args: string?)
	NetClientService:Fire("Dev", command, args)
end

-- A player who arrives before the map has come would fall through.
local function holdUntilGroundAsync()
	local character = Players.LocalPlayer.Character
	local root = character and character.PrimaryPart
	if not root then
		return
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character }
	root.Anchored = true
	local from = os.clock()
	while
		os.clock() - from < MOST_HOLD
		and not workspace:Raycast(root.Position, Vector3.new(0, -GROUND_BELOW, 0), params)
	do
		task.wait()
	end
	root.Anchored = false
end

local function onThereChanged()
	local isNowThere = Players.LocalPlayer:GetAttribute(SeasonTest.IsThere) == true
	isThere(isNowThere)
	SeasonClientService:SetOn(isNowThere)
	if isNowThere then
		task.spawn(holdUntilGroundAsync)
	end
end

local function readServer()
	season(SeasonSharedService:GetSeason())
	weather(SeasonSharedService:GetWeather())
	hour(SeasonSharedService:GetHour())
	local midnight = SeasonSharedService:GetMidnight()
	local left = if midnight then midnight - workspace:GetServerTimeNow() else 0
	secondsLeft(if left > 0 then left else nil)
end

function Module:Init()
	SeasonClientService:AddCheck("Ice", isIceRight)
end

function Module:Start()
	RunService.PreRender:Connect(function()
		if isThere() then
			readServer()
		end
	end)
	Players.LocalPlayer:GetAttributeChangedSignal(SeasonTest.IsThere):Connect(onThereChanged)
	onThereChanged()
	task.spawn(mountScreenAsync, {
		IsShown = isThere,
		Season = season,
		Weather = weather,
		IsNight = function()
			return hour() == SeasonTest.Night
		end,
		SecondsLeft = secondsLeft,
		OnTurn = function()
			send(Commands.Turn)
		end,
		OnNight = function(isNight: boolean)
			send(Commands.Hour, tostring(if isNight then SeasonTest.Night else SeasonTest.Day))
		end,
		OnWeather = function(wanted: Weather)
			send(Commands.Weather, wanted)
		end,
		OnLeave = function()
			send(Commands.Leave)
		end,
	})
end

return Module
