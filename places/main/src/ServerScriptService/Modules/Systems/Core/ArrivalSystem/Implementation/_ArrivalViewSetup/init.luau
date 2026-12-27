--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const ArrivalSigns = require("../SystemPackage/ArrivalSigns")
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const NewspaperAd = require("@self/NewspaperAd")
const RadioLine = require("../SystemPackage/RadioLine")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const TapeNote = require("@game/ServerScriptService/Modules/Shared/Look/TapeNote")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source, spring = Vide.create, Vide.source, Vide.spring

-- Above everything else of the game
const ON_TOP = 100
-- Roblox turns its camera behind a new body only if the body is there in time, and
-- often it isn't. It keeps the way the camera looks, so a few frames are enough.
const FRAMES = 5
const LONGEST_WAIT = 10
-- Seconds from the seat to the first look out, until the view has moved there
const SETTLE = 0.5
-- The newspaper ad can be read for so long at least, also when all is ready sooner.
const READ_SECONDS = 3
const RADIO_SECONDS = 9
const FADE_SECONDS = 0.8
-- How far down the words stand while the ad is over them
const WORDS_UNDER_AD = 0.88

--[[
	What a player sees as they arrive: nothing until they are there, and the first
	time the newspaper ad. Then the way that the server wants them to look, and in
	the van what its radio says.
]]
local Module = {}

const isDark = source(true)
const isFirst = source(true)
const radio = source(nil :: string?)

local function lookAsync(player: Player)
	local character = player.Character
	local root = character and character:WaitForChild("HumanoidRootPart", LONGEST_WAIT)
	local humanoid = character and character:WaitForChild("Humanoid", LONGEST_WAIT)
	local latest = os.clock() + LONGEST_WAIT
	while workspace.CurrentCamera.CameraSubject ~= humanoid and os.clock() < latest do
		RunService.PreRender:Wait()
	end
	local look = player:GetAttribute(ArrivalSigns.Look)
	if root == nil or typeof(look) ~= "Vector3" then
		return
	end
	for _ = 1, FRAMES do
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, look)
		RunService.PreRender:Wait()
	end
end

local arrivals = 0
local shownAt = 0
local hasArrived = false

local function arriveAsync(player: Player)
	arrivals += 1
	local arrival = arrivals
	local place = player:GetAttribute(ArrivalSigns.Place)
	radio(nil)
	if place == nil then
		isFirst(not hasArrived)
		isDark(true)
		return
	end
	local isInVan = place == "Driver" or place == "Passenger"
	if not isInVan then
		lookAsync(player)
	end
	task.wait(math.max(SETTLE, shownAt + READ_SECONDS - os.clock()))
	if arrivals ~= arrival then
		return
	end
	hasArrived = true
	isDark(false)
	if isInVan then
		radio(RadioLine.write(ClockSharedService:GetAir(), ClockSharedService:GetHour()))
		task.wait(RADIO_SECONDS)
		if arrivals == arrival then
			radio(nil)
		end
	end
end

local function darkScreen(): Instance
	local fading = spring(function()
		return if isDark() then 0 else 1
	end, FADE_SECONDS, 1)
	-- It goes dark at once, and gets light slowly.
	local function seeThrough(): number
		return if isDark() then 0 else math.clamp(fading(), 0, 1)
	end
	return create("Frame")({
		Name = "Dark",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = seeThrough,
		Visible = function()
			return seeThrough() < 0.99
		end,
		NewspaperAd.newspaperAd({ IsShown = isFirst, Down = seeThrough }),
		create("TextLabel")({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = function()
				return UDim2.fromScale(0.5, if isFirst() then WORDS_UNDER_AD else 0.5)
			end,
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Font = Theme.Marker,
			Text = "On the way to your farm...",
			TextColor3 = Theme.Chalk,
			TextSize = 24,
			TextTransparency = seeThrough,
		} :: any),
	} :: any)
end

local function radioLine(): Instance
	return TapeNote.tapeNote({
		Name = "Radio",
		-- The 10 keep it under the start helper's big words on the smallest phone.
		Down = UDim.new(0.3, 10),
		Text = function()
			return `Radio: "{radio() or ""}"`
		end,
		IsShown = function()
			-- A warning stands in the same place, and matters more.
			return radio() ~= nil and not HudClientService:HasWarning()
		end,
	})
end

function Module:Init()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	shownAt = os.clock()
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "Arrival",
			ScreenInsets = Enum.ScreenInsets.None,
			ResetOnSpawn = false,
			DisplayOrder = ON_TOP,
			darkScreen(),
		} :: any)
	end, playerGui)
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "RadioLine",
			ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
			ResetOnSpawn = false,
			create("UIScale")({ Scale = Screen.scale }),
			radioLine(),
		} :: any)
	end, playerGui)
	player:GetAttributeChangedSignal(ArrivalSigns.Place):Connect(function()
		arriveAsync(player)
	end)
	task.spawn(arriveAsync, player)
end

return Module
