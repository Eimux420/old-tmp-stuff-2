--!strict

const Sheet = require("./Sheet")
const SheetLoad = require("./SheetLoad")
const Theme = require("../Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	The ring somebody has drawn with a red pen around what is picked or switched on.
]]
local Module = {}

-- How far it reaches over the thing on each side
const OVER = 5

--[[
	A component. It goes around its parent while isShown says so. Until the picture
	has loaded it is a plain red line.
]]
function Module.penRing(isShown: () -> boolean): Instance
	return create("ImageLabel")({
		Name = "PenRing",
		Position = UDim2.fromOffset(-OVER, -OVER),
		Size = UDim2.new(1, 2 * OVER, 1, 2 * OVER),
		ZIndex = 5,
		Visible = isShown,
		BackgroundTransparency = 1,
		Sheet.show("PenRing"),
		create("UIStroke")({
			Color = Theme.RedPen,
			Thickness = 3,
			Enabled = function()
				return not SheetLoad.isLoaded()
			end,
		}),
	} :: any)
end

return Module
