--!strict

const SoundService = game:GetService("SoundService")

const HudState = require("./_HudState")

--[[
	What the player hears and feels: a click for every bolt step, and a light
	buzz with it on phones and gamepads.
]]
local Module = {}

type SoundId = "Click" | "Tight" | "Done" | "Fitted" | "Denied" | "PickUp" | "Drop"

-- A short piece of a recording from the Creator Store (the list is in
-- docs/specs/bolt-test.md).
type Clip = {
	Asset: string,
	From: number, -- seconds into the recording
	To: number,
	Volume: number,
	Speed: number,
}

const SOUNDS: { [SoundId]: { Clip } } = {
	-- Three single clicks of a ratchet, in turn, so that no two in a row are
	-- the same.
	Click = {
		{ Asset = "rbxassetid://9118047781", From = 0.485, To = 0.53, Volume = 0.65, Speed = 1 },
		{ Asset = "rbxassetid://9118047781", From = 0.599, To = 0.64, Volume = 0.65, Speed = 1 },
		{ Asset = "rbxassetid://9118047781", From = 0.669, To = 0.71, Volume = 0.65, Speed = 1 },
	},
	Tight = {
		{ Asset = "rbxassetid://9116321026", From = 0.05, To = 0.2, Volume = 0.6, Speed = 0.7 },
	},
	Done = {
		{ Asset = "rbxassetid://9126073318", From = 0.1, To = 0.9, Volume = 1.6, Speed = 1 },
	},
	Fitted = {
		{ Asset = "rbxassetid://9116711303", From = 0, To = 0.36, Volume = 0.6, Speed = 0.85 },
	},
	Denied = {
		{ Asset = "rbxassetid://9113767320", From = 0.13, To = 0.22, Volume = 0.6, Speed = 1.5 },
	},
	PickUp = {
		{ Asset = "rbxassetid://9116643017", From = 0.1, To = 0.42, Volume = 0.35, Speed = 1.1 },
	},
	Drop = {
		{ Asset = "rbxassetid://9113767320", From = 0.13, To = 0.5, Volume = 0.9, Speed = 1 },
	},
}

const players: { [string]: { AudioPlayer }? } = {}
-- Which clip of a sound played last.
const lastClips: { [string]: number? } = {}
local buzz: HapticEffect? = nil
local thump: HapticEffect? = nil

local function newBuzz(strength: number, milliseconds: number): HapticEffect
	local effect = Instance.new("HapticEffect")
	effect.Type = Enum.HapticEffectType.Custom
	effect:SetWaveformKeys({
		FloatCurveKey.new(0, strength, Enum.KeyInterpolationMode.Constant),
		FloatCurveKey.new(milliseconds, 0, Enum.KeyInterpolationMode.Constant),
	})
	effect.Parent = workspace
	return effect
end

--[[
	Makes the sounds ready, so the first click is not late.
]]
function Module:SetUp()
	local folder = Instance.new("Folder")
	folder.Name = "PartSounds"
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = folder
	for id, clips in SOUNDS do
		local list = {}
		for index, clip in clips do
			local player = Instance.new("AudioPlayer")
			player.Name = `{id}{index}`
			player.Asset = clip.Asset
			player.Volume = clip.Volume
			player.PlaybackRegion = NumberRange.new(clip.From, clip.To)
			player.Parent = folder
			local wire = Instance.new("Wire")
			wire.SourceInstance = player
			wire.TargetInstance = output
			wire.Parent = player
			list[index] = player
		end
		players[id] = list
	end
	folder.Parent = SoundService
	buzz = newBuzz(0.35, 18)
	thump = newBuzz(0.8, 45)
end

local function play(id: SoundId, pitch: number)
	local clips, ready = SOUNDS[id], players[id]
	if ready == nil then
		return
	end
	local index = (lastClips[id] or 0) % #clips + 1
	lastClips[id] = index
	local clip, player = clips[index], ready[index]
	player.PlaybackSpeed = clip.Speed * pitch
	player.TimePosition = clip.From
	player:Play()
end

--[[
	One bolt step. The click gets higher as the bolt gets tighter.
]]
function Module:Click(step: number)
	play("Click", 0.86 + step * 0.045 + math.random() * 0.03)
	if buzz then
		buzz:Play()
	end
end

-- A bolt that is tight, on top of its last click.
function Module:Tight()
	play("Tight", 1)
	if thump then
		thump:Play()
	end
end

-- A part whose bolts are all tight.
function Module:Done()
	play("Done", 1)
end

function Module:Fitted()
	play("Fitted", 1)
	if thump then
		thump:Play()
	end
end

function Module:Denied()
	play("Denied", 1)
end

--[[
	Answers a press that does nothing: the player hears that, and reads why.
]]
function Module:Refuse(why: string)
	HudState:Say(why)
	self:Denied()
end

function Module:PickUp()
	play("PickUp", 1)
end

function Module:Drop()
	play("Drop", 1)
end

return Module
