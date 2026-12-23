--!strict

const HudState = require("./_HudState")
const SoundClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SoundSystem/SystemPackage/SoundClientService"
)

--[[
	What the player hears and feels: a click for every bolt step, and a light
	buzz with it on phones and gamepads.
]]
local Module = {}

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

function Module:SetUp()
	buzz = newBuzz(0.35, 18)
	thump = newBuzz(0.8, 45)
end

--[[
	One bolt step. The click gets higher as the bolt gets tighter.
]]
function Module:Click(step: number)
	SoundClientService:Play("BoltClick", { Pitch = 0.86 + step * 0.045 + math.random() * 0.03 })
	if buzz then
		buzz:Play()
	end
end

-- A bolt that is tight, on top of its last click.
function Module:Tight()
	SoundClientService:Play("BoltTight")
	if thump then
		thump:Play()
	end
end

-- A part whose bolts are all tight.
function Module:Done()
	SoundClientService:Play("PartDone")
end

function Module:Fitted()
	SoundClientService:Play("PartFitted")
	if thump then
		thump:Play()
	end
end

function Module:Denied()
	SoundClientService:Play("Denied")
end

--[[
	Answers a press that does nothing: the player hears that, and reads why.
]]
function Module:Refuse(why: string)
	HudState:Refuse(why)
	self:Denied()
end

function Module:PickUp()
	SoundClientService:Play("PickUp")
end

function Module:Drop()
	SoundClientService:Play("PutDown")
end

return Module
