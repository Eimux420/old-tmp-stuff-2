--!strict

--[[
	Whether the van comes home, with somebody who fainted or because somebody at the
	gate asks for it.
]]
local Module = {}

export type Other = {
	At: Vector3,
	-- The places that are just as good for them as the van: a warm house, or a van of
	-- their own
	Else: { Vector3 },
}

local function needs(other: Other, van: Vector3): boolean
	local toVan = (other.At - van).Magnitude
	for _, place in other.Else do
		if (other.At - place).Magnitude <= toVan then
			return false
		end
	end
	return true
end

--[[
	Whether somebody else still needs the van where it is. They do while nothing
	else that helps them is nearer to them.
]]
function Module.isNeeded(van: Vector3, others: { Other }): boolean
	for _, other in others do
		if needs(other, van) then
			return true
		end
	end
	return false
end

return Module
