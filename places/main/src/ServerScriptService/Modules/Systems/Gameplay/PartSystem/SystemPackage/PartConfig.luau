--!strict

--[[
	Numbers only this system uses. The distances are in studs and the times in
	seconds.
]]
local Module = {}

export type Tool = {
	Id: string, -- also its item uid, so PickUp takes it in hand
	Name: string,
	BoltSeconds: number, -- to tighten one bolt from loose to tight
}

-- Loosening a bolt takes this much of the time to tighten it.
const LOOSEN_FACTOR = 0.75

-- Every hand tool, slowest first (file 01, section 5.3).
const TOOLS: { Tool } = {
	{ Id = "wrench", Name = "Wrench", BoltSeconds = 2.4 },
	{ Id = "socket_set", Name = "Socket set", BoltSeconds = 1.4 },
	{ Id = "ratchet", Name = "Ratchet", BoltSeconds = 0.8 },
}

const toolById: { [string]: Tool? } = {}
for _, tool in TOOLS do
	toolById[tool.Id] = tool
end

Module.Tools = TOOLS
Module.ToolById = toolById
-- What everyone has at the start.
Module.FirstTool = "wrench"

-- How far a player reaches, as the server checks it: from the middle of the
-- character to the part, or to its place on the car.
Module.Reach = 8
-- How far the client offers things. It is less than Reach, so walking on
-- while a message travels does not turn it down.
Module.OfferReach = 7
-- How near a carried part shows its ghost. File 01, section 5.1 says 6, but the
-- bumper and the sill keep a player 5.4 studs away from the battery and the seat.
Module.GhostReach = 7
-- How near a place where work waits shows its small wrench (file 01, section 5.1).
Module.MarkReach = 8

-- How many times a player fits a kind of part until its rings show the bolt
-- sizes, and until Tighten all works on it (file 01, section 5.4).
Module.FitsForSizes = 1
Module.FitsForAll = 3

Module.UndoTime = 10
-- The server allows this much more, for a message on its way.
Module.UndoSlack = 1

--[[
	How long a tool takes to turn a bolt from one end to the other. sign is 1
	to tighten it and -1 to loosen it.
]]
function Module.boltSeconds(tool: Tool, sign: number): number
	return tool.BoltSeconds * (if sign < 0 then LOOSEN_FACTOR else 1)
end

return Module
