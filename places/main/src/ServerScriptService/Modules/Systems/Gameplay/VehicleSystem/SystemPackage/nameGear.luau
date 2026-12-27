--!strict

--[[
	What a gear is called where the driver reads it: R for reverse, N for none, and
	its number for every other.
]]
local function nameGear(gear: number): string
	if gear == 0 then
		return "N"
	end
	return if gear < 0 then "R" else tostring(gear)
end

return nameGear
