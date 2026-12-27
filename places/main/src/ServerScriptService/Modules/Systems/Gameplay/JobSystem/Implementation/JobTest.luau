--!strict

--[[
	The commands of the test panel's job buttons, for both sides.
]]
return {
	-- Puts the letters and the logs back on the board for you, as on a new morning.
	NewWork = { Command = "Letters", Text = "New letters" },
	-- Pays you for the letters as if you had posted them all. After that the board has the
	-- logs.
	LettersDone = { Command = "LettersDone", Text = "Letters done" },
}
