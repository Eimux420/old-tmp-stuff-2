--!strict

const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

const SaveTypes = require("./SaveTypes")

type RawSave = SaveTypes.RawSave
type Schema = SaveTypes.Schema

export type Result =
	{ Status: "Ready", Save: RawSave, IsOlder: boolean }
	-- A newer server wrote it. This one can't know what is in it.
	| { Status: "Newer" }
	| { Status: "Broken", Reason: string }

--[[
	Brings a save up to this server's schema, one step after the other (file
	04, section 9.4).
]]
local Module = {}

local function broken(reason: string): Result
	return { Status = "Broken", Reason = reason }
end

--[[
	Runs every step between the save's schema and the current one, on a copy.
	The raw save stays as it is, so it can still be put away or let go.
]]
function Module.run(raw: RawSave, schema: Schema): Result
	local first = raw.schema
	if typeof(first) ~= "number" or first % 1 ~= 0 or first < 1 then
		return broken(`its schema is {first}`)
	elseif first > schema.Current then
		return { Status = "Newer" }
	end
	local save = deepCopy(raw)
	for from = first, schema.Current - 1 do
		local step = schema.Steps[from]
		if step == nil then
			return broken(`no step leads on from schema {from}`)
		end
		local isDone, problem = pcall(step :: any, save)
		if not isDone then
			return broken(`the step from schema {from} failed: {problem}`)
		end
		save.schema = from + 1
	end
	return { Status = "Ready", Save = save, IsOlder = first < schema.Current }
end

return Module
