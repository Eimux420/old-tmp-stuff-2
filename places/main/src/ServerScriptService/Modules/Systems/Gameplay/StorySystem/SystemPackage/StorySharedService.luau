--!strict

--[[
	What the server tells a player's device about Halvor's notes. It stands in
	attributes on the player, because every player sees the goal of their own farm.
]]
return table.freeze({
	-- The id of the note that hangs there now
	NoteAttribute = "StoryNote",
	-- The line on the screen, or nil when nothing is left to do
	LineAttribute = "StoryLine",
	-- The second line below it, or nil for none. Only a new player has one.
	MoreAttribute = "StoryMore",
	-- How often the player read a paper or got the thank-you card. The card opens when
	-- it goes up.
	ReadsAttribute = "StoryReads",
	-- The id of the note on the paper they read last, which can hang on another farm,
	-- or that of the thank-you card (ThankYou). It is set before ReadsAttribute goes up.
	PaperAttribute = "StoryPaper",
})
