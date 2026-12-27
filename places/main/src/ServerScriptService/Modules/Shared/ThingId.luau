--!strict

const toBase36 = require("@game/ServerScriptService/Modules/Utilities/toBase36")

--[[
	The ids of things: parts, vehicles, boxes and stands. An id is the farm the
	thing belongs to and a number that farm has never used before, such as
	"4ldqpds.2z". So no two farms on a server share an id, and an id says whose
	the thing is. A new id comes from SaveServerService:NewId, which counts.

	A thing that goes over to another farm gets a new id there.
]]
local Module = {}

-- Marks the players of Studio's own tests, whose user ids are below zero. A
-- real farm has no capital letters.
const TEST_PLAYER = "T"

--[[
	The farm of a player, by their user id.
]]
function Module.farmOfPlayer(userId: number): string
	return if userId < 0 then TEST_PLAYER .. toBase36(-userId) else toBase36(userId)
end

function Module.make(farmId: string, number: number): string
	return `{farmId}.{toBase36(number)}`
end

--[[
	The farm a thing belongs to, or nil for one that belongs to none, such as a
	part on a test ground.
]]
function Module.farmOf(id: string): string?
	return string.match(id, `^({TEST_PLAYER}?[0-9a-z]+)%.[0-9a-z]+$`)
end

return Module
