--!strict

const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const SoundRules = require("./SoundRules")
const Speakers = require("@self/_Speakers")

--[[
	Plays every sound of the game but the engines, from one list, so that a
	phone never plays too many at once:

		SoundClientService:Play("BoltClick", { Pitch = 1.1 })
		SoundClientService:Play("DoorOpen", { At = leaf.Position })
		SoundClientService:SetLoop("wind", "Wind", { Volume = 0.2, Cutoff = 500 })

	When there is no room, the least important sound makes some.
]]
local Module = {}

type Sound = SoundRules.Sound

export type How = {
	-- Where it is in the world, for a sound that has a place there
	At: Vector3?,
	Pitch: number?,
	Volume: number?,
}

export type LoopHow = {
	At: Vector3?,
	Volume: number,
	-- What is higher than this, in Hz, a wall keeps out.
	Cutoff: number?,
}

-- One that goes on until it is told to stop
type Loop = {
	Id: string,
	At: Vector3?,
	Volume: number,
	Cutoff: number,
	-- What the two above glide to. At 0 it stops.
	Goal: number,
	CutoffGoal: number,
	-- Nil while there is no room for it, or nobody would hear it
	Live: Live?,
}

type Live = {
	Speaker: Speakers.Speaker,
	-- By os.clock
	Ends: number,
	Loop: Loop?,
}

-- How many sounds play at once. File 04, section 13.1, allows 32 with the
-- engines, which have their own.
const PHONE_LIMIT, LIMIT = 8, 16
const LOOKS_A_SECOND = 20
-- The highest tone that people hear, in Hz
const OPEN = 20000
-- How fast a loop gets louder or quieter, a second, and how many octaves its
-- cutoff goes. A door takes 0.6 seconds to shut.
const GLIDE, OCTAVES = 1.2, 6

local list: { [string]: Sound } = {}
-- What plays now. A voice and what it plays with have the same number.
local voices: { SoundRules.Voice } = {}
local lives: { Live } = {}
local loops: { [string]: Loop } = {}
-- Which clip of a sound played last
local lastClips: { [string]: number? } = {}

local function get(id: string): Sound
	return list[id] or error(`[Sound] there is no sound called {id}`, 3)
end

local function limit(): number
	return if Screen.isPhone() then PHONE_LIMIT else LIMIT
end

local function loudness(sound: Sound, at: Vector3?): number
	local camera = workspace.CurrentCamera
	if sound.Far == nil then
		return 1
	elseif at == nil or camera == nil then
		return 0
	end
	return SoundRules.loudnessAt(sound.Far, (camera.CFrame.Position - at).Magnitude)
end

local function stop(index: number)
	local live = lives[index]
	Speakers:GiveBack(live.Speaker)
	if live.Loop then
		live.Loop.Live = nil
	end
	table.remove(voices, index)
	table.remove(lives, index)
end

local function dropEnded()
	local now = os.clock()
	for index = #lives, 1, -1 do
		if lives[index].Ends <= now then
			stop(index)
		end
	end
end

local function nextClip(id: string, sound: Sound): SoundRules.Clip
	local index = (lastClips[id] or 0) % #sound.Clips + 1
	lastClips[id] = index
	return sound.Clips[index]
end

-- Starts a sound if there is room for it, and answers what plays it.
local function start(id: string, at: Vector3?, volume: number, pitch: number): Live?
	local sound = get(id)
	if #sound.Clips == 0 then
		return nil
	end
	local now = os.clock()
	local voice: SoundRules.Voice =
		{ Id = id, Rank = sound.Rank, Loudness = volume * loudness(sound, at), Started = now }
	local mayPlay, leaves = SoundRules.makeRoom(voices, voice, sound.AtOnce, limit())
	if not mayPlay then
		return nil
	end
	if leaves then
		stop(leaves)
	end

	local clip = nextClip(id, sound)
	local speaker = Speakers:Take(clip, sound)
	if speaker.Place and at then
		speaker.Place.WorldPosition = at
	end
	local speed = clip.Speed * pitch
	speaker.Player.Volume = clip.Volume * volume
	speaker.Player.PlaybackSpeed = speed
	speaker.Player.TimePosition = clip.From
	speaker.Player.Looping = sound.Seam ~= nil
	speaker.Player:Play()
	local live: Live = {
		Speaker = speaker,
		Ends = if sound.Seam then math.huge else now + (clip.To - clip.From) / speed,
	}
	table.insert(voices, voice)
	table.insert(lives, live)
	return live
