--!strict

--[[
	Whether a player may do something on a farm. Every system asks here before
	it does what a player wants, on the server, and may ask on the player's own
	device to show it.

	Everybody may do everything until crews come. Their system then sets the
	one rule there is, and nobody who asks has to change.
]]
local Module = {}

export type Action =
	"Use" -- open, light, sit in, take or put down
	| "Fit" -- put a part on, and tighten its bolts
	| "Loosen" -- loosen a bolt, and take a part off

-- Whether they may, and if not, why, in words for the player. Without words nobody
-- tells them.
export type Rule = (player: Player, action: Action, farmId: string) -> (boolean, string?)

local rule: Rule? = nil

--[[
	farmId is the farm of the thing it is about, such as the car a part goes on:
	ThingId.farmOf(carId). What belongs to no farm is there for everybody. Gives
	whether they may, and if not, why. Whoever refuses something shows that.
]]
function Module:May(player: Player, action: Action, farmId: string?): (boolean, string?)
	if rule == nil or farmId == nil then
		return true, nil
	end
	return rule(player, action, farmId)
end

function Module:SetRule(newRule: Rule)
	rule = newRule
end

return Module
