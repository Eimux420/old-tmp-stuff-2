--!strict

--[[
	Where the start helper's strips and words stand. A warning in a car starts at a
	third of the screen's height, and the dials begin a little below the middle.
	Between the two there is only room on a large screen. On a small one the helper
	stands at the top, between the choke and the buttons.
]]
local Module = {}

-- The bottom of the helper, in parts of the height, when it stands over the dials
Module.Bottom = 0.63
-- The top of the helper, in units, when it stands at the top
Module.Top = 4
-- On a phone: the height of a strip, what its turned tape adds to the row, the room
-- below it, and the height of the words
Module.PhoneStrip, Module.PhoneEdges, Module.PhoneGap, Module.PhoneWords = 46, 4, 0, 32

-- With less height a warning would lie over the strips above the dials.
const LEAST_HEIGHT = 640
-- With less width the strips with two words each would lie over the buttons at the
-- right, which are wider when they show keys.
const LEAST_WIDTH, LEAST_WIDTH_WITH_KEYS = 702, 770
-- With less width than this, such as on a small phone with a notch, even the strips
-- with one word would lie over Lights and View.
const LEAST_WIDTH_FOR_ROW = 568

-- Whether it stands at the top. The height is the one below Roblox's own bar.
function Module.isAtTop(isPhone: boolean, height: number): boolean
	return isPhone or height < LEAST_HEIGHT
end

-- Whether the row of buttons has room only for the way out while the strips are there.
function Module.isRowShort(isPhone: boolean, width: number): boolean
	return isPhone and width < LEAST_WIDTH_FOR_ROW
end

-- Whether the strips have only their sign and one word.
function Module.isCompact(isPhone: boolean, width: number, isTouch: boolean): boolean
	return isPhone and width < (if isTouch then LEAST_WIDTH else LEAST_WIDTH_WITH_KEYS)
end

return Module
