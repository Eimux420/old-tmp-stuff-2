--!strict

const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	The strips of tape on the thank-you card, one for each line. On a page of the
	notepad it would look as if Halvor wrote it.
]]
local Module = {}

export type Strip = {
	Font: Enum.Font,
	TextSize: number,
	Height: number,
	-- Its middle, from the middle of the card's upper edge
	Middle: Vector2,
	-- In degrees, on a card that is turned itself
	Turn: number,
}

--[[
	The size of the card and what lies on it, in units. It fits on a phone of
	568 x 320 pixels, below Roblox's own bar.
]]
Module.Size = Vector2.new(380, 186)
Module.Strips = {
	{ Font = Theme.Marker, TextSize = 36, Height = 56, Middle = Vector2.new(-22, 38), Turn = 1 },
	{ Font = Theme.Hand, TextSize = 28, Height = 46, Middle = Vector2.new(0, 98), Turn = 3 },
	{ Font = Theme.Hand, TextSize = 28, Height = 46, Middle = Vector2.new(30, 151), Turn = 1 },
} :: { Strip }

-- Room for the torn ends
const SIDE = 22

-- As wide as its words, and gone while there are none
local function strip(look: Strip, line: () -> string?): Instance
	return create("Frame")({
		Name = "Strip",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, look.Middle.X, 0, look.Middle.Y),
		Size = UDim2.fromOffset(0, look.Height),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Rotation = look.Turn,
		Visible = function()
			return line() ~= nil
		end,
		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
		}),
		create("TextLabel")({
			Name = "Words",
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Font = look.Font,
			Text = function()
				return line() or ""
			end,
			TextColor3 = Theme.Ink,
			TextSize = look.TextSize,
			create("UIPadding")({
				PaddingLeft = UDim.new(0, SIDE),
				PaddingRight = UDim.new(0, SIDE),
			}),
		} :: any),
	} :: any)
end

--[[
	Components, the strips for the lines that there are now. With nil there are none.
]]
function Module.strips(lines: () -> { string }?): { Instance }
	local all: { Instance } = {}
	for number, look in Module.Strips do
		const made = strip(look, function()
			const now = lines()
			return if now then now[number] else nil
		end)
		table.insert(all, made)
	end
	return all
end

return Module
