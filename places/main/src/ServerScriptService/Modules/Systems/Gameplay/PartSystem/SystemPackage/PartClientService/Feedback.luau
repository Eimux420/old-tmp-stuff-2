--!strict

const SoundService = game:GetService("SoundService")
const Workspace = game:GetService("Workspace")

--[[
	What the player hears and feels: a click for every bolt step, and a light
	buzz with it on phones and gamepads.
]]

type SoundId = "Click" | "Tight" | "Fitted" | "Denied" | "PickUp" | "Drop"

type SoundSpec = {
	Asset: string,
	Volume: number,
}

-- From the Creator Store (listed in docs/specs/bolt-test.md).
const SOUNDS: { [SoundId]: SoundSpec } = {}

-- How many clicks may sound at once. The ratchet clicks ten times a second.
const VOICES = 4

local Module = {}

const players: { [string]: { AudioPlayer } } = {}
const nextVoice: { [string]: number } = {}
local buzz: HapticEffect? = nil
local thump: HapticEffect? = nil

local function newBuzz(strength: number, milliseconds: number): HapticEffect
	local effect = Instance.new("HapticEffect")
	effect.Type = Enum.HapticEffectType.Custom
	effect:SetWaveformKeys({
		FloatCurveKey.new(0, strength, Enum.KeyInterpolationMode.Constant),
		FloatCurveKey.new(milliseconds, 0, Enum.KeyInterpolationMode.Constant),
	})
	effect.Parent = Workspace
	return effect
end

--[[
	Makes the sounds ready, so the first click is not late.
]]
function Module.setUp()
	local folder = Instance.new("Folder")
	folder.Name = "PartSounds"
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = folder
	for id, spec in SOUNDS do
		local voices = {}
		for voice = 1, VOICES do
			local player = Instance.new("AudioPlayer")
			player.Name = `{id}{voice}`
			player.Asset = spec.Asset
			player.Volume = spec.Volume
			player.Parent = folder
			local wire = Instance.new("Wire")
			wire.SourceInstance = player
			wire.TargetInstance = output
			wire.Parent = player
			voices[voice] = player
		end
		players[id] = voices
	end
	folder.Parent = SoundService
	buzz = newBuzz(0.35, 18)
	thump = newBuzz(0.8, 45)
end

local function play(id: SoundId, speed: number)
	local voices = players[id]
	if voices == nil then
		return
	end
	local voice = (nextVoice[id] or 0) % VOICES + 1
	nextVoice[id] = voice
	local player = voices[voice]
	player.PlaybackSpeed = speed
	player.TimePosition = 0
	player:Play()
end

--[[
	One bolt step. The click gets higher as the bolt gets tighter.
]]
function Module.click(step: number)
	play("Click", 0.86 + step * 0.045 + math.random() * 0.03)
	if buzz then
		buzz:Play()
	end
end

-- A bolt that reaches its end.
function Module.tight()
	play("Tight", 1)
	if thump then
		thump:Play()
	end
end

function Module.fitted()
	play("Fitted", 1)
	if thump then
		thump:Play()
	end
end

function Module.denied()
	play("Denied", 1)
end

function Module.pickUp()
	play("PickUp", 1)
end

function Module.drop()
	play("Drop", 1)
end

return Module
