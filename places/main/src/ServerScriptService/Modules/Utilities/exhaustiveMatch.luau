--!strict

--[[
	Ends an if chain over every member of a string union. Once every member
	has its own branch, the type checker narrows the value here to never; a
	member without a branch is reported where this is called.
]]
local function exhaustiveMatch(value: never): never
	error(`Unhandled value: {value}`)
end

return exhaustiveMatch
