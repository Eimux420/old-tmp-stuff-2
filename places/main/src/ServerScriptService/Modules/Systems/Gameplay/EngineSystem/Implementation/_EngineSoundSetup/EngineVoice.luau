--!strict

const EngineClientService = require("../../SystemPackage/EngineClientService")
const EngineRevs = require("../../SystemPackage/EngineRevs")
const EngineSounds = require("./EngineSounds")
const Heater = require("../Heater")
const wireTo = require("./wireTo")

type Engine = EngineClientService.Engine
type Follower = EngineClientService.Follower
type Moment = EngineClientService.Moment
type Clip = EngineSounds.Clip

type Shot = {
	Player: AudioPlayer,
	Clip: Clip,
	Volume: number,
	Speed: number,
	-- Seconds left of the clip. 0 when it is silent.
	Left: number,
	FadeSeconds: number,
}

-- Studs to loudness: full in the cab, and gone at the end of the yard.
const LOUDNESS = { [0] = 1, [12] = 1, [40] = 0.45, [100] = 0.12, [220] = 0 }
-- The shortest fade that hides where a clip was cut.
const CUT = 0.04
-- How fast the loops may get louder or quieter, a second.
const LOOP_ATTACK = 12
const LOOP_RELEASE = 9

-- The starter's speed and pitch with the engine nearly stuck, and what full
-- crank speed adds. A weak battery is heard before it is seen.
const SLOWEST_STARTER = 0.34
const STARTER_RANGE = 0.74
-- How much a cough helps the starter along, and how fast that goes away.
const COUGH_KICK = 0.3
const COUGH_FADE = 7

-- The recorded catch covers the running loops while the revs settle.
const LOOPS_FROM = 0.45
const LOOPS_FULL = 1.3
const CATCH_FADE = 0.75
-- At its rev limit the engine is twice as loud as an engine that barely turns.
const REV_LOUDNESS = 1
const LOUDEST_RPM = 6000

-- How much louder the heater's fan is while the heater is turned up
const HIGH_FAN = 2

-- Seconds between two misfires, give or take half: while the engine splutters
-- before a stall, while it is cold with the choke wrong, and while it is cold.
const SPLUTTER_SECONDS = 0.16
const WRONG_CHOKE_SECONDS = 0.7
const COLD_SECONDS = 2.6

-- A battery that can't turn the engine lets the starter's switch drop out and
-- grab again, for as long as Start is held.
const CHATTER_SECONDS = 0.13
const CHATTER_PAUSE = 0.35

-- The choke's knob ticks at every tenth of its way.
const CHOKE_TICK = 10

local Module = {}

local function newPlayer(clip: Clip, emitter: AudioEmitter): AudioPlayer
	local player = Instance.new("AudioPlayer")
	player.Asset = `rbxassetid://{clip.Id}`
	player.Volume = 0
	player.TimePosition = clip.From
	player.Parent = emitter
	wireTo(player, emitter)
	return player
end

local function newLoop(clip: Clip, emitter: AudioEmitter): AudioPlayer
	local player = newPlayer(clip, emitter)
	player.Looping = true
	player.LoopRegion = NumberRange.new(clip.From, clip.To)
	return player
end

local function smoothstep(from: number, to: number, value: number): number
	local share = math.clamp((value - from) / (to - from), 0, 1)
	return share * share * (3 - 2 * share)
end

local function setLoop(player: AudioPlayer, clip: Clip, loudness: number, dt: number)
	local target = loudness * clip.Volume
	local rate = clip.Volume * if target > player.Volume then LOOP_ATTACK else LOOP_RELEASE
	local change = math.clamp(target - player.Volume, -rate * dt, rate * dt)
	player.Volume += change
	if player.Volume > 0 and not player.IsPlaying then
		player.TimePosition = clip.From
		player:Play()
	elseif player.Volume <= 0 and player.IsPlaying then
		player:Stop()
	end
end

