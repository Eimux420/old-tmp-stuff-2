--!strict

--[[
	What the clock's buttons on the test panel and the server have to agree on.
]]
return {
	-- Carries the hour to go to.
	Command = "ClockHour",
	Hours = {
		{ Name = "Dawn", Hour = 7.5 },
		{ Name = "Day", Hour = 12 },
		{ Name = "Dusk", Hour = 16 },
		{ Name = "Night", Hour = 23 },
	},
}
