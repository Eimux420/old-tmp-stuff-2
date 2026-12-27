--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const VehicleClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleClientService"
)

const Dials = require("./Dials")
const EngineClientService = require("../../SystemPackage/EngineClientService")
const EngineRevs = require("../../SystemPackage/EngineRevs")
const Heater = require("../Heater")
const HeaterSliders = require("./HeaterSliders")
const newSmoke = require("./newSmoke")

type Engine = EngineClientService.Engine
type Follower = EngineClientService.Follower

type Parts = {
	Fan: Motor6D,
	Knob: Motor6D,
	Key: Motor6D,
	Pedal: Motor6D,
	Smoke: ParticleEmitter,
	Dials: Dials.Dials,
	-- Only the finished van has a painted heater to move the slider of.
	Heater: HeaterSliders.HeaterSliders?,
}

-- How far the choke knob comes out, in studs.
const CHOKE_TRAVEL = 0.38
const KEY_ANGLE = math.rad(55)
const PEDAL_ANGLE = math.rad(22)
-- How quickly the hand-moved parts follow. After 1 / HAND_SPEED seconds a third
-- of the way is left.
const HAND_SPEED = 18

-- How far the engine tilts the heads of those in the van, in degrees: with each
-- stroke of the starter, while it runs unevenly, and as it catches or dies.
const CRANK_TILT = 0.22
const ROUGH_TILT = 0.18
const KICK_TILT = 0.9
const STROKES_PER_TURN = 2
-- Above this many turns a second a fan only flickers on the screen.
const FASTEST_FAN = 9

const WHITE = ColorSequence.new(Color3.fromRGB(238, 243, 250))
const BLACK = ColorSequence.new(Color3.fromRGB(38, 36, 36))
const COUGH_PUFF = 7
const STALL_PUFF = 12

local Module = {}

-- The parts of a van, or nil while one of them has not reached this device yet.
local function findParts(model: Model): Parts?
	local block = model.PrimaryPart
	local gauges = model:FindFirstChild("Gauges", true)
	local exhaust = model:FindFirstChild("exhaust", true)
	if not (block and gauges and gauges:IsA("BasePart") and exhaust) then
		return nil
	end
	local fan = block:FindFirstChild("fan")
	local knob = block:FindFirstChild("choke_knob")
	local key = block:FindFirstChild("key")
	local pedal = block:FindFirstChild("gas_pedal")
	if
		not (fan and fan:IsA("Motor6D"))
		or not (knob and knob:IsA("Motor6D"))
		or not (key and key:IsA("Motor6D"))
		or not (pedal and pedal:IsA("Motor6D"))
	then
		return nil
	end
	local heater = model:FindFirstChild("HeaterPanel", true)
	return {
		Fan = fan,
		Knob = knob,
		Key = key,
		Pedal = pedal,
		Smoke = newSmoke(exhaust),
		Dials = Dials.new(gauges),
		Heater = if heater and heater:IsA("BasePart") then HeaterSliders.new(heater) else nil,
	}
end

--[[
	Moves the parts of one van for this player only, and draws its dials. Each part
	hangs on a Motor6D that keeps where it rests, so a van that streams out with its
	choke pulled comes back right.
]]
function Module.new(engine: Engine): Follower
	local parts: Parts? = nil
	local turns, fanTurns = 0, 0
	local kick = 0
	local choke, throttle, keyTurn, heat = 0, 0, 0, 0

	local function moveHandParts(own: Parts, dt: number)
		local state = engine.State
		local share = 1 - math.exp(-HAND_SPEED * dt)
		local isOn = EngineClientService:IsIgnitionOn(engine)
		choke += (state.Choke / 100 - choke) * share
		throttle += (engine.Throttle - throttle) * share
		local isStarting = state.Phase == "Cranking" or state.Phase == "Clicking"
		keyTurn += ((if isStarting then 1 elseif isOn then 0.45 else 0) - keyTurn) * share
		own.Knob.Transform = CFrame.new(0, 0, CHOKE_TRAVEL * choke)
		own.Key.Transform = CFrame.Angles(0, 0, -KEY_ANGLE * keyTurn)
		own.Pedal.Transform = CFrame.Angles(-PEDAL_ANGLE * throttle, 0, 0)
		if own.Heater then
			heat += ((if Heater.isHigh(engine.Model) then 1 else 0) - heat) * share
			own.Heater.Show(heat)
		end
	end

	-- What those in the van feel of the engine, in degrees
	local function getTilt(): number
		if Screen.isCalm() then
			return 0
		end
		local state = engine.State
		local tilt = kick * KICK_TILT * math.sin(os.clock() * 34)
		if state.Phase == "Cranking" then
			tilt += CRANK_TILT * math.sin(2 * math.pi * STROKES_PER_TURN * turns)
		elseif state.Phase == "Running" and state.Temperature < EngineRevs.SmoothTemperature then
			local isRough = state.LeanTime > 0 or engine.Readings.ChokeArrow ~= "OK"
			if isRough then
				tilt += ROUGH_TILT * 2 * math.noise(os.clock() * 11, 0.5)
			end
		end
		return tilt
	end

	local function moveEngine(own: Parts, dt: number)
		local turnsASecond = engine.Rpm / 60
		turns += turnsASecond * dt
		fanTurns += math.min(turnsASecond, FASTEST_FAN) * dt
		kick *= math.exp(-5 * dt)
		own.Fan.Transform = CFrame.Angles(0, 0, 2 * math.pi * (fanTurns % 1))
		VehicleClientService:ShakeView(engine.Model, math.rad(getTilt()))
	end

	local function stepSmoke(smoke: ParticleEmitter)
		local kind = ColdStart.smoke(engine.State, engine.Setup.Air)
		smoke.Enabled = kind ~= "None"
		if kind ~= "None" then
			smoke.Color = if kind == "Black" then BLACK else WHITE
			smoke.Rate = 8 + engine.Rpm / 140
		end
	end

	local function puff(count: number)
		if parts then
			parts.Smoke:Emit(count)
		end
	end

	return {
		Step = function(dt: number)
			local own = parts or findParts(engine.Model)
			parts = own
			if own then
				moveHandParts(own, dt)
				moveEngine(own, dt)
				stepSmoke(own.Smoke)
				own.Dials.Step(engine)
			end
		end,
		Happen = function(moment: EngineClientService.Moment)
			if moment == "Cough" then
				kick = math.max(kick, 0.35)
				puff(COUGH_PUFF)
			elseif moment == "Catch" then
				kick = 1
				puff(STALL_PUFF)
			elseif moment == "Stall" then
				kick = 0.8
				puff(STALL_PUFF)
			end
		end,
		Destroy = function()
			if parts then
				parts.Dials.Destroy()
				if parts.Heater then
					parts.Heater.Destroy()
				end
				parts.Smoke:Destroy()
			end
		end,
	}
end

return Module
