--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const TweenService = game:GetService("TweenService")

const BackpackClientService = require("../SystemPackage/BackpackClientService")
const BackpackRules = require("../SystemPackage/BackpackRules")
const BackpackSharedService = require("../SystemPackage/BackpackSharedService")
const FoodCatalog = require("../SystemPackage/FoodCatalog")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	The button Food, which stands beside View, and the list of what the player has
	with them. One tap on a food eats it. The list stands at the side and stops
	nobody from walking.
]]
local Module = {}

const NAME = "Backpack"
const BUTTON = Vector2.new(92, Theme.Finger)
const LIST_WIDTH = 236
-- On a phone the warning "Mirja sells food" would lie on the food itself.
const OVER_WARNINGS = 41
const HEAD = 30
const ROW = Theme.Finger
-- Kept free under the list, for putting down and a phone's buttons to jump and run
const BOTTOM = 96
const EATEN = TweenInfo.new(BackpackSharedService.EatSeconds, Enum.EasingStyle.Linear)

const isOpen = source(false)
const isOnFoot = source(false)

local function corner(): Instance
	return create("UICorner")({ CornerRadius = Theme.Corner })
end

local function mealWords(): string
	local food = FoodCatalog.getById(BackpackClientService.Eating() or "")
	return if food and food.IsDrink then "Drinking" else "Eating"
end

local function foodButtonWords(): string
	if BackpackClientService.Eating() then
		return mealWords()
	elseif Screen.isTouch() then
		return "Food"
	end
	return if Screen.isGamepad() then "Food  ◀" else "Food  B"
end

local function openButton(): Instance
	return create("TextButton")({
		Name = "Food",
		AnchorPoint = Vector2.new(1, 0),
		-- View has the corner itself, and is as wide.
		Position = UDim2.new(1, -Theme.Edge - BUTTON.X - Theme.Gap, 0, Theme.Edge),
		Size = UDim2.fromOffset(BUTTON.X, BUTTON.Y),
		BackgroundColor3 = function()
			return if isOpen() then Theme.Pressed else Theme.Panel
		end,
		BackgroundTransparency = function()
			return Screen.seeThrough(Theme.PanelTransparency)
		end,
		Font = Theme.Bold,
		Text = foodButtonWords,
		TextColor3 = Theme.Words,
		TextSize = 18,
		-- The gamepad has a button of its own for it.
		Selectable = false,
		-- In first person the mouse is locked, and a visible Modal button frees it.
		Modal = isOpen,
		Activated = function()
			isOpen(not isOpen())
		end,
		corner(),
	} :: any)
end

local function label(name: string, place: UDim2, size: UDim2, text: () -> string): { [any]: any }
	return {
		Name = name,
		Position = place,
		Size = size,
		BackgroundTransparency = 1,
		Font = Theme.Bold,
		Text = text,
		TextColor3 = Theme.Words,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
end

-- What fills a row from the left for as long as the player eats
local function eaten(isEating: () -> boolean): Instance
	local fill = create("Frame")({
		Name = "Eaten",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Main,
		Visible = isEating,
		corner(),
	} :: any) :: Frame
	local tween = TweenService:Create(fill, EATEN, { Size = UDim2.fromScale(1, 1) })
	Vide.cleanup(function()
		tween:Destroy()
	end)
	Vide.effect(function()
		tween:Cancel()
		fill.Size = UDim2.fromScale(0, 1)
		if isEating() then
			tween:Play()
		end
	end)
	return fill
end

-- One food, with how many portions of it are left. It fills up while the player
-- eats it.
local function row(food: FoodCatalog.Food, order: number): Instance
	local function count(): number
		return BackpackRules.count(BackpackClientService.Contents(), food.Id)
	end
	local function isEating(): boolean
		return BackpackClientService.Eating() == food.Id
	end
	local words = label("Name", UDim2.fromOffset(Theme.Edge, 0), UDim2.new(1, -56, 1, 0), function()
		return FoodCatalog.titleOf(food)
	end)
	local number = label("Count", UDim2.new(1, -46, 0, 0), UDim2.new(0, 36, 1, 0), function()
		return `×{count()}`
	end)
	number.TextXAlignment = Enum.TextXAlignment.Right
	return create("TextButton")({
		Name = food.Id,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, ROW),
		BackgroundColor3 = Theme.Raised,
		ClipsDescendants = true,
		Text = "",
		Visible = function()
			return count() > 0
		end,
		Activated = function()
			BackpackClientService:Eat(food.Id)
		end,
		corner(),
		eaten(isEating),
		create("TextLabel")(words :: any),
		create("TextLabel")(number :: any),
	} :: any)
end

