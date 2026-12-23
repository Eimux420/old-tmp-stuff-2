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

local function newSpeaker(clip: Clip, far: number?): Speaker
	assert(output and folder, "SoundClientService has no list yet")
	local player = Instance.new("AudioPlayer")
	player.Asset = clip.Asset
	player.PlaybackRegion = NumberRange.new(clip.From, clip.To)
	player.LoopRegion = NumberRange.new(clip.From, clip.To)
	local place: Attachment? = nil
	if far then
		local attachment = Instance.new("Attachment")
		attachment.Name = "Sound"
		local emitter = Instance.new("AudioEmitter")
		emitter.AudioInteractionGroup = GROUP
		emitter:SetDistanceAttenuation(SoundRules.curve(far))
		emitter.Parent = attachment
		player.Parent = attachment
		wire(player, emitter)
		attachment.Parent = workspace.Terrain
		place = attachment
	else
		player.Parent = folder
		wire(player, output)
	end
	return { Clip = clip, Player = player, Place = place, IsBusy = false }
end

--[[
	Makes one player ready for every clip.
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
		for _, clip in sound.Clips do
			speakers[clip] = { newSpeaker(clip, sound.Far) }
		end
	end
end

--[[
	A player of this clip that nothing uses now. It is busy until it is given
	back.
]]
function Module:Take(clip: Clip, far: number?): Speaker
	local own: { Speaker } = speakers[clip] or {}
	speakers[clip] = own
	for _, speaker in own :: { Speaker } do
		if not speaker.IsBusy then
			speaker.IsBusy = true
			return speaker
		end
	end
	local new = newSpeaker(clip, far)
	new.IsBusy = true
	table.insert(own, new)
	return new
end

function Module:GiveBack(speaker: Speaker)
	speaker.Player:Stop()
	speaker.Player.Looping = false
	speaker.IsBusy = false
end

return Module
