--!strict

--[[
	What the server and the players' devices both know about warmth and hunger.
]]
local Module = {}

-- The names of the messages with a player's own bars, in the remote Delta: how
-- high each is in %, and how fast warmth changes in % a minute.
Module.WarmthMessage = "warmth"
Module.ChangeMessage = "warmthChange"
Module.HungerMessage = "hunger"
-- Why a player faints, by the bar that is empty, and 0 when they wake up at home
Module.FaintMessage = "faint"
Module.FaintCodes = { Warmth = 1, Hunger = 2 }
Module.Awake = 0

-- On every player, because their crew sees them shiver: a Needs.WarmthStage
Module.StageAttribute = "WarmthStage"
-- On every player: whether they are new, which is for so many seconds of all their
-- play. What only a new player has to read looks at it.
Module.RookieAttribute = "IsRookie"
Module.RookieSeconds = 45 * 60

return Module
