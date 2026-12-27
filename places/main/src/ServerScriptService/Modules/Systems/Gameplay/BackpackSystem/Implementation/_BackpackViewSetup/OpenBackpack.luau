--!strict

const BackpackClientService = require("../../SystemPackage/BackpackClientService")
const BackpackRules = require("../../SystemPackage/BackpackRules")
const BackpackLayout = require("../../SystemPackage/BackpackLayout")
const FoodCatalog = require("../../SystemPackage/FoodCatalog")
const FoodInBackpack = require("./FoodInBackpack")
const Motion = require("@game/ServerScriptService/Modules/Shared/Look/Motion")
const Picture = require("@game/ServerScriptService/Modules/Shared/Look/Picture")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const SheetLoad = require("@game/ServerScriptService/Modules/Shared/Look/SheetLoad")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	The open backpack beside its button, with the food in it.
]]
local Module = {}

-- Kept free under the backpack, for putting down and a phone's buttons to jump and run
const BELOW = 96
-- The drawn backpack keeps its corners and buckles, and the canvas between them grows.
-- In pixels of the sheet.
const CORNERS = Rect.new(98, 60, 228, 140)
-- The picture is smaller than the backpack is drawn here.
const LARGER = 1.6

local function kinds(): number
	const contents = BackpackClientService.Contents()
	local count = 0
	for _, food in FoodCatalog.List do
		if BackpackRules.count(contents, food.Id) > 0 then
			count += 1
		end
	end
	return count
end

local function foodHeight(): number
	const free = (Screen.view().Y - Screen.topBar()) / Screen.scale()
	return BackpackLayout.foodHeight(kinds(), free - Theme.Edge - BELOW)
end

local function canvas(): Instance
	const edge = Sheet.Pictures.Bag.Edge
	return create("ImageLabel")({
		Name = "Canvas",
		Position = UDim2.fromOffset(-edge, -edge),
		Size = UDim2.new(1, 2 * edge, 1, 2 * edge),
		ZIndex = 0,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = CORNERS,
		SliceScale = LARGER / Sheet.PixelsPerUnit,
		BackgroundColor3 = Picture.plainColour("Bag"),
		BackgroundTransparency = SheetLoad.plain,
		BorderSizePixel = 0,
		Sheet.show("Bag"),
	} :: any)
end

local function words(
	name: string,
	font: Enum.Font,
	size: number,
	text: () -> string
): { [any]: any }
	return {
		Name = name,
		BackgroundTransparency = 1,
		Font = font,
		Text = text,
		TextColor3 = Theme.Chalk,
		TextSize = size,
		TextWrapped = true,
	}
end

--[[
	A component. position is where its top right corner is.
]]
function Module.openBackpack(position: UDim2, isOpen: () -> boolean): GuiObject
	local function places(): number
		return #BackpackClientService.Contents()
	end
	const head = words("Head", Theme.Marker, 16, function()
		return `Bag {places()} of {BackpackRules.Places}`
	end)
	head.Position = UDim2.fromOffset(0, 18)
	head.Size = UDim2.new(1, 0, 0, 22)
	const empty = words("Empty", Theme.Hand, 22, function()
		return "Mirja sells food at her shop"
	end)
	empty.Position = UDim2.fromOffset(BackpackLayout.Side + 8, BackpackLayout.Top)
	empty.Size =
		UDim2.new(1, -2 * (BackpackLayout.Side + 8), 1, -BackpackLayout.Top - BackpackLayout.Bottom)
	empty.Visible = function()
		return places() == 0
	end
	const foods = create("ScrollingFrame")({
		Name = "Foods",
		Position = UDim2.fromOffset(BackpackLayout.Side, BackpackLayout.Top),
		Size = UDim2.new(
			1,
			-2 * BackpackLayout.Side,
			1,
			-BackpackLayout.Top - BackpackLayout.Bottom
		),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		-- What is turned is never cut off, so nothing may be over the edge.
		ScrollBarImageColor3 = Theme.Chalk,
		Visible = function()
			return places() > 0
		end,
		create("UIGridLayout")({
			CellSize = UDim2.fromOffset(BackpackLayout.Cell.X, BackpackLayout.Cell.Y),
			CellPadding = UDim2.new(),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	} :: any)
	for order, food in FoodCatalog.List do
		FoodInBackpack(food, order).Parent = foods
	end
	-- For who has to learn to eat
	Vide.effect(function()
		const first = BackpackRules.firstMeal(BackpackClientService.Contents())
		if first then
			ScreenThings.add("Food", foods:FindFirstChild(first) :: GuiObject)
		end
	end)
	const scale = Instance.new("UIScale")
	const satchel = create("Frame")({
		Name = "Satchel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		scale :: Instance,
		canvas(),
		create("TextLabel")(head :: any),
		create("TextLabel")(empty :: any),
		foods,
	} :: any) :: Frame
	Vide.effect(function()
		if isOpen() then
			Motion.pressOn(satchel, scale, 0)
		end
	end)
	return create("Frame")({
		Name = "List",
		AnchorPoint = Vector2.new(1, 0),
		Position = position,
		Size = function()
			return UDim2.fromOffset(
				BackpackLayout.width(kinds()),
				foodHeight() + BackpackLayout.Top + BackpackLayout.Bottom
			)
		end,
		BackgroundTransparency = 1,
		-- A tap beside a button goes no further.
		Active = true,
		Visible = isOpen,
		satchel,
	} :: any) :: GuiObject
end

return Module
