--!strict

--[[
	What the server and the players' devices both know about the backpack.
]]
local Module = {}

-- The names of the messages in the remote Delta: a player's own places, and the
-- food they eat right now, or nothing when they are done.
Module.ContentsMessage = "backpack"
Module.EatingMessage = "eating"

-- Seconds to eat or drink one portion
Module.EatSeconds = 2

return Module
