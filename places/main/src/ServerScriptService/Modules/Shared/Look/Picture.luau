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
	A component, a plain block in the colour of that picture until the sheet has
	loaded. It is a little smaller, because the picture has a shadow.
]]
function Module.plain(name: Sheet.Name): () -> Instance?
	const colour = PLAIN[name]
	return Vide.show(function()
		return colour ~= nil and not SheetLoad.isLoaded()
	end, function()
		return create("Frame")({
			Name = "Plain",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.96, 0.96),
			BackgroundColor3 = colour,
			BorderSizePixel = 0,
		} :: any)
	end) :: any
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
		Sheet.show(name) :: any,
		Module.plain(name),
	} :: any)
end

return Module
