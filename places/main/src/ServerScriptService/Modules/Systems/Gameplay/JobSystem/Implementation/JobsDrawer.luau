--!strict

const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

const JobServerService = require("../SystemPackage/JobServerService")

type Memories = JobServerService.Memories

local function isCount(value: unknown): boolean
	return typeof(value) == "number" and value >= 0 and value < math.huge and value % 1 == 0
end

local function isCountOrNil(value: unknown): boolean
	return value == nil or isCount(value)
end

--[[
	What a player's record holds of their jobs: by the job's id, how often it was
	paid, when the board has it again, when pay is due, and how much of the day's work
	is done. A job that this version doesn't know stays as it is, so an older server
	doesn't refuse the save.
]]
local Module: SaveTypes.Drawer<Memories> = {
	Record = "Player",
	Name = "jobs",
	IsAlwaysThere = true,
	Blank = function(): Memories
		return {}
	end,
	Problem = function(memories: Memories): string?
		if typeof(memories) ~= "table" then
			return "it is no table"
		end
		for id, memory in memories do
			if
				typeof(memory) ~= "table"
				or not (isCount(memory.n) and isCount(memory.back))
				or not (isCountOrNil(memory.due) and isCountOrNil(memory.did))
			then
				return `the job {id} has a wrong count or time`
			end
		end
		return nil
	end,
}

return Module
