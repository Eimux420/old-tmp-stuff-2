--!strict

const DriverArmsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DriverArmsClientService"
)
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const VehicleClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleClientService"
)

const EngineClientService = require("../../SystemPackage/EngineClientService")
const HandRules = require("./HandRules")

type Engine = EngineClientService.Engine
type Follower = EngineClientService.Follower

-- Where the fingers are on each thing, and how the hand is rolled: beside the key, and
-- over the knob
const HELD: { [HandRules.Name]: { Out: number, Roll: number } } = {
	key = { Out = 0.13, Roll = math.rad(20) },
	choke_knob = { Out = 0.15, Roll = math.rad(50) },
}

local Module = {}

local function findThing(model: Model, name: HandRules.Name): VehicleClientService.Thing?
	local block = model.PrimaryPart
	local motor = if block then block:FindFirstChild(name) else nil
	return if motor and motor:IsA("Motor6D")
		then { Motor = motor, Out = HELD[name].Out, Roll = HELD[name].Roll }
		else nil
end

--[[
	Takes the driver's right hand off the steering wheel to the key and the choke's knob: the
	glove that they see themselves, and the arm that everybody else sees.
]]
function Module.new(engine: Engine): Follower
	local doing = HandRules.newDoing()
	local things: { [HandRules.Name]: VehicleClientService.Thing? } = {}
	local choke = engine.State.Choke

	local function listen()
		local state, now = engine.State, os.clock()
		if state.Phase == "Cranking" or state.Phase == "Clicking" then
			doing.KeyHeld = now
		end
		if engine.IsDriven then
			doing.ChokeMoved = engine.ChokeMovedAt or doing.ChokeMoved
		elseif HandRules.isPull(choke, state.Choke) then
			doing.ChokeMoved = now
		end
		choke = state.Choke
	end

	local function getThing(): VehicleClientService.Thing?
		local name: HandRules.Name? = HandRules.thingAt(doing, os.clock())
		if name and not things[name] then
			things[name] = findThing(engine.Model, name)
		end
		return if name then things[name] else nil
	end

	return {
		Step = function()
			listen()
			local thing = getThing()
			DriverArmsClientService:Reach(engine.Model, thing)
			VehicleClientService:Reach(engine.Model, if Screen.isCalm() then nil else thing)
		end,
		Happen = function(moment: EngineClientService.Moment)
			if moment == "Crank" or moment == "Click" or moment == "SwitchOff" then
				doing.KeyTaken = os.clock()
				doing.KeyHeld = doing.KeyTaken
			end
		end,
	}
end

return Module
