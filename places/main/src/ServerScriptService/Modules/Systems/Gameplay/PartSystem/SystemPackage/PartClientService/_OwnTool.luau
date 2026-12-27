--!strict

--[[
	Which bolt the player's own tool is on. They have one tool, so it is on one
	bolt: the one that turns, or for a moment still the last one that did.
]]
local Module = {}

-- How long the tool stays on a bolt after its last step, in seconds.
const STAYS = 0.6

local lastKey: string? = nil
local staysUntil = 0

--[[
	Gives the key of the bolt the tool is on now, or nil while it is on none.
	turning is the key of the bolt that turns right now, if one does.
]]
function Module:Follow(turning: string?, now: number): string?
	if turning then
		lastKey = turning
		staysUntil = now + STAYS
	end
	return if now < staysUntil then lastKey else nil
end

--[[
	Takes the tool off its bolt at once.
]]
function Module:Clear()
	lastKey = nil
	staysUntil = 0
end

return Module
