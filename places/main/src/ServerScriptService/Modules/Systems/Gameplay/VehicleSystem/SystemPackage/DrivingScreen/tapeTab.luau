--!strict

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const PenRing = require("@game/ServerScriptService/Modules/Shared/Look/PenRing")
const ScreenFacts = require("../ScreenFacts")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

const SIZE = Vector2.new(80, 62)
-- On a phone every bit of the windscreen counts. A thumb needs 44.
const SMALL_SIZE = Vector2.new(60, 50)
const TURN = 1.5
const ICON, SMALL_ICON = 26, 24
const WORD, SMALL_WORD = 15, 12.5
const PRESSED_SCALE, PRESSED_DARK = 0.96, 0.18

export type Props = {
	Name: string,
	Icon: Icon.Name | () -> Icon.Name,
	Text: string | () -> string,
	LayoutOrder: number,
	Keys: KeyHint.Keys?,
	Visible: (() -> boolean)?,
	-- Whether it isn't possible now, which grey tape and a lock show
	IsLocked: (() -> boolean)?,
	-- Whether it is switched on, which the red pen shows
	IsOn: (() -> boolean)?,
	Activated: (() -> ())?,
	InputBegan: ((input: InputObject) -> ())?,
}

local function isSmall(): boolean
	return ScreenFacts.isTouch() or ScreenFacts.isNarrow()
end

--[[
	A piece of cream tape at the top of the screen, with a sign, a word and the key
	that does the same.
]]
local function tapeTab(props: Props): TextButton
	local isPressed = source(false)
	local function isLocked(): boolean
		return props.IsLocked ~= nil and props.IsLocked()
	end
	local function sign(): Icon.Name
		local icon = props.Icon
		return if type(icon) == "function" then icon() else icon :: Icon.Name
	end
	local function kind(): Tape.Kind
		return if isLocked() then "Grey" else "Cream"
	end
	local function ink(): Color3
		return Tape.wordsOn(kind())
	end
	local button = create("TextButton")({
		Name = props.Name,
		LayoutOrder = props.LayoutOrder,
		Size = function()
			local size = if isSmall() then SMALL_SIZE else SIZE
			return UDim2.fromOffset(size.X, size.Y)
		end,
		Visible = props.Visible or true,
		BackgroundTransparency = 1,
		Text = "",
		Activated = props.Activated,
		InputBegan = props.InputBegan,

		-- The row of buttons is a list, and Roblox draws nothing in one turned.
		create("Frame")({
			Name = "Turned",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Rotation = if props.LayoutOrder % 2 == 0 then TURN else -TURN,

			create("UIScale")({
				Scale = function()
					return if isPressed() then PRESSED_SCALE else 1
				end,
			}),
			Tape.tape({
				Kind = kind,
				IsSquare = true,
				Dark = function()
					return if isPressed() then PRESSED_DARK else 0
				end,
			}),
			create("Frame")({
				Name = "Signs",
				Position = UDim2.fromScale(0, 0.08),
				Size = UDim2.fromScale(1, 0.52),
				BackgroundTransparency = 1,

				create("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 4),
				}),
				Icon.icon({
					Icon = function()
						return if isLocked() then "Lock" else sign()
					end,
					Colour = ink,
					Size = function()
						return if isSmall() then SMALL_ICON else ICON
					end,
				}),
				if props.Keys then KeyHint.keyHint(props.Keys, nil, true) else nil,
			} :: any),
			create("TextLabel")({
				Name = "Word",
				Position = UDim2.fromScale(0, 0.6),
				Size = UDim2.fromScale(1, 0.32),
				BackgroundTransparency = 1,
				Font = Theme.Marker,
				Text = props.Text,
				TextColor3 = ink,
				TextSize = function()
					return if isSmall() then SMALL_WORD else WORD
				end,
			}),
			if props.IsOn then PenRing.penRing(props.IsOn) else nil,
		} :: any),
	} :: any) :: TextButton
	button:GetPropertyChangedSignal("GuiState"):Connect(function()
		isPressed(button.GuiState == Enum.GuiState.Press)
	end)
	return button
end

return tapeTab
