--!strict

const Picture = require("./Picture")
const Sheet = require("./Sheet")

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
	return Picture.picture(if isSmall then "PageSmall" else "Page")
end

return Module