-- As high as its rows, or as the screen has room for. The rest scrolls.
local function rowsHeight(): number
	local contents, rows = BackpackClientService.Contents(), 0
	for _, food in FoodCatalog.List do
		if BackpackRules.count(contents, food.Id) > 0 then
			rows += 1
		end
	end
	local free = (Screen.view().Y - Screen.topBar()) / Screen.scale()
	local above = 2 * Theme.Edge + HEAD + 2 * Theme.Gap
	return math.clamp(rows * (ROW + Theme.Gap) - Theme.Gap, 0, math.max(free - above - BOTTOM, ROW))
end

local function list(): GuiObject
	local function places(): number
		return #BackpackClientService.Contents()
	end
	local head = label("Head", UDim2.new(), UDim2.new(1, 0, 0, HEAD), function()
		return `Backpack  {places()} of {BackpackRules.Places}`
	end)
	head.LayoutOrder = 1
	local empty = label("Empty", UDim2.new(), UDim2.new(1, 0, 0, ROW), function()
		return "Mirja sells food at her shop"
	end)
	empty.LayoutOrder, empty.TextSize, empty.TextColor3 = 2, 16, Theme.Quiet
	empty.Visible = function()
		return places() == 0
	end
	local foods = create("ScrollingFrame")({
		Name = "Foods",
		LayoutOrder = 3,
		Size = function()
			return UDim2.new(1, 0, 0, rowsHeight())
		end,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Visible = function()
			return places() > 0
		end,
		create("UIListLayout")({
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, Theme.Gap),
		}),
	} :: any)
	for order, food in FoodCatalog.List do
		row(food, order).Parent = foods
	end
	return create("Frame")({
		Name = "List",
		AnchorPoint = Vector2.new(1, 0),
		-- Beside the button
		Position = UDim2.new(1, -Theme.Edge - 2 * (BUTTON.X + Theme.Gap), 0, Theme.Edge),
		Size = UDim2.fromOffset(LIST_WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = function()
			return Screen.seeThrough(0.1)
		end,
		-- A tap beside a button goes no further.
		Active = true,
		Visible = isOpen,
		corner(),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, Theme.Edge),
			PaddingRight = UDim.new(0, Theme.Edge),
			PaddingTop = UDim.new(0, Theme.Gap),
			PaddingBottom = UDim.new(0, Theme.Edge),
		}),
		create("UIListLayout")({
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, Theme.Gap),
		}),
		create("TextLabel")(head :: any),
		create("TextLabel")(empty :: any),
		foods,
	} :: any) :: GuiObject
end

-- The big button gives way to the list for as long as it is open.
local function keepButtonOff(listed: GuiObject)
	local function tell()
		local fromRight = Theme.Edge + 2 * (BUTTON.X + Theme.Gap) + LIST_WIDTH + Theme.Gap
		local down = Theme.Edge + listed.AbsoluteSize.Y / Screen.scale() + Theme.Gap
		UseClientService:KeepOff(if isOpen() then Vector2.new(fromRight, down) else Vector2.zero)
	end
	Vide.effect(tell)
	Vide.cleanup(listed:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		Vide.untrack(tell)
	end))
end

-- A gamepad needs one that is chosen, and goes back to the game afterwards.
local function chooseOn(listed: GuiObject)
	Vide.effect(function()
		local count = #BackpackClientService.Contents()
		if isOpen() and Screen.isGamepad() and count > 0 then
			task.defer(function()
				local chosen = GuiService.SelectedObject
				local isGood = chosen and chosen:IsDescendantOf(listed) and chosen.Visible
				if isOpen() and not isGood then
					GuiService:Select(listed)
				end
			end)
			return
		end
		local chosen = GuiService.SelectedObject
		if chosen and chosen:IsDescendantOf(listed) then
			GuiService.SelectedObject = nil
		end
	end)
end

local function addKeys()
	local context = Instance.new("InputContext")
	context.Name = NAME
	context.Priority = 500
	context.Parent = ReplicatedStorage
	local action = Instance.new("InputAction")
	action.Name = "OpenBackpack"
	action.Type = Enum.InputActionType.Bool
	for _, key in { Enum.KeyCode.B, Enum.KeyCode.DPadLeft } do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	action.Pressed:Connect(function()
		isOpen(not isOpen())
	end)
	UseClientService:AddKeys(context, { "Walking", "Carrying" })
end

function Module:Start()
	local function onState()
		local state = UseClientService:GetState()
		isOnFoot(state == "Walking" or state == "Carrying")
		if not isOnFoot() then
			isOpen(false)
		end
	end
	UseClientService.StateChanged:Connect(onState)
	onState()
	addKeys()
	Vide.mount(function()
		local listed = list()
		chooseOn(listed)
		keepButtonOff(listed)
		return create("ScreenGui")({
			Name = NAME,
			ResetOnSpawn = false,
			DisplayOrder = OVER_WARNINGS,
			Enabled = isOnFoot,
			create("UIScale")({ Scale = Screen.scale }),
			openButton(),
			listed,
		} :: any)
	end, Players.LocalPlayer:WaitForChild("PlayerGui"))
end

return Module
