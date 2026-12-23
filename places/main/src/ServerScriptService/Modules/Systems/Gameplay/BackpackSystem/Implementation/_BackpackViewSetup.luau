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
	The button Food, which stands under Note, and the list of what the player has
	with them. One tap on a food eats it. The list stands at the side and stops
	nobody from walking.
]]
local Module = {}

const NAME = "Backpack"
const BUTTON = Vector2.new(92, Theme.Finger)
-- How high the button View is at most, which stands above Note: under a finger,
-- and else
const VIEW_FINGER, VIEW = 70, 48
const LIST_WIDTH = 236
const HEAD = 30
const ROW = Theme.Finger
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

-- Its top, in units: under View and Note
local function top(): number
	local above = if Screen.isTouch() then VIEW_FINGER else VIEW
	return Theme.Edge + above + Theme.Gap + Theme.Finger + Theme.Gap
end

local function openButton(): Instance
	return create("TextButton")({
		Name = "Food",
		AnchorPoint = Vector2.new(1, 0),
		Position = function()
			return UDim2.new(1, -Theme.Edge, 0, top())
		end,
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
	local panel = create("Frame")({
		Name = "List",
		AnchorPoint = Vector2.new(1, 0),
		-- Beside the button, and as high as the screen allows
		Position = UDim2.new(1, -Theme.Edge - BUTTON.X - Theme.Gap, 0, Theme.Edge),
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
	} :: any) :: GuiObject
	for order, food in FoodCatalog.List do
		row(food, order + 2).Parent = panel
	end
	return panel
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
		return create("ScreenGui")({
			Name = NAME,
			ResetOnSpawn = false,
			DisplayOrder = 7,
			Enabled = isOnFoot,
			create("UIScale")({ Scale = Screen.scale }),
			openButton(),
			listed,
		} :: any)
	end, Players.LocalPlayer:WaitForChild("PlayerGui"))
end

return Module
