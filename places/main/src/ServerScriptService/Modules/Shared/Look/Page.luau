--!strict

const Picture = require("./Picture")
const Sheet = require("./Sheet")
const Theme = require("../Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	A page of Halvor's notepad as the background of what it lies in, and his writing
	on its lines.
]]
local Module = {}

--[[
	The size a page is drawn for, and that of the small one with one line on it.
]]
Module.Size = Sheet.sizeOf("Page")
Module.SmallSize = Sheet.sizeOf("PageSmall")

-- The printed lines: how far apart they are, how many there are, and where the
-- writing on the first one starts. The red margin is left of it.
const LINE, LINES = 24, 5
const LEFT, TOP, RIGHT = 38, 18, 6
-- How high one line of Theme.Hand is, for each unit of its size
const HAND_HEIGHT = 1.355

--[[
	A component. It fills its parent, and its shadow reaches a little further.
]]
function Module.page(isSmall: boolean?): Instance
	return Picture.picture(if isSmall then "PageSmall" else "Page")
end

--[[
	A component, handwriting on the lines of a page with Page.Size, from the line
	with this number on. size is at most 19, or the lines touch each other.
]]
function Module.writing(text: () -> string, size: number, from: number?): Instance
	const first = (from or 1) - 1
	return create("TextLabel")({
		Name = "Writing",
		Position = UDim2.fromOffset(LEFT, TOP + first * LINE),
		Size = UDim2.new(1, -LEFT - RIGHT, 0, (LINES - first) * LINE),
		BackgroundTransparency = 1,
		Font = Theme.Hand,
		LineHeight = LINE / (HAND_HEIGHT * size),
		Text = text,
		TextColor3 = Theme.PenBlue,
		TextSize = size,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	} :: any)
end

return Module
