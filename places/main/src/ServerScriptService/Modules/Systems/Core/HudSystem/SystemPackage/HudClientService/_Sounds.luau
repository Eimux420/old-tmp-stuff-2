--!strict

const SoundService = game:GetService("SoundService")

const WarningRules = require("../WarningRules")

--[[
	What a player hears with a warning: a dull knock for a refusal, and a chime
	for all others.
]]
local Module = {}

-- A piece of a recording from the Creator Store (docs/specs/bolt-test.md has
-- the list).
type Clip = { Asset: string, From: number, To: number, Volume: number, Speed: number }

const KNOCK: Clip =
	{ Asset = "rbxassetid://9113767320", From = 0.13, To = 0.22, Volume = 0.6, Speed = 1.5 }
const CHIME: Clip =
	{ Asset = "rbxassetid://9126073318", From = 0.1, To = 0.9, Volume = 1.6, Speed = 0.7 }

type Player = { Clip: Clip, Sound: AudioPlayer }

local knock: Player? = nil
local chime: Player? = nil

local function newPlayer(clip: Clip, output: AudioDeviceOutput): Player
	local sound = Instance.new("AudioPlayer")
	sound.Asset = clip.Asset
	sound.Volume = clip.Volume
	sound.PlaybackSpeed = clip.Speed
	sound.PlaybackRegion = NumberRange.new(clip.From, clip.To)
	sound.Parent = output
	local wire = Instance.new("Wire")
	wire.SourceInstance = sound
	wire.TargetInstance = output
	wire.Parent = sound
	return { Clip = clip, Sound = sound }
end

--[[
	Makes the sounds ready, so the first one is not late.
]]
function Module:SetUp()
	local output = Instance.new("AudioDeviceOutput")
	output.Name = "HudSounds"
	knock = newPlayer(KNOCK, output)
	chime = newPlayer(CHIME, output)
	output.Parent = SoundService
end

function Module:Play(kind: WarningRules.Kind)
	local player = if kind == "Refusal" then knock else chime
	if player then
		player.Sound.TimePosition = player.Clip.From
		player.Sound:Play()
	end
end

return Module
