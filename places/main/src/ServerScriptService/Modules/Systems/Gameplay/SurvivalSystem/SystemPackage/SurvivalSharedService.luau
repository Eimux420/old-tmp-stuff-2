--!strict

--[[
	What the server and the players' devices both know about warmth.
]]
local Module = {}

-- The names of the messages with a player's own bar, in the remote Delta: its
-- height in %, and how fast it changes in % a minute.
Module.WarmthMessage = "warmth"
Module.ChangeMessage = "warmthChange"
-- 1 when a player faints, and 0 when they wake up at home
Module.FaintMessage = "faint"

-- On every player, because their crew sees them shiver: a Needs.WarmthStage
Module.StageAttribute = "WarmthStage"

return Module
