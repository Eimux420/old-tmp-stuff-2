--!strict

const SeasonSharedService = require("./SeasonSharedService")

type Season = SeasonSharedService.Season
type Weather = SeasonSharedService.Weather

-- Roblox's own soft dot. Pulled long, it is a drop of rain.
const DOT = "rbxasset://textures/particles/smoke_main.dds"
-- The box above the camera that rain and snow fall out of
const BOX = Vector3.new(110, 1, 110)
const ABOVE = 34
-- Studs a second. The box moves ahead of a camera in a fast car.
const AHEAD_SECONDS = 0.35
const MOST_AHEAD = 40

--[[
	Rain in summer and snowfall in winter, around this player's camera.
]]
local Module = {}

type State = {
	Box: Part,
	Rain: ParticleEmitter,
	Snow: ParticleEmitter,
	LastPlace: Vector3,
}

local state: State? = nil

local function newRain(box: Part): ParticleEmitter
	local rain = Instance.new("ParticleEmitter")
	rain.Name = "Rain"
	rain.Texture = DOT
	rain.Color = ColorSequence.new(Color3.fromRGB(196, 212, 226))
	rain.Size = NumberSequence.new(0.5)
	rain.Squash = NumberSequence.new(3)
	rain.Transparency = NumberSequence.new(0.45)
	rain.LightInfluence = 1
	rain.EmissionDirection = Enum.NormalId.Bottom
	rain.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
	rain.Speed = NumberRange.new(80, 95)
	rain.SpreadAngle = Vector2.new(2, 2)
	rain.Lifetime = NumberRange.new(0.5, 0.65)
	rain.Rate = 900
	rain.Enabled = false
	rain.Parent = box
	return rain
end

local function newSnow(box: Part): ParticleEmitter
	local snow = Instance.new("ParticleEmitter")
	snow.Name = "Snow"
	snow.Texture = DOT
	snow.Color = ColorSequence.new(Color3.new(1, 1, 1))
	snow.Size = NumberSequence.new(0.35, 0.5)
	snow.Transparency = NumberSequence.new(0.1)
	snow.LightInfluence = 0.6
	snow.EmissionDirection = Enum.NormalId.Bottom
	snow.Speed = NumberRange.new(9, 14)
	snow.SpreadAngle = Vector2.new(25, 25)
	snow.Acceleration = Vector3.new(1.5, 0, 0.6)
	snow.RotSpeed = NumberRange.new(-60, 60)
	snow.Lifetime = NumberRange.new(4, 5)
	snow.Rate = 500
	snow.Enabled = false
	snow.Parent = box
	return snow
end

function Module.turnOn()
	if state then
		return
	end
	local box = Instance.new("Part")
	box.Name = "SeasonWeather"
	box.Anchored = true
	box.CanCollide = false
	box.CanTouch = false
	box.CanQuery = false
	box.Transparency = 1
	box.Size = BOX
	state = { Box = box, Rain = newRain(box), Snow = newSnow(box), LastPlace = Vector3.zero }
	box.Parent = workspace.CurrentCamera
end

function Module.turnOff()
	if state then
		state.Box:Destroy()
		state = nil
	end
end

-- Keeps the weather over the camera. Call it every frame.
function Module.step(season: Season, weather: Weather, dt: number)
	local current = state
	local camera = workspace.CurrentCamera
	if not (current and camera) or dt <= 0 then
		return
	end
	local place = camera.CFrame.Position
	local ahead = (place - current.LastPlace) / dt * AHEAD_SECONDS
	if ahead.Magnitude > MOST_AHEAD then
		ahead = if ahead.Magnitude > 10 * MOST_AHEAD then Vector3.zero else ahead.Unit * MOST_AHEAD
	end
	current.LastPlace = place
	current.Box.Position = place + ahead + Vector3.new(0, ABOVE, 0)
	current.Rain.Enabled = weather == "Wet" and season == "Summer"
	current.Snow.Enabled = weather == "Wet" and season == "Winter"
end

-- Takes the drops or flakes of the last season out of the air.
function Module.clear()
	if state then
		state.Rain:Clear()
		state.Snow:Clear()
	end
end

return Module
