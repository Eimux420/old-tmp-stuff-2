--!strict

--[[
	What the server and the players' devices both know about jobs.
]]
local Module = {}

-- The ids of the jobs are in Shared/Data/Jobs.
Module.Letters = "starter"
Module.Logs = "logs"
-- The buttons on the job board
Module.BoardUse = "job-board"
Module.LogsUse = "job-logs"
-- The buttons at the woodpile, and at the rack beside Mirja's back door
Module.PileUse = "logs-pile"
Module.RackUse = "logs-rack"

-- The hour at which the board has new work
Module.Morning = 7

-- The message about a player's letters, in the remote Delta. It has the houses
-- that still wait, or nil without letters, and then the seconds until the pay
-- comes, once all are posted. Only that player gets it.
Module.LettersMessage = "letters"
-- The same for the logs: how many this player has brought, or nil without the job. Then
-- how many logs of the job are in hands or on a van, and whether one is in their hands.
Module.LogsMessage = "logs"
-- What the board has for this player: whether the letters, and whether the logs. Then what
-- the clock shows when they find work again, or nil while there is some.
Module.BoardMessage = "board"

-- A mark at each mailbox, with the number of its house in the attribute. It is
-- in the Terrain, so every device has it, however far away the mailbox is.
Module.MailboxTag = "JobMailbox"
Module.HouseAttribute = "House"
-- On a device, the ScreenGui with an envelope over each of those that still waits
Module.LetterMarks = "LetterMarks"
-- The same over the woodpile and the rack, with "Pile" or "Rack" in the attribute
Module.LogsPlaceTag = "JobLogsPlace"
Module.PlaceAttribute = "Place"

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