--[[
	The sound of one engine. It follows the engine's state, so everybody who
	stands near hears what the driver hears.
]]
function Module.new(engine: Engine, group: string): Follower
	local place = engine.Model:FindFirstChild("engine", true) or engine.Seat
	local emitter = Instance.new("AudioEmitter")
	emitter.Name = "EngineVoice"
	emitter.AudioInteractionGroup = group
	emitter:SetDistanceAttenuation(LOUDNESS)
	emitter.Parent = place

	local starter = newLoop(EngineSounds.Starter, emitter)
	local gurgle = newLoop(EngineSounds.Gurgle, emitter)
	local heater = newLoop(EngineSounds.Heater, emitter)
	local running = {}
	for i, loop in EngineSounds.Running do
		running[i] = newLoop(loop, emitter)
	end

	local shots: { Shot } = {}
	local function newShot(clip: Clip): Shot
		local shot: Shot = {
			Player = newPlayer(clip, emitter),
			Clip = clip,
			Volume = 1,
			Speed = 1,
			Left = 0,
			FadeSeconds = CUT,
		}
		table.insert(shots, shot)
		return shot
	end
	local relay = newShot(EngineSounds.Relay)
	local knob = newShot(EngineSounds.Relay)
	local catch = newShot(EngineSounds.Catch)
	catch.FadeSeconds = CATCH_FADE
	local stall = newShot(EngineSounds.Stall)
	local switchOff = newShot(EngineSounds.SwitchOff)
	local coughs = {}
	for i, clip in EngineSounds.Coughs do
		coughs[i] = newShot(clip)
	end

	local random = Random.new()
	local kick = 0
	local misfireIn = COLD_SECONDS
	local chatterIn = 0
	local chokeTick = math.round(engine.State.Choke / CHOKE_TICK)
	-- Long ago for an engine that already ran when this player came near.
	local sinceCatch = math.huge

	local function play(shot: Shot, volume: number, speed: number)
		shot.Volume = volume
		shot.Speed = speed
		shot.Left = (shot.Clip.To - shot.Clip.From) / speed
		local player = shot.Player
		player:Stop()
		player.TimePosition = shot.Clip.From
		player.PlaybackSpeed = speed
		player.Volume = volume * shot.Clip.Volume
		player:Play()
	end

	local function cough(volume: number)
		local shot = coughs[random:NextInteger(1, #coughs)]
		local speed = EngineSounds.FiringSpeed * random:NextNumber(0.85, 1.2)
		play(shot, volume * random:NextNumber(0.75, 1), speed)
	end

	-- Seconds until the engine misfires again, about.
	local function misfireSeconds(): number
		if engine.State.LeanTime > 0 then
			return SPLUTTER_SECONDS
		elseif engine.State.Temperature >= EngineRevs.SmoothTemperature then
			return math.huge
		else
			return if engine.Readings.ChokeArrow == "OK" then COLD_SECONDS else WRONG_CHOKE_SECONDS
		end
	end

	local function stepRunning(dt: number)
		local isRunning = engine.State.Phase == "Running"
		sinceCatch += dt
		local loudness = if isRunning then smoothstep(LOOPS_FROM, LOOPS_FULL, sinceCatch) else 0
		local rpm = engine.Rpm
		local revLoudness = loudness * (1 + REV_LOUDNESS * math.min(rpm / LOUDEST_RPM, 1))
		for i, loop in EngineSounds.Running do
			local below, above = EngineSounds.Running[i - 1], EngineSounds.Running[i + 1]
			local share = 1
			if below and rpm < loop.Rpm then
				share = smoothstep(below.Rpm, loop.Rpm, rpm)
			elseif above and rpm > loop.Rpm then
				share = 1 - smoothstep(loop.Rpm, above.Rpm, rpm)
			end
			-- The square root keeps the loudness even through the handover.
			setLoop(running[i], loop, revLoudness * math.sqrt(share), dt)
			running[i].PlaybackSpeed = math.max(EngineSounds.FiringSpeed * rpm / loop.Rpm, 0.2)
		end
		local fan = if Heater.isHigh(engine.Model) then HIGH_FAN else 1
		setLoop(heater, EngineSounds.Heater, fan * loudness, dt)

		if isRunning then
			local seconds = misfireSeconds()
			misfireIn = math.min(misfireIn - dt, 1.5 * seconds)
			-- A warm engine never misfires.
			if misfireIn <= 0 and seconds < math.huge then
				misfireIn = seconds * random:NextNumber(0.5, 1.5)
				cough(if engine.State.LeanTime > 0 then 0.9 else 0.35)
			end
		end
	end

	local function stepSwitches(dt: number)
		if engine.State.Phase == "Clicking" then
			chatterIn -= dt
			if chatterIn <= 0 then
				chatterIn = CHATTER_SECONDS * random:NextNumber(0.8, 1.25)
				play(relay, random:NextNumber(0.35, 0.55), random:NextNumber(0.95, 1.1))
			end
		end
		local tick = math.round(engine.State.Choke / CHOKE_TICK)
		if tick ~= chokeTick then
			chokeTick = tick
			play(knob, 0.3, random:NextNumber(1.7, 1.9))
		end
	end

	local function step(dt: number)
		local state = engine.State
		local isCranking = state.Phase == "Cranking"
		kick *= math.exp(-COUGH_FADE * dt)
		starter.PlaybackSpeed = (SLOWEST_STARTER + STARTER_RANGE * engine.Readings.CrankSpeed)
			* (1 + COUGH_KICK * kick)
		setLoop(starter, EngineSounds.Starter, if isCranking then 1 else 0, dt)
		local wetness = if state.IsFlooded then 1 else state.Wetness / 250
		gurgle.PlaybackSpeed = 0.7 + 0.5 * engine.Readings.CrankSpeed
		setLoop(gurgle, EngineSounds.Gurgle, if isCranking then wetness else 0, dt)
		stepRunning(dt)
		stepSwitches(dt)

		for _, shot in shots do
			if shot.Left > 0 then
				shot.Left -= dt
				local fade = math.clamp(shot.Left / shot.FadeSeconds, 0, 1)
				shot.Player.Volume = shot.Volume * shot.Clip.Volume * fade
				if shot.Left <= 0 then
					shot.Player:Stop()
				end
			end
		end
	end

	local function happen(moment: Moment)
		if moment == "Click" then
			chatterIn = CHATTER_PAUSE
			play(relay, 1, 1)
		elseif moment == "Crank" then
			play(relay, 0.45, 0.9)
		elseif moment == "LetGo" then
			play(relay, 0.3, 1.2)
		elseif moment == "Cough" then
			kick = 1
			cough(1)
		elseif moment == "Catch" then
			sinceCatch = 0
			misfireIn = COLD_SECONDS
			play(catch, 1, EngineSounds.FiringSpeed)
		elseif moment == "Stall" then
			catch.Left = math.min(catch.Left, CUT)
			play(stall, 1, EngineSounds.FiringSpeed)
		elseif moment == "SwitchOff" then
			catch.Left = math.min(catch.Left, CUT)
			play(switchOff, 1, EngineSounds.FiringSpeed)
		elseif moment == "Renew" then
			catch.Left = math.min(catch.Left, CUT)
		end
	end

	return {
		Step = step,
		Happen = happen,
		Destroy = function()
			emitter:Destroy()
		end,
	}
end

return Module
