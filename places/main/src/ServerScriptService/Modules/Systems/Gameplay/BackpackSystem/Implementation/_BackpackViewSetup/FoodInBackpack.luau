--!strict

const TweenService = game:GetService("TweenService")

const BackpackClientService = require("../../SystemPackage/BackpackClientService")
const BackpackRules = require("../../SystemPackage/BackpackRules")
const BackpackSharedService = require("../../SystemPackage/BackpackSharedService")
const BackpackLayout = require("../../SystemPackage/BackpackLayout")
const FoodCatalog = require("../../SystemPackage/FoodCatalog")
const ModelPicture = require("@game/ServerScriptService/Modules/Shared/Look/ModelPicture")
const PenRing = require("@game/ServerScriptService/Modules/Shared/Look/PenRing")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

const EATEN = TweenInfo.new(BackpackSharedService.EatSeconds, Enum.EasingStyle.Linear)
const PICTURE = 72
const NAME = Vector2.new(74, 36)
const COUNT = Vector2.new(36, 26)
const NAME_TURNS, COUNT_TURN = { -2, 1.5, -1, 2 }, 5
const PRESSED_DARK = 0.18

type StripSpec = {
	Name: string,
	Position: UDim2,
	Size: Vector2,
	Turn: number,
	TextSize: number,
	Text: () -> string,
	Dark: (() -> number)?,
	Filled: (() -> number)?,
}

local function strip(spec: StripSpec): Instance
	return create("Frame")({
		Name = spec.Name,
		Position = spec.Position,
		Size = UDim2.fromOffset(spec.Size.X, spec.Size.Y),
		BackgroundTransparency = 1,
		Rotation = spec.Turn,
		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
			Dark = spec.Dark,
			Filled = spec.Filled,
		}),
		create("TextLabel")({
			Name = "Words",
			Position = UDim2.fromOffset(4, 0),
			Size = UDim2.new(1, -8, 1, 0),
			BackgroundTransparency = 1,
			Font = Theme.Marker,
			LineHeight = 0.85,
			Text = spec.Text,
			TextColor3 = Theme.Ink,
			TextSize = spec.TextSize,
			TextWrapped = true,
		} :: any),
	} :: any)
end

-- How much of the portion is eaten, from 0 to 1, for as long as the player eats
local function eaten(isEating: () -> boolean): () -> number
	const part = source(0)
	const value = Instance.new("NumberValue")
	value.Changed:Connect(part)
	const tween = TweenService:Create(value, EATEN, { Value = 1 })
	Vide.cleanup(function()
		tween:Destroy()
		value:Destroy()
	end)
	Vide.effect(function()
		tween:Cancel()
		value.Value = 0
		if isEating() then
			tween:Play()
		end
	end)
	return part
end

--[[
	A component, one food in the backpack: the thing itself, how many portions of it are
	left, and its name on tape, which the yellow pen fills while the player eats. A
	tap eats one.
]]
return function(food: FoodCatalog.Food, order: number): Instance
	const isPressed, isChosen = source(false), source(false)
	local function count(): number
		return BackpackRules.count(BackpackClientService.Contents(), food.Id)
	end
	const button = create("TextButton")({
		Name = food.Id,
		LayoutOrder = order,
		Size = UDim2.fromOffset(BackpackLayout.Cell.X, BackpackLayout.Cell.Y),
		BackgroundTransparency = 1,
		Text = "",
		-- The red ring shows it instead.
		SelectionImageObject = create("Frame")({ BackgroundTransparency = 1 }),
		Visible = function()
			return count() > 0
		end,
		Activated = function()
			BackpackClientService:Eat(food.Id)
		end,
		SelectionGained = function()
			isChosen(true)
		end,
		SelectionLost = function()
			isChosen(false)
		end,
		create("Frame")({
			Name = "Food",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(PICTURE, PICTURE),
			BackgroundTransparency = 1,
			ModelPicture.picture(food.Id),
		}),
		strip({
			Name = "Name",
			Position = UDim2.new(0.5, -NAME.X / 2, 1, -NAME.Y - 4),
			Size = NAME,
			Turn = NAME_TURNS[(order - 1) % #NAME_TURNS + 1],
			TextSize = 13,
			Text = function()
				return FoodCatalog.titleOf(food)
			end,
			Dark = function()
				return if isPressed() then PRESSED_DARK else 0
			end,
			Filled = eaten(function()
				return BackpackClientService.Eating() == food.Id
			end),
		}),
		strip({
			Name = "Count",
			Position = UDim2.new(1, -COUNT.X, 0, 0),
			Size = COUNT,
			Turn = COUNT_TURN,
			TextSize = 16,
			Text = function()
				return `×{count()}`
			end,
		}),
		PenRing.penRing(isChosen),
	} :: any) :: TextButton
	button:GetPropertyChangedSignal("GuiState"):Connect(function()
		isPressed(button.GuiState == Enum.GuiState.Press)
	end)
	return button
end
