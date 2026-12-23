--!strict

const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

const JobServerService = require("../SystemPackage/JobServerService")

type Memories = JobServerService.Memories

local function isCount(value: unknown): boolean
	return typeof(value) == "number" and value >= 0 and value < math.huge and value % 1 == 0
end

--[[
	What a player's record holds of their jobs: by the job's id, how often it was
	paid, and when the board has it again.
]]
local Module: SaveTypes.Drawer<Memories> = {
	Record = "Player",
	Name = "jobs",
	Blank = function(): Memories
		return {}
	end,
	Problem = function(memories: Memories): string?
		if typeof(memories) ~= "table" then
			return "it is no table"
		end
		for id, memory in memories do
			if Jobs.ById[id] == nil then
				return `there is no job {id}`
			elseif
				typeof(memory) ~= "table" or not (isCount(memory.n) and isCount(memory.back))
			then
				return `the job {id} has a wrong count or time`
			end
		end
		return nil
	end,
}

return Module
