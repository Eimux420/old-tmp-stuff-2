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

type Live = {
	Speaker: Speakers.Speaker,
	-- By os.clock
	Ends: number,
}

-- How many sounds play at once. File 04, section 13.1, allows 32 with the
-- engines, which have their own.
const PHONE_LIMIT, LIMIT = 8, 16
const LOOKS_A_SECOND = 20

local list: { [string]: Sound } = {}
-- What plays now. A voice and what it plays with have the same number.
local voices: { SoundRules.Voice } = {}
local lives: { Live } = {}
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
	Speakers:GiveBack(lives[index].Speaker)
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

--[[
	Takes the list of the game's sounds. Once, before anything plays.
]]
function Module:Configure(newList: { [string]: Sound })
	list = newList
	Speakers:SetUp(newList)
end

--[[
	Plays a sound of the list once. One that nobody would hear, or that finds no
	room, doesn't play.
]]
function Module:Play(id: string, how: How?)
	local sound = get(id)
	local at = if how then how.At else nil
	local volume = if how and how.Volume then how.Volume else 1
	local pitch = if how and how.Pitch then how.Pitch else 1
	dropEnded()
	local now = os.clock()
	local voice: SoundRules.Voice =
		{ Id = id, Rank = sound.Rank, Loudness = volume * loudness(sound, at), Started = now }
	local mayPlay, leaves = SoundRules.makeRoom(voices, voice, sound.AtOnce, limit())
	if not mayPlay then
		return
	end
	if leaves then
		stop(leaves)
	end

	local clip = nextClip(id, sound)
	local speaker = Speakers:Take(clip, sound.Far)
	if speaker.Place and at then
		speaker.Place.WorldPosition = at
	end
	local speed = clip.Speed * pitch
	speaker.Player.Volume = clip.Volume * volume
	speaker.Player.PlaybackSpeed = speed
	speaker.Player.TimePosition = clip.From
	speaker.Player:Play()
	table.insert(voices, voice)
	table.insert(lives, { Speaker = speaker, Ends = now + (clip.To - clip.From) / speed })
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
	SchedulerSharedService:Every("Sounds", LOOKS_A_SECOND, dropEnded)
end

return Module
