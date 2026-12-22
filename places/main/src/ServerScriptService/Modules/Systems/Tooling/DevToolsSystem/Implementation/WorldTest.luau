--!strict

--[[
	What the panel's buttons for places and test boxes, and the server, have to
	agree on.
]]
return {
	-- Carries Village, Tests or a plot's id.
	GoCommand = "GoTo",
	Village = "Village",
	Tests = "Tests",
	-- Carries how many more boxes to put out, and none takes them all away.
	BoxCommand = "Boxes",
	Boxes = 1000,
}
