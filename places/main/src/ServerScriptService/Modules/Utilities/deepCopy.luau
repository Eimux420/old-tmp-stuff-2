--!strict

--[[
	Copies a value with every table inside it, so that a change to one of the
	two never reaches the other. It is for plain data: it copies no metatables,
	and a table that contains itself never ends.
]]
local function deepCopy<T>(value: T): T
	if typeof(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, inner in value :: any do
		copy[key] = deepCopy(inner)
	end
	return copy :: any
end

return deepCopy
