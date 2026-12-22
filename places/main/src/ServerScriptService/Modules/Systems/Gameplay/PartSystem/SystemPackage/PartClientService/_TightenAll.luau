--!strict

const Feedback = require("./_Feedback")
const HudState = require("./_HudState")
const Inputs = require("./_Inputs")
const PartConfig = require("../PartConfig")
const Turning = require("./_Turning")

--[[
	The Tighten all button (file 01, section 5.2), on the screen or on a key.
	Held for a second it starts, and a press while it runs stops it.
]]
local Module = {}

-- How long it is held before it starts, in seconds.
const HOLD_TIME = 1
-- A shorter press than this is a tap.
const TAP_TIME = 0.35

-- When it was pressed, while it is held and has not started.
local pressedAt: number? = nil
-- What holds it, or nil for a key.
local heldBy: InputObject? = nil

function Module:Press(input: InputObject?)
	if Turning:IsTighteningAll() then
		Turning:LetGo()
	else
		pressedAt = os.clock()
		heldBy = input
	end
end

--[[
	Gives whether the press was only a tap.
]]
function Module:LetGo(): boolean
	local since = pressedAt
	pressedAt = nil
	heldBy = nil
	HudState.AllHeld(0)
	return since ~= nil and os.clock() - since < TAP_TIME
end

function Module:IsHeldBy(input: InputObject): boolean
	return heldBy ~= nil and Inputs.isSamePress(input, heldBy)
end

--[[
	Says why a short press does nothing.
]]
function Module:Explain()
	if HudState.CanTightenAll() then
		HudState:Say(`Hold it for {HOLD_TIME} second`)
	else
		Feedback:Refuse(`Comes after {PartConfig.FitsForAll} fits of this part`)
	end
end

--[[
	Gives whether it has been held for long enough just now, so the bolts
	should start to turn. It runs every frame of Work mode.
]]
function Module:Step(now: number): boolean
	HudState.IsTighteningAll(Turning:IsTighteningAll())
	if pressedAt == nil then
		return false
	end
	local held = now - pressedAt
	if not HudState.CanTightenAll() then
		if held >= TAP_TIME then
			self:LetGo()
			self:Explain()
		end
		return false
	elseif held < HOLD_TIME then
		HudState.AllHeld(held / HOLD_TIME)
		return false
	end
	self:LetGo()
	if HudState.Score() >= 1 then
		HudState:Say("All bolts are tight")
		return false
	end
	return true
end

return Module
