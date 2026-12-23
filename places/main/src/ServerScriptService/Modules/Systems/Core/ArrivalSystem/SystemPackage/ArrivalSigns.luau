--!strict

--[[
	What the server writes on a player who comes into the world, for their own
	device.
]]
return table.freeze({
	-- Where they appeared, an ArrivalRules.Place. Without it they are not here yet,
	-- and their screen is dark.
	Place = "ArrivedAt",
	-- The way they look as they open their eyes. In a car its own view does that.
	Look = "FirstLook",
})
