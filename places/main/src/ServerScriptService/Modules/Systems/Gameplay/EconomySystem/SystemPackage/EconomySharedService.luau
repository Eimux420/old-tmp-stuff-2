--!strict

--[[
	What the server and the players' devices both know about money and shops.
]]
local Module = {}

-- The name of the message with a player's money, in the remote Delta. Only that
-- player gets it.
Module.CashMessage = "money"

-- On the middle of every counter where a player can buy something
Module.CounterTag = "ShopCounter"

return Module
