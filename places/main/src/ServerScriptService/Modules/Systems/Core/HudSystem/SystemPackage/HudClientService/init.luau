--!strict

const Players = game:GetService("Players")

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const GoalNote = require("@self/_GoalNote")
const Sounds = require("@self/_Sounds")
const Top = require("@self/_Top")
const WarningRules = require("./WarningRules")
const WarningView = require("@self/_WarningView")

const source = Vide.source

--[[
	The fixed places on the screen for what a player always needs: the bars, the
	goal, the money and one warning at a time. The systems that know these things
	fill them:

		HudClientService:Fill("Money", function()
			return create("TextLabel")({ ... })
		end)
		HudClientService:SetGoal("Buy a battery", "At Mirja's shop")
		HudClientService:Warn("storm", "Weather", "A storm is coming")
]]
local Module = {}

-- How often it looks whether a warning is over
const LOOKS_A_SECOND = 4

const goal = source(nil :: string?)
const goalMore = source(nil :: string?)
const reading = source(nil :: GoalNote.Reading?)
const state = source("Walking" :: StateRules.State)
const shown = source(nil :: WarningRules.Warning?)

local warnings: { WarningRules.Warning } = {}
-- Those that have made their sound
local heard: { [WarningRules.Warning]: boolean? } = setmetatable({}, { __mode = "k" }) :: any

local function refresh()
	local now = WarningRules.pick(warnings, os.clock())
	shown(now)
	-- One that waited behind a more important one sounds once it shows.
	if now and not heard[now] then
		heard[now] = true
		Sounds:Play(now.Kind)
	end
end

-- In Work mode the name of the place stands where the goal is.
local function goalNow(): string?
	return if state() == "Bolting" then nil else goal()
end

local function warningPlace(): WarningView.Place
	local now = state()
	return if now == "Sitting" then "InCar" elseif now == "Bolting" then "AtWork" else "OnFoot"
end

--[[
	Draws in a fixed place, which fits what build gives back: as wide as that
	place, and as high as Theme.Finger. What comes and goes there needs isShown, which
	says whether it is there now: on a small phone the goal takes its place meanwhile.
	Returns what takes it away again.
]]
function Module:Fill(place: Top.Place, build: () -> Instance, isShown: (() -> boolean)?): () -> ()
	const isTaken = Top.IsTaken[place]
	return Vide.mount(function()
		local content = build()
		-- Unmounting alone would leave it on the screen.
		Vide.cleanup(content)
		Vide.effect(function()
			isTaken(isShown == nil or isShown())
		end)
		Vide.cleanup(function()
			isTaken(false)
		end)
		return content
	end, Top.Places[place])
end

--[[
	Says in one short line what to do next, or nothing. more is a small line below it,
	such as where that is. It isn't there on a phone that has no room for it.
]]
function Module:SetGoal(words: string?, more: string?)
	Vide.batch(function()
		goal(words)
		goalMore(more)
	end)
end

--[[
	Says which note a tap on the goal opens.
]]
function Module:SetGoalNote(note: GoalNote.Reading)
	reading(note)
end

--[[
	Warns the player in big words, for so many seconds, or until EndWarning. A
	more important one that is there stays, and a second one with the same id
	takes the first one's place.
]]
function Module:Warn(id: string, kind: WarningRules.Kind, words: string, seconds: number?)
	local now = os.clock()
	local new: WarningRules.Warning = {
		Id = id,
		Kind = kind,
		Words = words,
		Ends = if seconds then now + seconds else nil,
	}
	warnings = WarningRules.add(warnings, new, now)
	refresh()
end

--[[
	Whether a warning is on the screen now. Something else in its place can hide as
	long as that. It is a Vide source, so what reads it follows it.
]]
function Module:HasWarning(): boolean
	return shown() ~= nil
end

--[[
	Whether this warning is the one on the screen now, and none that matters more
	stands in its place. It is a Vide source as well.
]]
function Module:IsShowing(id: string): boolean
	local now = shown()
	return now ~= nil and now.Id == id
end

--[[
	Takes a warning away again.
]]
function Module:EndWarning(id: string)
	warnings = WarningRules.without(warnings, id)
	refresh()
end

function Module:Init()
	-- Without a kind the server ends the warning.
	NetClientService:Listen(
		"Notify",
		function(id: string, kind: WarningRules.Kind?, words: string?, seconds: number?)
			if kind and words then
				self:Warn(id, kind, words, seconds)
			else
				self:EndWarning(id)
			end
		end
	)
	UseClientService.StateChanged:Connect(function(new: StateRules.State)
		state(new)
	end)
	SchedulerSharedService:Every("HudWarning", LOOKS_A_SECOND, function()
		refresh()
		-- In a car things come and go beside it, such as the handbrake once the engine
		-- runs. On foot it would hop at every thing that the player looks at.
		if state() == "Sitting" then
			WarningView:LookAround()
		end
	end)
end

function Module:Start()
	Sounds:SetUp()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	Top:Mount(playerGui, { Words = goalNow, More = goalMore, Reading = reading })
	WarningView:Mount(playerGui, shown, warningPlace)
end

return Module
