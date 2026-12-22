--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

const Dials = require("./Dials")
const EngineClientService = require("../../SystemPackage/EngineClientService")
const EngineRevs = require("../../SystemPackage/EngineRevs")

type Engine = EngineClientService.Engine
type Follower = EngineClientService.Follower

-- How far the choke knob comes out, in studs.
const CHOKE_TRAVEL = 0.75
const KEY_ANGLE = math.rad(55)
const PEDAL_ANGLE = math.rad(22)
-- How quickly the hand-moved parts follow. After 1 / HAND_SPEED seconds a third
-- of the way is left.
const HAND_SPEED = 18

-- The rock of the engine on its mounts, in degrees: with each stroke of the
-- starter, and while it runs smoothly or unevenly.
const CRANK_ROCK = 1.6
const RUN_ROCK = 0.35
const ROUGH_ROCK = 1.5
const CATCH_ROCK = 4
const STROKES_PER_TURN = 2
-- Above this many turns a second a fan only flickers on the screen.
const FASTEST_FAN = 9

const WHITE = ColorSequence.new(Color3.fromRGB(238, 243, 250))
const BLACK = ColorSequence.new(Color3.fromRGB(38, 36, 36))
const COUGH_PUFF = 7
const STALL_PUFF = 12

local Module = {}

local function find(model: Model, name: string): any
	local found = model:FindFirstChild(name, true)
	if found == nil then
		error(`{model.Name} has no {name}`)
	end
	return found
end

--[[
	Moves the parts of one van for this player only, and draws its dials.
]]
function Module.new(engine: Engine): Follower
	local model = engine.Model
	local body = find(model, "Engine") :: Model
	local fan = find(model, "Fan") :: Model
	local knob = find(model, "ChokeKnob") :: BasePart
	local rod = find(model, "ChokeRod") :: BasePart
	local key = find(model, "Key") :: BasePart
	local pedal = find(model, "GasPedal") :: BasePart
	local smoke = find(model, "Smoke") :: ParticleEmitter
	local dials = Dials.new(find(model, "Gauges") :: BasePart)

	local bodyRest, fanRest = body:GetPivot(), fan:GetPivot()
	local knobRest, rodRest = knob.CFrame, rod.CFrame
	local keyRest, pedalRest = key.CFrame, pedal.CFrame
	-- The rod is a cylinder, so its own X points along the van.
	local vanBack = -model.WorldPivot.LookVector

	local turns, fanTurns = 0, 0
	local kick = 0
	local isAtRest = false
	local choke, throttle, keyTurn = 0, 0, 0

	local function moveHandParts(dt: number)
		local state = engine.State
		local share = 1 - math.exp(-HAND_SPEED * dt)
		local isOn = EngineClientService:IsIgnitionOn(engine)
		choke += (state.Choke / 100 - choke) * share
		throttle += (engine.Throttle - throttle) * share
		local isStarting = state.Phase == "Cranking" or state.Phase == "Clicking"
		keyTurn += ((if isStarting then 1 elseif isOn then 0.45 else 0) - keyTurn) * share
		knob.CFrame = knobRest + vanBack * CHOKE_TRAVEL * choke
		rod.CFrame = rodRest + vanBack * CHOKE_TRAVEL * choke
		key.CFrame = keyRest * CFrame.Angles(0, 0, -KEY_ANGLE * keyTurn)
		pedal.CFrame = pedalRest * CFrame.Angles(-PEDAL_ANGLE * throttle, 0, 0)
	end

	local function moveEngine(dt: number)
		local state = engine.State
		local turnsASecond = engine.Rpm / 60
		turns += turnsASecond * dt
		fanTurns += math.min(turnsASecond, FASTEST_FAN) * dt
		kick *= math.exp(-5 * dt)
		-- It has over twenty parts, too many to move for nothing.
		local isStill = engine.Rpm < 1 and kick < 0.01
		if isStill and isAtRest then
			return
		end
		isAtRest = isStill
		local rock = 0
		if state.Phase == "Cranking" then
			rock = CRANK_ROCK * math.sin(2 * math.pi * STROKES_PER_TURN * turns)
		elseif engine.Rpm > 60 then
			local isRough = state.LeanTime > 0 or engine.Readings.ChokeArrow ~= "OK"
			local size = RUN_ROCK
				+ if isRough and state.Temperature < EngineRevs.SmoothTemperature
					then ROUGH_ROCK
					else 0
			rock = size * 2 * math.noise(os.clock() * 11, engine.Rpm / 900)
		end
		rock += kick * CATCH_ROCK * math.sin(os.clock() * 34)
		local shaken = CFrame.Angles(0, 0, math.rad(rock))
		body:PivotTo(bodyRest * shaken)
		-- The fan turns about the engine's own rocking axis.
		fan:PivotTo(
			bodyRest
				* shaken
				* bodyRest:ToObjectSpace(fanRest)
				* CFrame.Angles(2 * math.pi * fanTurns, 0, 0)
		)
	end

	local function stepSmoke()
		local kind = ColdStart.smoke(engine.State, engine.Setup.Air)
		smoke.Enabled = kind ~= "None"
		if kind ~= "None" then
			smoke.Color = if kind == "Black" then BLACK else WHITE
			smoke.Rate = 8 + engine.Rpm / 140
		end
	end

	return {
		Step = function(dt: number)
			moveHandParts(dt)
			moveEngine(dt)
			stepSmoke()
			dials.Step(engine)
		end,
		Happen = function(moment: EngineClientService.Moment)
			if moment == "Cough" then
				kick = math.max(kick, 0.35)
				smoke:Emit(COUGH_PUFF)
			elseif moment == "Catch" then
				kick = 1
				smoke:Emit(STALL_PUFF)
			elseif moment == "Stall" then
				kick = 0.8
				smoke:Emit(STALL_PUFF)
			end
		end,
		Destroy = dials.Destroy,
	}
end

return Module
