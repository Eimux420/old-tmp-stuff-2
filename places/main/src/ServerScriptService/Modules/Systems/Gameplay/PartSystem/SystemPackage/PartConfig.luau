--!strict

--[[
	Numbers only this system uses. The distances are in studs and the times in
	seconds.
]]

export type Tool = {
	Id: string, -- also its item uid, so PickUp takes it in hand
	Name: string,
	BoltSeconds: number, -- to tighten one bolt from loose to tight
}

-- Every hand tool, slowest first (file 01, section 5.3).
const Tools: { Tool } = {
	{ Id = "wrench", Name = "Wrench", BoltSeconds = 2.4 },
	{ Id = "socket_set", Name = "Socket set", BoltSeconds = 1.4 },
	{ Id = "ratchet", Name = "Ratchet", BoltSeconds = 0.8 },
}

const ToolById: { [string]: Tool? } = {}
for _, tool in Tools do
	ToolById[tool.Id] = tool
end

return {
	Tools = Tools,
	ToolById = ToolById,
	-- What everyone has at the start.
	FirstTool = "wrench",
	-- Loosening a bolt takes this much of the time to tighten it.
	LOOSEN_FACTOR = 0.75,

	-- How far a player reaches, as the server checks it: from the middle of
	-- the character to the item, or to its place on the car.
	REACH = 8,
	-- How far the client offers things. It is less than REACH, so walking on
	-- while a message travels does not turn it down.
	OFFER_REACH = 7,
	-- How near a carried part shows its ghost (file 01, section 5.1).
	GHOST_REACH = 6,

	-- How many times a player fits a kind of part until its rings show the bolt
	-- sizes, and until Tighten all works on it (file 01, section 5.4).
	FITS_FOR_SIZES = 1,
	FITS_FOR_ALL = 3,

	UNDO_TIME = 10,
	-- The server allows this much more, for a message on its way.
	UNDO_SLACK = 1,

	-- The most speed a dropped item keeps from its player, in studs a second.
	MAX_DROP_SPEED = 24,
	-- And what every dropped item gets on top of that, downwards.
	FALL_SPEED = 1,
	THROW_SPEED = 28,
	THROW_LIFT = 12,
}
