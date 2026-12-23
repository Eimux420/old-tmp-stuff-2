--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

export type Props = {
	Name: string,
	Order: number,
	-- In %, or nil until the server has said it
	Value: () -> number?,
	Colour: () -> Color3,
	-- What stands above the bar
	Icon: { Instance },
}

const INSET = 5
const BAR_HEIGHT = 8

--[[
	One of the small bars at the top left, as wide as a finger: a picture, and how
	full it is.
]]
return function(props: Props): Instance
	return create("Frame")({
		Name = props.Name,
		LayoutOrder = props.Order,
		Size = UDim2.fromOffset(Theme.Finger, Theme.Finger),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = function()
			return Screen.seeThrough(Theme.PanelTransparency)
		end,
		Visible = function()
			return props.Value() ~= nil
		end,
		create("UICorner")({ CornerRadius = Theme.Corner }),
		props.Icon,
		create("Frame")({
			Name = "Bar",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -INSET),
			Size = UDim2.new(1, -2 * INSET, 0, BAR_HEIGHT),
			BackgroundColor3 = Theme.Raised,
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			create("Frame")({
				Name = "Fill",
				Size = function()
					return UDim2.fromScale((props.Value() or 0) / 100, 1)
				end,
				BackgroundColor3 = props.Colour,
				create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			} :: any),
		} :: any),
	} :: any)
end
