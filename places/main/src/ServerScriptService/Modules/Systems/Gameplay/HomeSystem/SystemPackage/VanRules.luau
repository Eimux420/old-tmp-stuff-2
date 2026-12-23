--!strict

--[[
	Whether the van comes home, with somebody who fainted or because somebody at the
	gate asks for it.
]]
local Module = {}

--[[
	Whether somebody else still needs the van where it is. They do while they are
	nearer to it than to the farm.
]]
function Module.isNeeded(van: Vector3, farm: Vector3, others: { Vector3 }): boolean
	for _, place in others do
		if (place - van).Magnitude < (place - farm).Magnitude then
			return true
		end
	end
	return false
end

return Module
