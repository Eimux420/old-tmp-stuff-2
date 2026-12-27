--!strict

const Lighting = game:GetService("Lighting")

const SeasonLook = require("./SeasonLook")
const SeasonSharedService = require("./SeasonSharedService")

type Season = SeasonSharedService.Season
type Weather = SeasonSharedService.Weather

-- What Lighting's properties are set to while the season has the sky
const OWN_PROPERTIES = {
	"Ambient",
	"Brightness",
	"ClockTime",
	"ColorShift_Top",
	"ColorShift_Bottom",
	"EnvironmentDiffuseScale",
	"EnvironmentSpecularScale",
	"ExposureCompensation",
	"FogEnd",
	"GeographicLatitude",
	"OutdoorAmbient",
	"ShadowSoftness",
}
-- The sky that Roblox puts into a new place. A place without a Sky of its own
-- gets an older one, with a sun twice as big.
const SKY = {
	SkyboxBk = "rbxassetid://6444884337",
	SkyboxDn = "rbxassetid://6444884785",
	SkyboxFt = "rbxassetid://6444884337",
	SkyboxLf = "rbxassetid://6444884337",
	SkyboxRt = "rbxassetid://6444884337",
	SkyboxUp = "rbxassetid://6412503613",
	SunTextureId = "rbxassetid://6196665106",
	MoonTextureId = "rbxassetid://6444320592",
	SunAngularSize = 11,
	-- As big as the sun, it filled the gap between two trees.
	MoonAngularSize = 6,
}
const STARS = 3000
-- How quickly a new hour or weather comes, a second. A turn of the year sets
-- it at once, behind the fade.
const BLEND_RATE = 1.2
const HOURS = 24

type State = {
	Sky: Sky,
	Air: Atmosphere,
	Clouds: Clouds,
	Colours: ColorCorrectionEffect,
	Bloom: BloomEffect,
	-- Taken out of the way while the season has the sky
	Hidden: { [Instance]: Instance },
	Before: { [string]: any },
	Look: SeasonLook.Look,
	Season: Season,
	Hour: number,
}

--[[
	Draws a season's sky, light and air on this player's device. While it is
	off, the place has its own.
]]
local Module = {}

local state: State? = nil

local function new(className: string, parent: Instance): any
	local thing = Instance.new(className)
	thing.Name = "Season" .. className
	thing.Parent = parent
	return thing
end

-- How this device should show an hour now, wherever its camera is.
local function getWanted(season: Season, hour: number, weather: Weather): SeasonLook.Look
	local camera = workspace.CurrentCamera
	local light = if camera then SeasonSharedService:GetRoomLight(camera.CFrame.Position) else nil
	return SeasonLook.getLook(season, hour, weather, light)
end

local function draw(season: Season, current: State)
	local look = current.Look
	Lighting.ClockTime, Lighting.GeographicLatitude =
		SeasonLook.getClockAndLatitude(SeasonLook.getSunDirection(season, current.Hour))
	Lighting.Ambient = look.Ambient
	Lighting.OutdoorAmbient = look.Outdoors
	Lighting.Brightness = look.Brightness
	Lighting.ExposureCompensation = look.Exposure
	Lighting.ColorShift_Top = look.SunTint
	current.Sky.StarCount = if SeasonLook.hasStars(season, current.Hour) then STARS else 0
	current.Sky.CelestialBodiesShown = SeasonLook.showsSun(look)
	current.Air.Density = look.AirDensity
	current.Air.Color = look.AirColour
	current.Air.Decay = look.AirDecay
	current.Air.Haze = look.AirHaze
	current.Air.Glare = look.AirGlare
	current.Clouds.Cover = look.CloudCover
	current.Clouds.Density = look.CloudDensity
	current.Clouds.Color = look.CloudColour
	current.Colours.TintColor = look.Tint
	current.Colours.Saturation = look.Saturation
end

local function hide(thing: Instance, current: { [Instance]: Instance })
	if thing.Parent then
		current[thing] = thing.Parent
		thing.Parent = nil
	end
end

-- Whether this device shows the sky of a season.
function Module.isShowing(season: Season): boolean
	return state ~= nil and state.Season == season
end

function Module.turnOn(season: Season, hour: number, weather: Weather)
	if state then
		return
	end
	local hidden: { [Instance]: Instance } = {}
	for _, thing in Lighting:GetChildren() do
		if thing:IsA("Sky") or thing:IsA("Atmosphere") or thing:IsA("PostEffect") then
			hide(thing, hidden)
		end
	end
	for _, thing in workspace.Terrain:GetChildren() do
		if thing:IsA("Clouds") then
			hide(thing, hidden)
		end
	end
	local before: { [string]: any } = {}
	for _, name in OWN_PROPERTIES do
		before[name] = (Lighting :: any)[name]
	end

	local sky = new("Sky", Lighting)
	for name, value in SKY :: { [string]: any } do
		sky[name] = value
	end

	local current: State = {
		Sky = sky,
		Air = new("Atmosphere", Lighting),
		Clouds = new("Clouds", workspace.Terrain),
		Colours = new("ColorCorrectionEffect", Lighting),
		Bloom = new("BloomEffect", Lighting),
		Hidden = hidden,
		Before = before,
		Look = getWanted(season, hour, weather),
		Season = season,
		Hour = hour,
	}
	current.Bloom.Intensity = 0.25
	current.Bloom.Size = 20
	current.Bloom.Threshold = 1.6
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.6
	Lighting.ColorShift_Bottom = Color3.new()
	Lighting.ShadowSoftness = 0.3
	Lighting.FogEnd = 100000
	state = current
	draw(season, current)
end

function Module.turnOff()
	local current = state
	if not current then
		return
	end
	state = nil
	current.Sky:Destroy()
	current.Air:Destroy()
	current.Clouds:Destroy()
	current.Colours:Destroy()
	current.Bloom:Destroy()
	for thing, home in current.Hidden do
		thing.Parent = home
	end
	for name, value in current.Before do
		(Lighting :: any)[name] = value
	end
end

-- Shows a season right now, without a blend.
function Module.set(season: Season, hour: number, weather: Weather)
	local current = state
	if current then
		current.Season = season
		current.Hour = hour
		current.Look = getWanted(season, hour, weather)
		draw(season, current)
	end
end

-- Moves the sky on towards an hour and a weather. Call it every frame.
function Module.step(season: Season, hour: number, weather: Weather, dt: number)
	local current = state
	if not current then
		return
	end
	local part = 1 - math.exp(-BLEND_RATE * dt)
	-- The shorter way round the clock
	local ahead = (hour - current.Hour + HOURS / 2) % HOURS - HOURS / 2
	current.Hour = (current.Hour + ahead * part) % HOURS
	local wanted = getWanted(season, current.Hour, weather)
	current.Look = SeasonLook.blend(current.Look, wanted, part)
	draw(season, current)
end

return Module
