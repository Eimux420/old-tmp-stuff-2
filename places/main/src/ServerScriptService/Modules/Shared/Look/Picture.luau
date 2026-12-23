--!strict

const Sheet = require("./Sheet")
const SheetLoad = require("./SheetLoad")
const Theme = require("../Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	One of our small pictures as the background of what it lies in, such as an
	envelope or a thermometer.
]]
local Module = {}

-- What stands there until the sheet has loaded, so that words are never on nothing
const PLAIN: { [string]: Color3? } = {
	Bag = Color3.fromRGB(44, 47, 31),
	Envelope = Theme.Envelope,
	Page = Theme.Page,
	PageSmall = Theme.Page,
	Thermometer = Theme.Page,
}

--[[
	Gives the colour of that plain block, or nil for a picture without words on it.
]]
function Module.plainColour(name: Sheet.Name): Color3?
	return PLAIN[name]
end

--[[
	A component. It fills its parent, and its shadow reaches a little further.
]]
function Module.picture(name: Sheet.Name): Instance
	local size, picture = Sheet.sizeOf(name), Sheet.Pictures[name]
	local x, y = picture.Edge / size.X, picture.Edge / size.Y
	return create("ImageLabel")({
		Name = name,
		Position = UDim2.fromScale(-x, -y),
		Size = UDim2.fromScale(1 + 2 * x, 1 + 2 * y),
		ZIndex = 0,
		BackgroundColor3 = PLAIN[name],
		BackgroundTransparency = if PLAIN[name] then SheetLoad.plain else 1,
		BorderSizePixel = 0,
		Sheet.show(name),
	} :: any)
end

return Module
