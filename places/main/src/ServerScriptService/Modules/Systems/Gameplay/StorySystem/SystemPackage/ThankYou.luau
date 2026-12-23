--!strict

--[[
	What the thank-you card says. It comes once in the life of a farm, when its
	owner gets out of the Kettu while the dashboard glows. It is from us who make
	the game, and not from Halvor.
]]
local Module = {}

const THANKS = "Thank you for playing!"
const SAVED = "Your farm is saved, so you can stop here."

-- By the id that a player's device gets in place of a note's
const LINES: { [string]: { string }? } = {
	thanks_saved_engine = { THANKS, SAVED, "Or play on: the engine is next." },
	thanks_engine = { THANKS, "If you play on, the engine is next." },
	thanks_saved = { THANKS, SAVED },
	thanks = { THANKS },
}

--[[
	The id of the card that says only what is true: that the farm is saved, unless
	the game knows that it isn't, and that the engine is next, unless it is built.
]]
function Module.idFor(isSaved: boolean, isEngineNext: boolean): string
	return `thanks{if isSaved then "_saved" else ""}{if isEngineNext then "_engine" else ""}`
end

--[[
	The lines of the card with this id, or nil for one of Halvor's notes.
]]
function Module.linesOf(id: string): { string }?
	return LINES[id]
end

return Module
