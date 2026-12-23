--!strict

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
	Mirja's counter. At the back is a shelf with a sample of all she sells and
	its price, and in front of it is the room for what you bought.
]]
local Module = {}

const SHOP_ID = "mirja"
const WOOD = Color3.fromRGB(150, 112, 74)

-- All of these are from the middle of the counter's top, which looks at the
-- customer. So back is towards Mirja.
const SHELF = Vector3.new(15, 0.8, 1.2)
const SHELF_BACK = 0.85
const SAMPLE_GAP = 5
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

local function putOut(buyer: Player, id: string, spot: CFrame)
	ItemServerService:Add(ThingId.farmOfPlayer(buyer.UserId), {
		Type = id,
		At = spot * CFrame.new(0, DROP, 0),
	})
end

local function open(counter: Attachment)
	local block = counter.Parent
	assert(block, "the counter is on a block")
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
	local goods = {}
	for index, one in MirjasShop.Goods do
		-- The first is on the left of a customer, who looks the other way.
		local across = ((#MirjasShop.Goods + 1) / 2 - index) * SAMPLE_GAP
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

-- The shop still is a solid block. This counter stands in the street until it
-- has a room with a counter of its own.
local function buildStreetCounter(shop: Model): Attachment
	local start = workspace:FindFirstChildOfClass("SpawnLocation")
	assert(start, "players start somewhere")
	local from = start.Position
	local to = shop:GetPivot().Position
	local away = Vector3.new(to.X - from.X, 0, to.Z - from.Z).Unit
	local size = Vector3.new(16, 3.2, 3)
	local middle = from + away * 14 + Vector3.yAxis * size.Y / 2
	local place = CFrame.lookAlong(middle, -away)
	local block = Shapes.box(shop, "CounterBlock", size, place, WOOD, Enum.Material.Wood)
	local counter = Instance.new("Attachment")
	counter.Name = "Counter"
	counter.Position = Vector3.new(0, size.Y / 2, 0)
	counter.Parent = block
	return counter
end

function Module:Start()
	task.spawn(function()
		-- The map builds the whole shop in one go, a moment after the start.
		local village = workspace:WaitForChild("Map"):WaitForChild("Village")
		local shop = village:WaitForChild("Shop") :: Model
		local counter = shop:FindFirstChild("Counter", true)
		open(if counter then counter :: Attachment else buildStreetCounter(shop))
	end)
end

return Module
