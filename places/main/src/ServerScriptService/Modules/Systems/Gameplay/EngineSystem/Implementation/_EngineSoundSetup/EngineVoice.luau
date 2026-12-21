--!strict

const EngineClientService = require("../../SystemPackage/EngineClientService")
const EngineSounds = require("./EngineSounds")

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
-- Where one running loop hands over to the next, as a share of the way
-- between their speeds.
const HANDOVER = 0.5
-- A spluttering engine pops about this often.
const SPLUTTER_SECONDS = 0.16

local Module = {}

local function wireTo(from: Instance, to: Instance)
	local wire = Instance.new("Wire")
	wire.SourceInstance = from
	wire.TargetInstance = to
	wire.Parent = from
end

local function newPlayer(clip: Clip, isLooping: boolean, emitter: AudioEmitter): AudioPlayer
	local player = Instance.new("AudioPlayer")
	player.Asset = `rbxassetid://{clip.Id}`
	player.Volume = 0
	player.TimePosition = clip.From
	if isLooping then
		player.Looping = true
		player.LoopRegion = NumberRange.new(clip.From, clip.To)
	end
	player.Parent = emitter
	wireTo(player, emitter)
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
	local source = engine.Model:FindFirstChild("Engine") :: Model
	local emitter = Instance.new("AudioEmitter")
	emitter.Name = "EngineVoice"
	emitter.AudioInteractionGroup = group
	emitter:SetDistanceAttenuation(LOUDNESS)
	emitter.Parent = source.PrimaryPart

	local starter = newPlayer(EngineSounds.Starter, true, emitter)
	local gurgle = newPlayer(EngineSounds.Gurgle, true, emitter)
	local running = {}
	for i, loop in EngineSounds.Running do
		running[i] = newPlayer(loop, true, emitter)
	end

	local shots: { Shot } = {}
	local function newShot(clip: Clip): Shot
		local shot: Shot = {
			Player = newPlayer(clip, false, emitter),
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
	local splutterIn = 0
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
		play(shot, volume * random:NextNumber(0.75, 1.1), random:NextNumber(0.85, 1.15))
	end

	local function stepRunning(dt: number)
		local isRunning = engine.State.Phase == "Running"
		sinceCatch += dt
		local loudness = if isRunning then smoothstep(LOOPS_FROM, LOOPS_FULL, sinceCatch) else 0
		local rpm = engine.Rpm
		for i, loop in EngineSounds.Running do
			local below, above = EngineSounds.Running[i - 1], EngineSounds.Running[i + 1]
			local share = 1
			if below and rpm < loop.Rpm then
				share = smoothstep(below.Rpm, loop.Rpm, rpm)
			elseif above and rpm > loop.Rpm then
				share = 1 - smoothstep(loop.Rpm, above.Rpm, rpm)
			end
			-- The square root keeps the loudness even through the handover.
			setLoop(running[i], loop, loudness * share ^ HANDOVER, dt)
			running[i].PlaybackSpeed = math.max(rpm / loop.Rpm, 0.2)
		end

		if isRunning and engine.State.LeanTime > 0 then
			splutterIn -= dt
			if splutterIn <= 0 then
				splutterIn = SPLUTTER_SECONDS * random:NextNumber(0.6, 1.6)
				cough(0.9)
			end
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
			play(catch, 1, 1)
		elseif moment == "Stall" then
			catch.Left = math.min(catch.Left, CUT)
			play(stall, 1, 1)
		elseif moment == "SwitchOff" then
			catch.Left = math.min(catch.Left, CUT)
			play(switchOff, 1, 1)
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
