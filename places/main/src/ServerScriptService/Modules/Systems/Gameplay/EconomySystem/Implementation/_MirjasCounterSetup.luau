--!strict

const BackpackServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackServerService"
)
const FoodCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/FoodCatalog"
)
const FoodSamples = require("./FoodSamples")
const ItemModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
)
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const MirjasShop = require("./MirjasShop")
const MoneyRules = require("../SystemPackage/MoneyRules")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const ShopServerService = require("../SystemPackage/ShopServerService")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

--[[
	Mirja's counter. At the back is a shelf with a sample of each part she sells and
	its price, and in front of it is the room for what you bought. The food stands
	on a board above the shelf, and goes straight into your backpack.
]]
local Module = {}

const SHOP_ID = "mirja"
const WOOD = Color3.fromRGB(150, 112, 74)

-- All of these are from the middle of the counter's top, which looks at the
-- customer. So back is towards Mirja.
const SHELF = Vector3.new(15, 0.8, 1.2)
const SHELF_BACK = 0.85
const SAMPLE_GAP = 5
-- The board with the food, and how high above the counter its upper side is
const BOARD = Vector3.new(SHELF.X, 0.2, 1.2)
const BOARD_UP = 3
const FOOD_GAP = 3.7
const FOOD_CARD = Vector2.new(3.4, 0.6)
const POST = 0.3
const CARD = Vector2.new(3.6, 0.76)
const CARD_BACK = 0.1
const SPOTS_ACROSS = { -6, -2, 2, 6 }
const SPOT_BACK = -0.8
-- How high above the counter a thing comes, so that it lands on it
const DROP = 0.5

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
	model:PivotTo(place * CFrame.new(0, size.Y / 2, 0))
	model.Parent = parent
	local root = model.PrimaryPart
	assert(root, "a part's model has a PrimaryPart")
	return root
end

type Goods = ShopServerService.Goods

-- How far from the middle the thing at this place stands. The first is on the left
-- of a customer, who looks the other way.
local function acrossOf(index: number, count: number, gap: number): number
	return ((count + 1) / 2 - index) * gap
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
		local across = acrossOf(index, #FoodCatalog.List, FOOD_GAP)
		Shapes.board(
			parent,
			`{FoodCatalog.titleOf(food)}  {MoneyRules.words(food.Price)}`,
			-- It hangs from the board's front edge.
			top * CFrame.new(across, BOARD_UP - FOOD_CARD.Y / 2, SHELF_BACK - BOARD.Z / 2 - 0.2),
			FOOD_CARD
		)
		table.insert(goods, {
			Id = food.Id,
			Name = food.Name,
			Price = food.Price,
			At = FoodSamples[food.Id](parent, top * CFrame.new(across, BOARD_UP, SHELF_BACK)),
			Give = function(buyer: Player): string?
				return BackpackServerService:Add(buyer, food.Id)
			end,
		})
	end
end

local function putOut(buyer: Player, id: string, spot: CFrame)
	ItemServerService:Add(ThingId.farmOfPlayer(buyer.UserId), {
		Type = id,
		At = spot * CFrame.new(0, DROP, 0),
	})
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
		local across = acrossOf(index, #MirjasShop.Goods, SAMPLE_GAP)
		local words = MoneyRules.words(one.Price)
		Shapes.board(
			folder,
			`{one.Name}  {words}`,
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
