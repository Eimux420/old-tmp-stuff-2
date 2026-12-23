--!strict

const Sheet = require("./Sheet")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	A page of Halvor's notepad as the background of what it lies in. The page keeps
	its lines, so what uses it writes 24 units a line in Theme.Hand.
]]
local Module = {}

--[[
	The size a page is drawn for, and that of the small one with one line on it.
]]
Module.Size = Sheet.sizeOf("Page")
Module.SmallSize = Sheet.sizeOf("PageSmall")

--[[
	A component. It fills its parent, and its shadow reaches a little further.
]]
function Module.page(isSmall: boolean?): Instance
	local name: Sheet.Name = if isSmall then "PageSmall" else "Page"
	local size, picture = Sheet.sizeOf(name), Sheet.Pictures[name]
	local x, y = picture.Edge / size.X, picture.Edge / size.Y
	return create("ImageLabel")({
		Name = "Page",
		Position = UDim2.fromScale(-x, -y),
		Size = UDim2.fromScale(1 + 2 * x, 1 + 2 * y),
		ZIndex = 0,
		Sheet.show(name),
	} :: any)
end

return Module
