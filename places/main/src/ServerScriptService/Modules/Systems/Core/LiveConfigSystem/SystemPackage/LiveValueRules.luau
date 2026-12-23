--!strict

const LiveValues = require("@game/ServerScriptService/Modules/Shared/Data/LiveValues")

--[[
	Which value from the page a server takes.
]]
local Module = {}

type Value = boolean | number

--[[
	The value to use, and what is wrong with the one from the page, if anything
	is.
]]
function Module.read(value: LiveValues.LiveValue, fromPage: unknown): (Value, string?)
	if fromPage == nil then
		return value.Default, nil
	end
	if typeof(fromPage) ~= typeof(value.Default) then
		return value.Default, `it is {tostring(fromPage)}, and no {typeof(value.Default)}`
	end
	if typeof(fromPage) == "number" then
		local least, most = value.Least or -math.huge, value.Most or math.huge
		-- NaN fails the comparison.
		if not (fromPage >= least and fromPage <= most) then
			return value.Default, `it is {fromPage}, and has to be from {least} to {most}`
		end
	end
	return fromPage :: Value, nil
end

return Module
