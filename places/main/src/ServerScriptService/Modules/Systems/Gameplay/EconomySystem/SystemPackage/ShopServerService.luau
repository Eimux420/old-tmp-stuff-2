--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

const EconomyServerService = require("./EconomyServerService")
const EconomySharedService = require("./EconomySharedService")
const MoneyRules = require("./MoneyRules")
const ShopRules = require("./ShopRules")

export type Goods = {
	-- Short, and the only one in its shop with this id
	Id: string,
	-- As it stands after "Buy", such as "battery"
	Name: string,
	Price: number, -- in daler
	-- The sample on the counter, where the button is
	At: BasePart,
	-- For what goes straight to the buyer, such as food into their backpack. It
	-- answers why not, or nil when they have it. It takes no spot.
	Give: ((buyer: Player) -> string?)?,
}

export type Shop = {
	Id: string,
	-- The middle of the counter
	Counter: Attachment,
	Goods: { Goods },
	-- Where something that was sold can stand: the middle of its underside
	Spots: { CFrame },
	-- Puts one out for the buyer, in this place.
	PutOut: (buyer: Player, goodsId: string, spot: CFrame) -> (),
}

--[[
	The counters where players buy things. Each sample on a counter is a use of
	UseSystem, which checks that the buyer stands there with empty hands. That goes
	for food too, or the button would jump to it from the battery somebody just
	bought, and the same key would buy both. This service checks the rest, takes the
	money and puts the thing on the counter or gives it to the buyer.
]]
local Module = {}

-- With the buyer, the shop's id and the id of what they bought.
Module.Bought = Signal.new() :: Signal.Signal<Player, string, string>

-- The room that has to be free above a spot
const ROOM = Vector3.new(2.4, 1.6, 1.2)

-- Seconds after a sale in which another press sells nothing. The button can
-- still say Buy, and nobody wants two pumps from a double press.
const PAUSE = 1

local shops: { [string]: Shop? } = {}
local soldAt: { [Player]: number? } = {}

-- What went straight to a buyer leaves the button as it was, and their hands free.
-- So within these seconds the shop asks before it sells them another one.
const ASKS_FOR = 20
-- Studs from which goods can be bought. It is far, so that everything a customer
-- looks at from the counter is in reach. Otherwise the button would go to
-- something else that is a little nearer.
const REACH = 10
type Given = { Goods: Goods, At: number, IsAsked: boolean }
local lastGiven: { [Player]: Given? } = {}

local function isTaken(shop: Shop, spot: CFrame): boolean
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	-- The counter with its samples. A head gasket is so flat that the look has to
	-- begin right on the wood.
	local ignored: { Instance? } = { shop.Counter.Parent }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignored, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignored :: { Instance }
	local middle = spot * CFrame.new(0, ROOM.Y / 2, 0)
	return #workspace:GetPartBoundsInBox(middle, ROOM, params) > 0
end

-- The spots of a shop, with those nearest to this sample first
local function spotsFor(shop: Shop, goods: Goods): { CFrame }
	local from = goods.At.Position
	local spots = table.clone(shop.Spots)
	table.sort(spots, function(a: CFrame, b: CFrame): boolean
		return (a.Position - from).Magnitude < (b.Position - from).Magnitude
	end)
	return spots
end

local function findGoods(shop: Shop, id: string): Goods?
	for _, goods in shop.Goods do
		if goods.Id == id then
			return goods
		end
	end
	return nil
end

-- The buyer has the thing now. Nothing waits between that and this, so the money
-- can't be gone.
local function takeMoney(player: Player, shop: Shop, goods: Goods)
	assert(EconomyServerService:TryPay(player, goods.Price), "the money was there just now")
	soldAt[player] = os.clock()
	Module.Bought:Fire(player, shop.Id, goods.Id)
end

local function giveTo(
	player: Player,
	shop: Shop,
	goods: Goods,
	give: (buyer: Player) -> string?
): ShopRules.Answer
	local answer = ShopRules.sell(goods.Price, EconomyServerService:GetCash(player), { false })
	if answer.No then
		return answer
	end
	local now, last = os.clock(), lastGiven[player]
	if last and last.Goods == goods and not last.IsAsked and now - last.At < ASKS_FOR then
		last.IsAsked = true
		-- The pause counts for this answer too, or a double press runs past it.
		soldAt[player] = now
		return { No = `You have the {goods.Name}. Press again for another one.` }
	end
	local no = give(player)
	if no then
		return { No = no }
	end
	takeMoney(player, shop, goods)
	lastGiven[player] = { Goods = goods, At = now, IsAsked = false }
	return {}
end

local function sell(player: Player, shop: Shop, goods: Goods): ShopRules.Answer
	if os.clock() - (soldAt[player] or -math.huge) < PAUSE then
		return {}
	elseif goods.Give then
		return giveTo(player, shop, goods, goods.Give)
	end
	local spots = spotsFor(shop, goods)
	local taken = table.create(#spots, false)
	for index, spot in spots do
		taken[index] = isTaken(shop, spot)
	end
	local answer = ShopRules.sell(goods.Price, EconomyServerService:GetCash(player), taken)
	if answer.Spot then
		-- The thing first: when that fails, the player still has the money.
		shop.PutOut(player, goods.Id, spots[answer.Spot])
		takeMoney(player, shop, goods)
	end
	return answer
end

--[[
	Sells one thing to a player who stands at the counter, and answers with what
	came of it. Right after a sale, and for what went straight to the buyer, the
	answer is empty.
]]
function Module:Buy(player: Player, shopId: string, goodsId: string): ShopRules.Answer
	local shop = shops[shopId]
	local goods = if shop then findGoods(shop, goodsId) else nil
	assert(shop and goods, `[Shop] {shopId} sells no {goodsId}`)
	return sell(player, shop, goods)
end

--[[
	Opens a counter.
]]
function Module:AddShop(shop: Shop)
	assert(shops[shop.Id] == nil, `[Shop] there is already a shop called {shop.Id}`)
	shops[shop.Id] = shop
	CollectionService:AddTag(shop.Counter, EconomySharedService.CounterTag)
	for _, goods in shop.Goods do
		UseServerService:Add({
			Id = `shop:{shop.Id}:{goods.Id}`,
			At = goods.At,
			Text = `Buy {goods.Name}`,
			Note = MoneyRules.words(goods.Price),
			Reach = REACH,
			OnUse = function(player: Player)
				local answer = sell(player, shop, goods)
				if answer.No then
					HudServerService:Refuse(player, answer.No)
				end
			end,
		})
	end
end

function Module:Init()
	Players.PlayerRemoving:Connect(function(player: Player)
		soldAt[player], lastGiven[player] = nil, nil
	end)
end

return Module
