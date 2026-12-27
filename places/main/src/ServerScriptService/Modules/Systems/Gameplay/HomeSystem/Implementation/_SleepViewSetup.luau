--!strict

const Players = game:GetService("Players")

const ClockRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockRules"
)
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const SleepSigns = require("./SleepSigns")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source, spring = Vide.create, Vide.source, Vide.spring

--[[
	What a sleeper sees and how they lie: flat on their back, and once the night goes by
	the screen is dark, and the clock on it runs on to the morning.
]]
local Module = {}

-- Seconds until the screen is dark or clear again, and that the clock runs
const FADE, RUN = 1, 1
const NIGHT = Color3.fromRGB(12, 14, 20)
const IN_THE_HEAD = 0.5

-- The moment that the clock on the dark screen runs to
const moment = source(0)
const isAsleep = source(false)

local function clockWords(at: number): string
	local now = ClockRules.read(at)
	return string.format("%02d:%02d, %s", now.Hour, now.Minute, now.Weekday)
end

local function buildScreen(): Instance
	local dark = spring(function()
		return if isAsleep() then 1 else 0
	end, FADE)
	local shown, set = spring(moment, RUN)
	Vide.effect(function()
		if isAsleep() then
			-- It begins where the clock is when they fall asleep.
			local now = ClockSharedService:GetMoment()
			moment(now)
			set({ position = now })
		end
	end)
	return create("ScreenGui")({
		Name = "Sleep",
		ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false,
		-- Over everything
		DisplayOrder = 100,
		Enabled = function()
			return dark() > 0.01
		end,
		create("TextLabel")({
			Name = "Night",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = NIGHT,
			BackgroundTransparency = function()
				return 1 - dark()
			end,
			Font = Theme.Marker,
			Text = function()
				return clockWords(shown())
			end,
			TextColor3 = Theme.Chalk,
			TextTransparency = function()
				return 1 - dark()
			end,
			TextSize = 48,
		}),
	} :: any)
end

-- A seat bends the knees. The way a body stands, played over that, makes it lie flat.
-- Everybody sees it, because a player's own device moves their body for all.
local function lieFlat(character: Model): AnimationTrack?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	local animate = character:FindFirstChild("Animate")
	local idle = if animate then animate:FindFirstChild("idle") else nil
	local standing = if idle then idle:FindFirstChildOfClass("Animation") else nil
	if animator == nil or standing == nil then
		return nil
	end
	local track = animator:LoadAnimation(standing)
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = true
	track:Play()
	return track
end

-- Lays somebody down and shows what their own eyes see: from behind, the wall would be
-- in the way. Answers what ends both.
local function lieDown(player: Player, character: Model): () -> ()
	local track = lieFlat(character)
	local mode, nearest = player.CameraMode, player.CameraMinZoomDistance
	player.CameraMinZoomDistance = IN_THE_HEAD
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	return function()
		player.CameraMode = mode
		player.CameraMinZoomDistance = nearest
		if track then
			track:Stop()
			track:Destroy()
		end
	end
end

function Module:Start()
	local player = Players.LocalPlayer
	Vide.mount(buildScreen, player:WaitForChild("PlayerGui"))
	player:GetAttributeChangedSignal(SleepSigns.Asleep):Connect(function()
		isAsleep(player:GetAttribute(SleepSigns.Asleep) == true)
	end)
	workspace:GetAttributeChangedSignal(ClockSharedService.ZeroAttribute):Connect(function()
		moment(ClockSharedService:GetMoment())
	end)

	local getUp: (() -> ())? = nil
	player:GetAttributeChangedSignal(SleepSigns.InBed):Connect(function()
		if getUp then
			getUp()
			getUp = nil
		end
		local character = player.Character
		if character and player:GetAttribute(SleepSigns.InBed) then
			getUp = lieDown(player, character)
		end
	end)
end

return Module
