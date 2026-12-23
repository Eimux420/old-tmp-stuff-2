--!strict

const SoundService = game:GetService("SoundService")

const SoundRules = require("../SoundRules")

--[[
	The players of the clips, wired to what the player hears. Each clip keeps
	its own, so its recording is loaded before it is heard for the first time.
]]
local Module = {}

type Clip = SoundRules.Clip

export type Speaker = {
	Clip: Clip,
	Player: AudioPlayer,
	-- Where it is heard from. A sound without a place has none.
	Place: Attachment?,
	Emitter: AudioEmitter?,
	-- Takes the high tones away, as a wall does. Only what goes on and on has one.
	Wall: AudioFilter?,
	IsBusy: boolean,
}

-- A group of its own, so the listener of the engines doesn't hear these twice.
const GROUP = "World"

local output: AudioDeviceOutput? = nil
local folder: Folder? = nil
local speakers: { [Clip]: { Speaker }? } = {}

local function wire(from: Instance, to: Instance)
	local new = Instance.new("Wire")
	new.SourceInstance = from
	new.TargetInstance = to
	new.Parent = from
end

local function addListener(to: AudioDeviceOutput)
	local listener = Instance.new("AudioListener")
	listener.Name = "WorldListener"
	listener.AudioInteractionGroup = GROUP
	-- Keeps many near sounds together from crackling
	local limiter = Instance.new("AudioLimiter")
	limiter.Parent = listener
	wire(listener, limiter)
	wire(limiter, to)

	-- The camera is replaced now and then, and its children go with it.
	local function place()
		listener.Parent = workspace.CurrentCamera
	end
	place()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(place)
end

local function newWall(player: AudioPlayer): AudioFilter
	local wall = Instance.new("AudioFilter")
	wall.FilterType = Enum.AudioFilterType.Lowpass12dB
	wall.Parent = player
	wire(player, wall)
	return wall
end

local function newEmitter(player: Instance, place: Attachment, far: number): AudioEmitter
	local emitter = Instance.new("AudioEmitter")
	emitter.AudioInteractionGroup = GROUP
	emitter:SetDistanceAttenuation(SoundRules.curve(far))
	-- Under the emitter, so it goes when the emitter does
	local toEmitter = Instance.new("Wire")
	toEmitter.SourceInstance = player
	toEmitter.TargetInstance = emitter
	toEmitter.Parent = emitter
	emitter.Parent = place
	return emitter
end

local function newSpeaker(clip: Clip, sound: SoundRules.Sound): Speaker
	assert(output and folder, "SoundClientService has no list yet")
	local player = Instance.new("AudioPlayer")
	player.Asset = clip.Asset
	player.PlaybackRegion = NumberRange.new(clip.From, clip.To)
	player.LoopRegion = NumberRange.new(clip.From, clip.To)
	local wall = if sound.Seam then newWall(player) else nil
	local last: Instance = wall or player
	local place: Attachment? = nil
	local emitter: AudioEmitter? = nil
	if sound.Far then
		local attachment = Instance.new("Attachment")
		attachment.Name = "Sound"
		player.Parent = attachment
		emitter = newEmitter(last, attachment, sound.Far)
		attachment.Parent = workspace.Terrain
		place = attachment
	else
		player.Parent = folder
		wire(last, output)
	end
	return {
		Clip = clip,
		Player = player,
		Place = place,
		Emitter = emitter,
		Wall = wall,
		IsBusy = false,
	}
end

--[[
	Makes players ready for every clip: as many as play at once, because one that
	is made when it is needed has no recording yet, and is silent.
]]
function Module:SetUp(list: { [string]: SoundRules.Sound })
	local newFolder = Instance.new("Folder")
	newFolder.Name = "Sounds"
	local newOutput = Instance.new("AudioDeviceOutput")
	newOutput.Parent = newFolder
	newFolder.Parent = SoundService
	folder, output = newFolder, newOutput
	addListener(newOutput)
	for _, sound in list do
		local each = math.ceil(sound.AtOnce / #sound.Clips)
		for _, clip in sound.Clips do
			local own: { Speaker } = {}
			for _ = 1, each do
				table.insert(own, newSpeaker(clip, sound))
			end
			speakers[clip] = own
		end
	end
end

--[[
	A player of this clip that nothing uses now. It is busy until it is given
	back.
]]
function Module:Take(clip: Clip, sound: SoundRules.Sound): Speaker
	local own: { Speaker } = speakers[clip] or {}
	speakers[clip] = own
	for _, speaker in own :: { Speaker } do
		if not speaker.IsBusy then
			speaker.IsBusy = true
			return speaker
		end
	end
	local new = newSpeaker(clip, sound)
	new.IsBusy = true
	table.insert(own, new)
	return new
end

--[[
	Puts a speaker that is about to play somewhere else. Roblox lets the loudness
	of a moved emitter glide from its old distance to the new one, and a step in
	the snow is over before that. A new emitter has nothing to glide from.
]]
function Module:Put(speaker: Speaker, sound: SoundRules.Sound, at: Vector3)
	if speaker.Place and sound.Far then
		speaker.Place.WorldPosition = at
		if speaker.Emitter then
			speaker.Emitter:Destroy()
		end
		speaker.Emitter = newEmitter(speaker.Wall or speaker.Player, speaker.Place, sound.Far)
	end
end

function Module:GiveBack(speaker: Speaker)
	speaker.Player:Stop()
	speaker.Player.Looping = false
	speaker.IsBusy = false
end

return Module
