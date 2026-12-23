--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Tape = require("./Tape")
const Theme = require("../Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	A strip of cream tape with one line of news in the middle of the screen, which
	goes by itself. It is as wide as its words, and takes no taps.
]]
local Module = {}

export type Spec = {
	Name: string,
	-- The middle of its upper edge, from the top of its parent
	Down: UDim,
	Text: () -> string,
	IsShown: () -> boolean,
}

const TURN, SIZE = -1, 21
const WIDEST = 520
-- Room for the torn ends
const SIDE, ABOVE = 22, 7

--[[
	A component. It is as wide as its parent, so that a long line has room.
]]
function Module.tapeNote(spec: Spec): Instance
	local room = source(WIDEST)
	return create("Frame")({
		Name = spec.Name,
		Position = UDim2.new(UDim.new(0, 0), spec.Down),
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = spec.IsShown,
		Vide.changed("AbsoluteSize", function(size: Vector2)
			room(size.X / Vide.untrack(Screen.scale))
		end),
		create("UIListLayout")({ HorizontalAlignment = Enum.HorizontalAlignment.Center }),
		-- Roblox draws nothing turned that lies in a list itself.
		create("Frame")({
			Name = "Middle",
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			create("Frame")({
				Name = "Strip",
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				Rotation = TURN,
				Tape.tape({
					Kind = function()
						return "Cream" :: Tape.Kind
					end,
				}),
				create("TextLabel")({
					Name = "Words",
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					Font = Theme.Hand,
					Text = spec.Text,
					TextColor3 = Theme.Ink,
					TextSize = SIZE,
					TextWrapped = true,
					create("UISizeConstraint")({
						MaxSize = function()
							return Vector2.new(math.min(room(), WIDEST), math.huge)
						end,
					}),
					create("UIPadding")({
						PaddingTop = UDim.new(0, ABOVE),
						PaddingBottom = UDim.new(0, ABOVE),
						PaddingLeft = UDim.new(0, SIDE),
						PaddingRight = UDim.new(0, SIDE),
					}),
				} :: any),
			} :: any),
		} :: any),
	} :: any)
end

return Module