end

local function cut(loop: Loop)
	local index = if loop.Live then table.find(lives, loop.Live) else nil
	if index then
		stop(index)
	end
end

local function stepLoop(key: string, loop: Loop, dt: number)
	loop.Volume += math.clamp(loop.Goal - loop.Volume, -GLIDE * dt, GLIDE * dt)
	local way = 2 ^ (OCTAVES * dt)
	loop.Cutoff = math.clamp(loop.CutoffGoal, loop.Cutoff / way, loop.Cutoff * way)
	local sound = get(loop.Id)
	local heard = loop.Volume * loudness(sound, loop.At)
	local index = if loop.Live then table.find(lives, loop.Live) else nil
	if index and heard <= 0 then
		stop(index)
	elseif index == nil and heard > 0 then
		local live = start(loop.Id, loop.At, loop.Volume, 1)
		if live then
			live.Loop = loop
			loop.Live = live
		end
	elseif index then
		voices[index].Loudness = heard
	end
	if loop.Live then
		local speaker = loop.Live.Speaker
		local seam = SoundRules.seamAt(speaker.Clip, sound.Seam or 0, speaker.Player.TimePosition)
		speaker.Player.Volume = speaker.Clip.Volume * loop.Volume * seam
		if speaker.Wall then
			speaker.Wall.Frequency = loop.Cutoff
		end
		if speaker.Place and loop.At then
			speaker.Place.WorldPosition = loop.At
		end
	elseif loop.Volume <= 0 and loop.Goal <= 0 then
		loops[key] = nil
	end
end

local function update(dt: number)
	dropEnded()
	for key, loop in loops do
		stepLoop(key, loop, dt)
	end
end

--[[
	Takes the list of the game's sounds. Once, before anything plays.
]]
function Module:Configure(newList: { [string]: Sound })
	list = newList
	Speakers:SetUp(newList)
end

--[[
	Plays a sound of the list once. One that nobody would hear, or that finds no
	room, doesn't play. A sound that has no recording yet is silent.
]]
function Module:Play(id: string, how: How?)
	dropEnded()
	start(
		id,
		if how then how.At else nil,
		if how and how.Volume then how.Volume else 1,
		if how and how.Pitch then how.Pitch else 1
	)
end

--[[
	Lets a sound of the list go on and on until StopLoop, or changes how it does.
	It glides there. The key tells apart two that have the same sound, such as two
	stoves.
]]
function Module:SetLoop(key: string, id: string, how: LoopHow)
	assert(get(id).Seam, `[Sound] {id} is not made to go on and on`)
	local loop = loops[key]
	-- Another sound under the same key begins anew.
	if loop == nil or loop.Id ~= id then
		if loop then
			cut(loop)
		end
		loop = {
			Id = id,
			At = how.At,
			Volume = 0,
			Cutoff = how.Cutoff or OPEN,
			Goal = 0,
			CutoffGoal = OPEN,
			Live = nil,
		}
		loops[key] = loop
	end
	loop.At = how.At
	loop.Goal = how.Volume
	loop.CutoffGoal = how.Cutoff or OPEN
end

--[[
	Lets a loop fade away.
]]
function Module:StopLoop(key: string)
	local loop = loops[key]
	if loop then
		loop.Goal = 0
	end
end

--[[
	The ids of what plays now, for tests.
]]
function Module:GetPlaying(): { string }
	dropEnded()
	local ids = {}
	for _, voice in voices do
		table.insert(ids, voice.Id)
	end
	return ids
end

function Module:Init()
	SchedulerSharedService:Every("Sounds", LOOKS_A_SECOND, update)
end

return Module
