--!strict

const Sheet = require("./Sheet")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	One of our small pictures as the background of what it lies in, such as an
	envelope or a thermometer.
]]
local Module = {}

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
		Sheet.show(name),
	} :: any)
end

return Module
