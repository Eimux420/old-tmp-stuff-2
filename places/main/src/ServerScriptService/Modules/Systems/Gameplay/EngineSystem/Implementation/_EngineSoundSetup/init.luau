--!strict

const EngineClientService = require("../SystemPackage/EngineClientService")
const EngineVoice = require("@self/EngineVoice")
const wireTo = require("@self/wireTo")

-- A group of its own, so these engines are heard once however the place sets
-- up its default listener.
const GROUP = "Engine"
-- The clips are quiet next to a game's other sounds. The limiter after this
-- keeps a catch right in front of the driver from crackling.
const GAIN = 1.6
-- Studs. EngineVoice is silent from 220 on.
const HEARD = 225

--[[
	Gives every engine its sound, heard from the camera.
]]
local Module = {}

local function addListener()
	local listener = Instance.new("AudioListener")
	listener.Name = "EngineListener"
	listener.AudioInteractionGroup = GROUP
	local fader = Instance.new("AudioFader")
	fader.Volume = GAIN
	fader.Parent = listener
	local limiter = Instance.new("AudioLimiter")
	limiter.Parent = listener
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = listener
	wireTo(listener, fader)
	wireTo(fader, limiter)
	wireTo(limiter, output)

	-- The camera is replaced now and then, and its children go with it.
	local function place()
		listener.Parent = workspace.CurrentCamera
	end
	place()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(place)
end

function Module:Init()
	addListener()
	EngineClientService:Follow(HEARD, function(engine: EngineClientService.Engine)
		return EngineVoice.new(engine, GROUP)
	end)
end

return Module
