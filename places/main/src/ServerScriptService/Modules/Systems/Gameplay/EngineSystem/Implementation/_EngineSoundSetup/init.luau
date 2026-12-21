--!strict

const EngineClientService = require("../SystemPackage/EngineClientService")
const EngineVoice = require("@self/EngineVoice")

-- A group of its own, so these engines are heard once however the place sets
-- up its default listener.
const GROUP = "Engine"

--[[
	Gives every engine its sound, heard from the camera.
]]
local Module = {}

local function follow(from: Instance, to: Instance)
	local wire = Instance.new("Wire")
	wire.SourceInstance = from
	wire.TargetInstance = to
	wire.Parent = from
end

local function addListener()
	local listener = Instance.new("AudioListener")
	listener.Name = "EngineListener"
	listener.AudioInteractionGroup = GROUP
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = listener
	follow(listener, output)

	-- The camera is replaced now and then, and its children go with it.
	local function place()
		listener.Parent = workspace.CurrentCamera
	end
	place()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(place)
end

function Module:Init()
	addListener()
	EngineClientService:Follow(function(engine: EngineClientService.Engine)
		return EngineVoice.new(engine, GROUP)
	end)
end

return Module
