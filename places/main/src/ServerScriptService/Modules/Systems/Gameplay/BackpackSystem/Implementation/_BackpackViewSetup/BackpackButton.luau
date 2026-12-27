--!strict

const BackpackClientService = require("../../SystemPackage/BackpackClientService")
const FoodCatalog = require("../../SystemPackage/FoodCatalog")
const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	The piece of tape that opens the backpack and closes it again.
]]
local Module = {}

Module.Size = Vector2.new(76, 60)

const TURN = 1.5
const ICON, WORD_SIZE = 26, 15
const PRESSED_SCALE, PRESSED_DARK = 0.96, 0.18

export type Spec = {
	-- Where its top right corner is
	Position: UDim2,
	Keys: KeyHint.Keys,
	IsShown: () -> boolean,
	IsOpen: () -> boolean,
	Press: () -> (),
}

local function word(isOpen: boolean): string
	const food = FoodCatalog.getById(BackpackClientService.Eating() or "")
	if food then
		return FoodCatalog.doingWith(food)
	end
	return if isOpen then "Close" else "Bag"
end

local function ink(): Color3
	return Theme.Ink
end

--[[
	A component.
]]
function Module.backpackButton(spec: Spec): Instance
	const isPressed = source(false)
	const button = create("TextButton")({
		Name = "Backpack",
		AnchorPoint = Vector2.new(1, 0),
		Position = spec.Position,
		Size = UDim2.fromOffset(Module.Size.X, Module.Size.Y),
		BackgroundTransparency = 1,
		Rotation = TURN,
		Visible = spec.IsShown,
		Text = "",
		-- The gamepad has a button of its own for it.
		Selectable = false,
		-- In first person the mouse is locked, and a visible Modal button frees it.
		Modal = spec.IsOpen,
		Activated = spec.Press,
		create("UIScale")({
			Scale = function()
				return if isPressed() then PRESSED_SCALE else 1
			end,
		}),
		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
			IsSquare = true,
			Dark = function()
				return if isPressed() then PRESSED_DARK else 0
			end,
		}),
		create("Frame")({
			Name = "Signs",
			Position = UDim2.fromOffset(0, 6),
			Size = UDim2.new(1, 0, 0, 30),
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
					return if spec.IsOpen() then "Cross" else "Bag"
				end,
				Colour = ink,
				Size = ICON,
			}),
			KeyHint.keyHint(spec.Keys, nil, true),
		} :: any),
		create("TextLabel")({
			Name = "Word",
			Position = UDim2.fromOffset(0, 36),
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Font = Theme.Marker,
			Text = function()
				return word(spec.IsOpen())
			end,
			TextColor3 = Theme.Ink,
			TextSize = WORD_SIZE,
		} :: any),
	} :: any) :: TextButton
	button:GetPropertyChangedSignal("GuiState"):Connect(function()
		isPressed(button.GuiState == Enum.GuiState.Press)
	end)
	ScreenThings.add("Bag", button)
	return button
end

return Module
