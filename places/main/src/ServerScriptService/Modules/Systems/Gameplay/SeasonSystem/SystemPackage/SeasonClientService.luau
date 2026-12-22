--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const ArrivedThings = require("./ArrivedThings")
const GroundCatalog = require("./GroundCatalog")
const SeasonFade = require("./SeasonFade")
const SeasonGround = require("./SeasonGround")
const SeasonSharedService = require("./SeasonSharedService")
const SeasonSky = require("./SeasonSky")
const SeasonWeather = require("./SeasonWeather")
const getDarkness = require("./getDarkness")

type Season = SeasonSharedService.Season
type Weather = SeasonSharedService.Weather

-- What this device had when its picture came back after a turn.
export type Shown = {
	Turn: number,
	-- Seconds that the picture came back after the fade should have ended
	Late: number,
	-- Whether each check was right, by its name
	Checks: { [string]: boolean },
}

type Fade = {
	Midnight: number,
	Turn: number,
	-- Seconds after midnight
	ReadyAt: number?,
	Checks: { [string]: boolean },
}

-- The attribute of a player that says where the turn has put them, as in
-- SeasonServerService
const SPOT = "SeasonSpot"
const SPOT_REACH = 12
const GROUND_BELOW = 20
-- Seconds. A picture that still isn't right comes back after this.
const MOST_LATE = 5
const CHECK_EVERY = 0.1
-- The card stays this long after the fade, and then goes this quickly.
const CARD_SECONDS = 2.5
const CARD_FADE = 0.8

const CARDS = {
	Winter = "Winter comes to Frostvik",
	Summer = "Summer comes to Frostvik",
}

--[[
	Shows the season on this player's device: the ground, the sky and the
	weather, and the fade that hides the turn. The picture comes back once the
	new season is really there.
]]
local Module = setmetatable({}, SeasonSharedService)

local isOn = false
local fade: Fade? = nil
local cardUntil = 0
local lastCheck = 0
const checks: { [string]: (season: Season) -> boolean } = {}
const listeners: { (shown: Shown) -> () } = {}

--[[
	Adds something of the map's own that has to be right before the picture
	comes back after a turn, such as the ice under the player.
]]
function Module:AddCheck(name: string, check: (season: Season) -> boolean)
	checks[name] = check
end

function Module:OnShown(listener: (shown: Shown) -> ())
	table.insert(listeners, listener)
end

-- Whether the screen is dark for a turn, or on its way there or back.
function Module:IsFading(): boolean
	return fade ~= nil
end

-- What each check says right now.
function Module:RunChecks(): { [string]: boolean }
	local season: Season = SeasonSharedService:GetSeason()
	local answers: { [string]: boolean } = {
		Ground = SeasonGround.isStyled(season),
		Things = ArrivedThings.areThingsRight(season),
		Trees = ArrivedThings.isFarRight(season),
		Sky = SeasonSky.isShowing(season),
	}
	for name, check in checks do
		answers[name] = check(season)
	end
	return answers
end

local function restyle()
	SeasonGround.restyle(SeasonSharedService:GetSeason())
end

-- Whether this player stands where the turn has put them, with ground under
-- them. Somebody who was in a seat can have moved themselves a moment later
-- than the server did.
local function isInPlace(): boolean
	local player = Players.LocalPlayer
	if player.GameplayPaused then
		return false
	end
	local spot = player:GetAttribute(SPOT)
	local character = player.Character
	local root = character and character.PrimaryPart
	if typeof(spot) ~= "Vector3" or not (character and root) then
		return true
	end
	local away = (root.Position - spot) * Vector3.new(1, 0, 1)
	if away.Magnitude > SPOT_REACH then
		character:PivotTo(root.CFrame.Rotation + spot + Vector3.new(0, 4, 0))
		return false
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character }
	return workspace:Raycast(root.Position, Vector3.new(0, -GROUND_BELOW, 0), params) ~= nil
end

local function isAllRight(answers: { [string]: boolean }): boolean
	for _, isRight in answers do
		if not isRight then
			return false
		end
	end
	return true
end

local function onTurned()
	restyle()
	SeasonWeather.clear()
	SeasonSky.set(
		SeasonSharedService:GetSeason(),
		SeasonSharedService:GetHour(),
		SeasonSharedService:GetWeather()
	)
end

local function startFade()
	local midnight, turn = Module:GetMidnight()
	if not (isOn and midnight) then
		return
	end
	local longest = Module.Fade + MOST_LATE
	if workspace:GetServerTimeNow() > midnight + longest then
		return
	end
	fade = { Midnight = midnight, Turn = turn, ReadyAt = nil, Checks = {} }
end

local function endFade(ended: Fade)
	fade = nil
	local readyAt = ended.ReadyAt or 0
	local shown: Shown = {
		Turn = ended.Turn,
		Late = math.max(readyAt - Module.FadeOut - Module.Dark, 0),
		Checks = ended.Checks,
	}
	for _, listener in listeners do
		task.spawn(listener, shown)
	end
end

-- Looks whether the new season is there, a few times a second.
local function checkReady(current: Fade, now: number)
	if current.ReadyAt or now - lastCheck < CHECK_EVERY and now > lastCheck then
		return
	end
	lastCheck = now
	local isOver = now > Module.Fade + MOST_LATE - Module.FadeIn
	if Module:GetTurn() < current.Turn and not isOver then
		return
	end
	local answers = Module:RunChecks()
	answers.Place = isInPlace()
	if isAllRight(answers) or isOver then
		current.Checks = answers
		current.ReadyAt = now
	end
end

local function stepFade()
	local current = fade
	local serverTime = workspace:GetServerTimeNow()
	local darkness = 0
	if current then
		local now = serverTime - current.Midnight
		if now >= Module.FadeOut then
			checkReady(current, now)
		end
		darkness = getDarkness(now, current.ReadyAt)
		if current.ReadyAt then
			cardUntil = serverTime + CARD_SECONDS
			if darkness <= 0 then
				endFade(current)
			end
		end
	end
	local cardSeen = math.clamp((cardUntil - serverTime) / CARD_FADE, 0, 1)
	SeasonFade.set(darkness, CARDS[SeasonSharedService:GetSeason()], cardSeen)
end

local function step(dt: number)
	if not isOn then
		return
	end
	stepFade()
	local season: Season = SeasonSharedService:GetSeason()
	local weather: Weather = SeasonSharedService:GetWeather()
	SeasonSky.step(season, SeasonSharedService:GetHour(), weather, dt)
	SeasonWeather.step(season, weather, dt)
end

--[[
	Switches the season's sky, weather and fade on or off for this player. The
	ground always follows the season.
]]
function Module:SetOn(shouldBeOn: boolean)
	if isOn == shouldBeOn then
		return
	end
	isOn = shouldBeOn
	if isOn then
		SeasonSky.turnOn(
			SeasonSharedService:GetSeason(),
			SeasonSharedService:GetHour(),
			SeasonSharedService:GetWeather()
		)
		SeasonWeather.turnOn()
		-- Somebody who arrives during a fade joins it.
		startFade()
	else
		fade = nil
		cardUntil = 0
		SeasonFade.set(0, "", 0)
		SeasonSky.turnOff()
		SeasonWeather.turnOff()
	end
end

function Module:Start()
	task.spawn(SeasonFade.mountAsync)
	restyle()
	Module:OnTurned(onTurned)
	Module:OnMidnightSet(startFade)
	for _, ground in GroundCatalog.List do
		Module:OnMudChanged(ground.Id, restyle)
	end
	RunService.PreRender:Connect(step)
end

return Module
