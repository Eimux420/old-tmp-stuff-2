--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const PartConfig = require("../PartConfig")

const source = Vide.source

--[[
	What the screen shows: what the player is doing, and the part at hand. The
	rest of the client writes these sources, and the Hud draws them.
]]
local Module = {}

-- Away is for a player who is dead, in a seat or reads a list: nothing shows
-- then, and no key is heard. In a seat, the car has the screen, the keys and the camera.
export type Mode = "OnFoot" | "Carrying" | "Working" | "Away"
export type Way = "Tighten" | "Loosen"

-- Seconds the answer to a press stays: some to notice it, and more for each
-- letter.
const ANSWER_TIME, LETTER_TIME = 1.2, 0.045
-- News comes while the player looks at something else.
const NEWS_TIME = 6

Module.Mode = source("OnFoot" :: Mode)
-- What is carried, or what is worked on.
Module.Title = source("")
Module.Score = source(0)
-- How many bolts the part has, and how many of them are tight.
Module.Bolts = source(0)
Module.TightBolts = source(0)
Module.Tool = source(PartConfig.FirstTool)
-- Which way a finger turns the bolts. A mouse has a button for each.
Module.Way = source("Tighten" :: Way)
-- Whole seconds left to take the last fit back.
Module.UndoLeft = source(0)
Module.CanLiftOff = source(false)
-- How often the player has fitted this kind of part.
Module.Fits = source(0)
-- The kind of part the card is about, or nothing for no card.
Module.CardOf = source("")
-- Whether that one is broken.
Module.IsCardBroken = source(false)
-- Whether it goes right here, so the big button says "Fit".
Module.IsAtPlace = source(false)
-- How much of its second the Tighten all button has been held, from 0 to 1.
Module.AllHeld = source(0)
Module.IsTighteningAll = source(false)
-- Which part here is under another one, and what comes off first.
Module.Blocked = source("")
Module.Message = source("")
-- Whether the message says no
Module.IsRefusal = source(false)

local messageCount = 0

local function show(text: string, seconds: number, isRefusal: boolean)
	messageCount += 1
	local this = messageCount
	Module.IsRefusal(isRefusal)
	Module.Message(text)
	task.delay(seconds, function()
		if this == messageCount then
			Module.Message("")
		end
	end)
end

--[[
	Answers a press, for long enough to read it. One message shows at a time.
]]
function Module:Say(text: string)
	show(text, ANSWER_TIME + #text * LETTER_TIME, false)
end

--[[
	The same for a press that does nothing.
]]
function Module:Refuse(why: string)
	show(why, ANSWER_TIME + #why * LETTER_TIME, true)
end

--[[
	Tells the player something new, which stays longer.
]]
function Module:Announce(text: string)
	show(text, NEWS_TIME, false)
end

-- Read like the sources above. It follows from Fits.
function Module.CanTightenAll(): boolean
	return Module.Fits() >= PartConfig.FitsForAll
end

--[[
	What comes before Tighten all, for the small line on its button.
]]
function Module.lockedWords(): string
	local fits = Module.Fits()
	local left = PartConfig.FitsForAll - fits
	return if fits == 0 then `first fit {left} of these` else `first fit {left} more`
end

--[[
	The same for a press on it, where more words have room.
]]
function Module.lockedAnswer(): string
	local fits = Module.Fits()
	local left = PartConfig.FitsForAll - fits
	return `First fit {left}{if fits == 0 then "" else " more"} of these yourself`
end

--[[
	Whether the player has tightened all there is, and only the way back is left. Who
	opens a tight part wants to loosen it, so that is not done yet.
]]
function Module.IsDone(): boolean
	local bolts = Module.Bolts()
	return Module.Way() == "Tighten" and bolts > 0 and Module.TightBolts() == bolts
end

--[[
	The small line under the name of the part.
]]
function Module.tightWords(): string
	local bolts = Module.Bolts()
	if bolts == 0 then
		return "no bolts"
	end
	local tight = Module.TightBolts()
	return if tight == bolts then "all tight" else `{tight} of {bolts} tight`
end

return Module
