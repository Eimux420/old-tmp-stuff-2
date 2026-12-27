--!strict

--[[
	What the server and the players' devices both know about jobs.
]]
local Module = {}

-- The ids of the jobs are in Shared/Data/Jobs.
Module.Letters = "starter"
-- The button on the job board
Module.BoardUse = "job-board"

-- The message about a player's letters, in the remote Delta. It has the houses
-- that still wait, or nil without letters, and then the seconds until the pay
-- comes, once all are posted. Only that player gets it.
Module.LettersMessage = "letters"
-- What the clock shows when the board has letters for this player again, or nil while they
-- find or do some work
Module.BoardMessage = "board"

-- A mark at each mailbox, with the number of its house in the attribute. It is
-- in the Terrain, so every device has it, however far away the mailbox is.
Module.MailboxTag = "JobMailbox"
Module.HouseAttribute = "House"

-- Studs from a player to a mailbox where they can post
Module.Reach = 8

-- What a device asks for in the remote Job
const POST = "post"

function Module.postAction(house: number): string
	return `{POST}{house}`
end

function Module.houseOf(action: string): number?
	local number = string.match(action, `^{POST}(%d+)$`)
	return if number then tonumber(number) else nil
end

return Module
