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
Module.State = source("")
Module.Score = source(0)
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
-- How much of its second the Tighten all button has been held, from 0 to 1.
Module.AllHeld = source(0)
Module.IsTighteningAll = source(false)
-- Which part here is under another one, and what comes off first.
Module.Blocked = source("")
Module.Message = source("")

local messageCount = 0

local function show(text: string, seconds: number)
	messageCount += 1
	local this = messageCount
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
	show(text, ANSWER_TIME + #text * LETTER_TIME)
end

--[[
	Tells the player something new, which stays longer.
]]
function Module:Announce(text: string)
	show(text, NEWS_TIME)
end

-- Read like the sources above. It follows from Fits.
function Module.CanTightenAll(): boolean
	return Module.Fits() >= PartConfig.FitsForAll
end

return Module
