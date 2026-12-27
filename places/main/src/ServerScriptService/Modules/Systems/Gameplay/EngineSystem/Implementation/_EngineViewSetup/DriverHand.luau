--!strict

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
	Takes the driver's right hand off the steering wheel to the key and the choke's knob.
	Only the driver sees that.
]]
function Module.new(engine: Engine): Follower
	local doing = HandRules.newDoing()
	local things: { [HandRules.Name]: VehicleClientService.Thing? } = {}

	return {
		Step = function()
			if not engine.IsDriven then
				return
			end
			local phase, now = engine.State.Phase, os.clock()
			if phase == "Cranking" or phase == "Clicking" then
				doing.KeyHeld = now
			end
			doing.ChokeMoved = engine.ChokeMovedAt or doing.ChokeMoved
			local name: HandRules.Name? = if Screen.isCalm()
				then nil
				else HandRules.thingAt(doing, now)
			if name and not things[name] then
				things[name] = findThing(engine.Model, name)
			end
			VehicleClientService:Reach(engine.Model, if name then things[name] else nil)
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
