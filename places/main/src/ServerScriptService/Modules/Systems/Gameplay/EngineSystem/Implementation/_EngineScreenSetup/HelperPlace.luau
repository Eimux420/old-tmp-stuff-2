--!strict

--[[
	Where the start helper's strips and words stand. A warning in a car starts at a
	third of the screen's height, and the dials begin a little below the middle.
	Between the two there is only room on a large screen. On a small one the helper
	stands at the top, between the choke and the buttons.
]]
local Module = {}

export type Strips = "NameAndWord" | "OneWord" | "Signs"

-- From the edges of the screen to the controls
Module.Edge = 16
-- The bottom of the helper, in parts of the height, when it stands over the dials
Module.Bottom = 0.63
-- The top of the helper, in units, when it stands at the top
Module.Top = 4
-- On a phone: the height of a strip, what its turned tape adds to the row, the room
-- below it, and the height of the words
Module.PhoneStrip, Module.PhoneEdges, Module.PhoneGap, Module.PhoneWords = 46, 4, 0, 32
-- On a phone: the width of the choke, where the helper starts beside it, the width of a
-- strip, and the room between two strips
Module.PhoneChoke = 92
Module.PhoneLeft = Module.Edge + Module.PhoneChoke + 6
Module.PhoneWidths = { NameAndWord = 124, OneWord = 78, Signs = 45 } :: { [Strips]: number }
Module.StripGap = 6

-- With less height a warning would lie over the strips above the dials.
const LEAST_HEIGHT = 640
-- With less width the strips would lie over the buttons at the right, which are wider
-- when they show keys.
const TWO_WORDS_WIDTH, TWO_WORDS_WIDTH_WITH_KEYS, ONE_WORD_WIDTH = 704, 770, 566
-- A longer line is hard to read.
const WIDEST_CAPTION = 380

-- Whether it stands at the top. The height is the one below Roblox's own bar.
function Module.isAtTop(isPhone: boolean, height: number): boolean
	return isPhone or height < LEAST_HEIGHT
end

--[[
	What fits on each strip: its name and a word, only the word, or only the signs. The
	width is what is free between the notches of a phone.
]]
function Module.stripsFor(isPhone: boolean, width: number, isTouch: boolean): Strips
	local twoWords = if isTouch then TWO_WORDS_WIDTH else TWO_WORDS_WIDTH_WITH_KEYS
	if not isPhone or width >= twoWords then
		return "NameAndWord"
	end
	return if width >= ONE_WORD_WIDTH then "OneWord" else "Signs"
end

-- How wide the caption can get on a phone with this much between its notches
function Module.captionWidth(width: number): number
	return math.min(WIDEST_CAPTION, width - Module.PhoneLeft - Module.Edge)
end

return Module
