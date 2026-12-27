--!strict

const BackpackClientService = require("../../SystemPackage/BackpackClientService")
const BackpackRules = require("../../SystemPackage/BackpackRules")
const FoodCatalog = require("../../SystemPackage/FoodCatalog")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const ModelPicture = require("@game/ServerScriptService/Modules/Shared/Look/ModelPicture")
const Motion = require("@game/ServerScriptService/Modules/Shared/Look/Motion")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")
const eaten = require("./eaten")

const create, source = Vide.create, Vide.source

--[[
	The strip of tape with a hungry player's food: its picture, "Eat bread" and how much
	of it is left. One tap eats a portion, and the yellow pen fills the tape meanwhile.
]]
local Module = {}

-- In a phone's seat it is as high as the driving screen's buttons beside it, and on
-- foot as high as the button Bag.
const SIZE, ON_PHONE, IN_PHONE_SEAT =
	Vector2.new(164, 60), Vector2.new(110, 60), Vector2.new(110, 50)
const TURN = 1.5
const EDGE, PICTURE, PHONE_PICTURE = 4, 50, 42
const WORD_SIZE, PHONE_WORD_SIZE = 18, 14
const LEFT_SIZE, PHONE_LEFT_SIZE = 18, 15
-- What a key takes at the right
const KEY, KEY_RIGHT = 28, 8
const PRESSED_SCALE, PRESSED_DARK = 0.96, 0.18

export type Spec = {
	-- Where its top right corner is
	Position: () -> UDim2,
	IsInSeat: boolean,
	Keys: KeyHint.Keys,
	-- What a tap eats
	Food: () -> FoodCatalog.Food,
	Press: () -> (),
}

type LineSpec = {
	Name: string,
	-- Where it is, in parts of the height
	Top: number,
	Height: number,
	Font: Enum.Font,
	TextSize: () -> number,
	Text: () -> string,
}

--[[
	How large it is, in units.
]]
function Module.size(isInSeat: boolean): Vector2
	if not Screen.isPhone() then
		return SIZE
	end
	const size = if isInSeat then IN_PHONE_SEAT else ON_PHONE
	-- A small window on a computer has the key on it as well.
	return if Screen.isTouch() then size else size + Vector2.new(KEY + KEY_RIGHT - EDGE, 0)
end

local function pictureSize(): number
	return if Screen.isPhone() then PHONE_PICTURE else PICTURE
end

local function picture(food: () -> FoodCatalog.Food): Instance
	const pictures: { [string]: () -> Instance } = {}
	for _, one in FoodCatalog.List do
		pictures[one.Id] = function()
			return ModelPicture.picture(one.Id)
		end
	end
	return create("Frame")({
		Name = "Food",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, EDGE, 0.5, 0),
		Size = function()
			return UDim2.fromOffset(pictureSize(), pictureSize())
		end,
		BackgroundTransparency = 1,
		Vide.switch(function()
			return food().Id
		end)(pictures),
	} :: any)
end

local function line(spec: LineSpec): Instance
	return create("TextLabel")({
		Name = spec.Name,
		Position = function()
			return UDim2.new(0, EDGE + pictureSize() + 3, spec.Top, 0)
		end,
		Size = function()
			local right = if Screen.isTouch() then EDGE else KEY + KEY_RIGHT
			return UDim2.new(1, -EDGE - pictureSize() - 3 - right, spec.Height, 0)
		end,
		BackgroundTransparency = 1,
		Font = spec.Font,
		Text = spec.Text,
		TextColor3 = Theme.Ink,
		TextSize = spec.TextSize,
		TextXAlignment = Enum.TextXAlignment.Left,
	} :: any)
end

--[[
	A component. It is there as long as there is something to eat.
]]
function Module.foodButton(spec: Spec): Instance
	const isPressed = source(false)
	local function inMouth(): FoodCatalog.Food?
		return FoodCatalog.getById(BackpackClientService.Eating() or "")
	end
	const comes = Instance.new("UIScale")
	const button = create("TextButton")({
		Name = "EatFood",
		AnchorPoint = Vector2.new(1, 0),
		Position = spec.Position,
		Size = function()
			const size = Module.size(spec.IsInSeat)
			return UDim2.fromOffset(size.X, size.Y)
		end,
		BackgroundTransparency = 1,
		Text = "",
		-- The gamepad has a button of its own for it.
		Selectable = false,
		Activated = spec.Press,
		-- It ends with this button. A new one is built each time the food shows again.
		Vide.changed("GuiState", function(state: Enum.GuiState)
			isPressed(state == Enum.GuiState.Press)
		end),
		comes :: Instance,
		create("Frame")({
			Name = "Strip",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			create("UIScale")({
				Scale = function()
					return if isPressed() then PRESSED_SCALE else 1
				end,
			}),
			Tape.tape({
				Kind = function()
					return "Cream" :: Tape.Kind
				end,
				Dark = function()
					return if isPressed() then PRESSED_DARK else 0
				end,
				Filled = eaten(function()
					return inMouth() ~= nil
				end),
			}),
			picture(spec.Food),
			line({
				Name = "Word",
				Top = 0.12,
				Height = 0.42,
				Font = Theme.Marker,
				TextSize = function()
					return if Screen.isPhone() then PHONE_WORD_SIZE else WORD_SIZE
				end,
				Text = function()
					const now = inMouth()
					return if now
						then FoodCatalog.doingWith(now)
						else `Eat {FoodCatalog.shortOf(spec.Food())}`
				end,
			}),
			line({
				Name = "Left",
				Top = 0.52,
				Height = 0.36,
				Font = Theme.Hand,
				TextSize = function()
					return if Screen.isPhone() then PHONE_LEFT_SIZE else LEFT_SIZE
				end,
				Text = function()
					const food = spec.Food()
					const count = BackpackRules.count(BackpackClientService.Contents(), food.Id)
					return FoodCatalog.leftOf(food, count)
				end,
			}),
			create("Frame")({
				Name = "Keys",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -KEY_RIGHT, 0.5, 0),
				Size = UDim2.fromOffset(KEY, KEY),
				BackgroundTransparency = 1,
				KeyHint.keyHint(spec.Keys, nil, true),
			} :: any),
		} :: any),
	} :: any) :: TextButton
	Motion.pressOn(button, comes, TURN)
	return button
end

return Module
