--!strict

const BackpackServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackServerService"
)
const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const FoodCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/FoodCatalog"
)
const FoodSamples = require("./FoodSamples")
const ItemModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
)
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const MirjasShop = require("./MirjasShop")
const MoneyRules = require("../SystemPackage/MoneyRules")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const ShopServerService = require("../SystemPackage/ShopServerService")
const putOut = require("./putOut")

--[[
	Mirja's counter. At the back is a shelf with a sample of each part she sells and
	its price. A part comes into your hands, or in front of the shelf. The food stands
	on a board above the shelf, and goes straight into your backpack.
]]
local Module = {}

const SHOP_ID = "mirja"
const WOOD = Color3.fromRGB(150, 112, 74)

-- All of these are from the middle of the counter's top, which looks at the
-- customer. So back is towards Mirja.
const SHELF = Vector3.new(15, 0.8, 1.2)
const SHELF_BACK = 0.85
-- Between two parts on the shelf, and between two foods on the board above them
const GAP = 3.7
-- The board with the food, and how high above the counter its upper side is
const BOARD = Vector3.new(SHELF.X, 0.2, 1.2)
const BOARD_UP = 2.4
const FOOD_CARD = Vector2.new(3.4, 0.5)
const POST = 0.3
const CARD = Vector2.new(3.4, 0.76)
const CARD_BACK = 0.1
-- Who stands at the counter looks up at the food. Flat things lean towards them on a
-- tray, or their price card would hide them.
const LEAN = math.rad(45)
const FLAT = 0.5
const TRAY_THICK = 0.1
const FLAT_FOOD: { [string]: Vector2? } = {
	meat_pie = Vector2.new(1.4, 1.4),
	cinnamon_bun = Vector2.new(1.1, 1.1),
}
const SPOTS_ACROSS = { -6, -2, 2, 6 }
const SPOT_BACK = -0.8

-- Puts a leaning tray for a thing of this size on place, and gives the place on it.
local function addTray(parent: Instance, place: CFrame, size: Vector2): CFrame
	local lift = (size.Y * math.sin(LEAN) + TRAY_THICK * math.cos(LEAN)) / 2
	local at = place * CFrame.new(0, lift, 0) * CFrame.Angles(-LEAN, 0, 0)
	local tray = Vector3.new(size.X, TRAY_THICK, size.Y)
	Shapes.box(parent, "Tray", tray, at, WOOD, Enum.Material.Wood)
	return at * CFrame.new(0, TRAY_THICK / 2, 0)
end

-- Stands a sample on the shelf. Nobody can take it.
local function addSample(parent: Instance, id: string, place: CFrame): BasePart
	local model = ItemModels.build(id)
	model.Name = `Sample {id}`
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.Anchored = true
			piece.CanCollide = false
			piece.CanTouch = false
		end
	end
	local _, size = model:GetBoundingBox()
	if size.Y < FLAT then
		place = addTray(parent, place, Vector2.new(size.X, size.Z))
	elseif size.Z > size.X then
		-- From the side a jerrycan looks like a thin box.
		place *= CFrame.Angles(0, math.pi / 2, 0)
	end
	model:PivotTo(place * CFrame.new(0, size.Y / 2, 0))
	model.Parent = parent
	local root = model.PrimaryPart
	assert(root, "a part's model has a PrimaryPart")
	return root
end

type Goods = ShopServerService.Goods

-- How far from the middle the thing at this place stands. The first is on the left
-- of a customer, who looks the other way.
local function acrossOf(index: number, count: number): number
	return ((count + 1) / 2 - index) * GAP
end

-- Builds the board above the shelf, and puts its food on sale.
local function addFood(parent: Instance, top: CFrame, goods: { Goods })
	local middle = top * CFrame.new(0, BOARD_UP - BOARD.Y / 2, SHELF_BACK)
	Shapes.box(parent, "FoodBoard", BOARD, middle, WOOD, Enum.Material.WoodPlanks)
	for _, side in { -1, 1 } do
		local foot = top * CFrame.new(side * (BOARD.X - POST) / 2, 0, SHELF_BACK)
		local size = Vector3.new(POST, BOARD_UP - BOARD.Y, POST)
		local place = foot * CFrame.new(0, size.Y / 2, 0)
		Shapes.box(parent, "BoardPost", size, place, WOOD, Enum.Material.Wood)
	end
	for index, food in FoodCatalog.List do
		local across = acrossOf(index, #FoodCatalog.List)
		Shapes.board(
			parent,
			`{FoodCatalog.titleOf(food)}  {MoneyRules.words(food.Price)}`,
			-- It hangs a little under the board's upper side, or it would hide a pie.
			top
				* CFrame.new(
					across,
					BOARD_UP - BOARD.Y / 2 - FOOD_CARD.Y / 2,
					SHELF_BACK - BOARD.Z / 2 - 0.2
				),
			FOOD_CARD
		)
		local place = top * CFrame.new(across, BOARD_UP, SHELF_BACK)
		local flat = FLAT_FOOD[food.Id]
		if flat then
			place = addTray(parent, place, flat)
		end
		table.insert(goods, {
			Id = food.Id,
			Name = food.Name,
			Price = food.Price,
			At = FoodSamples[food.Id](parent, place),
			Give = function(buyer: Player): string?
				return BackpackServerService:Add(buyer, food.Id)
			end,
		})
	end
end

-- The finished shelf and food board in one. The samples and the price cards stay.
local function finishShelf(parent: Instance, top: CFrame)
	if not FinishedBody.has("counter_shelf") then
		return
	end
	for _, name in { "Shelf", "FoodBoard", "BoardPost" } do
		for _, piece in parent:GetChildren() do
			if piece.Name == name then
				FinishedBody.cover({ piece })
			end
		end
	end
	FinishedBody.stand("counter_shelf", top, parent)
end

local function open(block: Instance, counter: Attachment)
	local top = counter.WorldCFrame
	local folder = Shapes.folder(block, "MirjasGoods")
	Shapes.box(
		folder,
		"Shelf",
		SHELF,
		top * CFrame.new(0, SHELF.Y / 2, SHELF_BACK),
		WOOD,
		Enum.Material.WoodPlanks
	)
	local goods: { Goods } = {}
	for index, one in MirjasShop.Goods do
		local across = acrossOf(index, #MirjasShop.Goods)
		local words = MoneyRules.words(one.Price)
		Shapes.board(
			folder,
			`{ItemSharedService:NameOf(one.Id)}  {words}`,
			top * CFrame.new(across, SHELF.Y / 2, CARD_BACK),
			CARD
		)
		table.insert(goods, {
			Id = one.Id,
			Name = string.lower(one.Name),
			Price = one.Price,
			At = addSample(folder, one.Id, top * CFrame.new(across, SHELF.Y, SHELF_BACK)),
		})
	end
	addFood(folder, top, goods)
	finishShelf(folder, top)
	local spots = {}
	for _, across in SPOTS_ACROSS do
		table.insert(spots, top * CFrame.new(across, 0, SPOT_BACK))
	end
	ShopServerService:AddShop({
		Id = SHOP_ID,
		Counter = counter,
		Goods = goods,
		Spots = spots,
		PutOut = putOut,
	})
end

function Module:Start()
	task.spawn(function()
		-- The map builds the whole shop in one go, a moment after the start.
		local village = workspace:WaitForChild("Map"):WaitForChild("Village")
		local block = village:WaitForChild("Shop"):WaitForChild("CounterBlock")
		open(block, block:WaitForChild("Counter") :: Attachment)
	end)
end

return Module
