--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const MoneyDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/MoneyDrawer"
)
const ItemModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
)
const MirjasShop = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/MirjasShop"
)
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const Uses = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService/_Uses"
)

type Economy =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
	))
type Shops = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/ShopServerService"
))
type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))

-- Up in the air, away from everything the open place holds.
const COUNTER = CFrame.new(-4000, 900, -4000)
const LEFT, RIGHT = COUNTER * CFrame.new(-3, 0, 0), COUNTER * CFrame.new(3, 0, 0)

const MIRJAS_GOODS: { { any } } = {}
for _, goods in MirjasShop.Goods do
	table.insert(MIRJAS_GOODS, { goods.Id })
end

local economy: Economy
local shops: Shops
local saves: Saves
local anna: Player
local ben: Player
-- What a test made, to destroy after it.
local made: { Instance } = {}
-- What the shop put out, in order.
local sold: { { Id: string, Spot: CFrame } } = {}

-- A table that stands in for a player, as specs cannot make a real one.
local function newPlayer(userId: number): Player
	return {
		UserId = userId,
		Name = `Player{userId}`,
		Parent = game,
		Kick = function() end,
	} :: any
end

local function newPart(place: CFrame, parent: Instance?): Part
	local part = Instance.new("Part")
	part.Size = Vector3.one
	part.Anchored = true
	part.CFrame = place
	part.Parent = parent or workspace
	table.insert(made, part)
	return part
end

-- The block of a counter, and the point in its middle
local function newCounter(): (Part, Attachment)
	local block = newPart(COUNTER * CFrame.new(0, -2, 0))
	block.Name = "CounterBlock"
	local counter = Instance.new("Attachment")
	counter.Parent = block
	return block, counter
end

-- Stands a thing on a spot, as a player finds it there.
local function putOut(_buyer: Player, id: string, spot: CFrame)
	table.insert(sold, { Id = id, Spot = spot })
	newPart(spot * CFrame.new(0, 0.6, 0))
end

local function openShop(put: typeof(putOut)): Part
	local block, counter = newCounter()
	shops:AddShop({
		Id = "test",
		Counter = counter,
		Goods = {
			{
				Id = "big",
				Name = "big thing",
				Price = 140,
				At = newPart(LEFT * CFrame.new(0, 0, 3), block),
			},
			{
				Id = "small",
				Name = "small thing",
				Price = 45,
				At = newPart(RIGHT * CFrame.new(0, 0, 3), block),
			},
		},
		Spots = { LEFT, RIGHT },
		PutOut = put,
	})
	return block
end

beforeEach(function()
	-- The services remember their shops, uses and saves.
	jest.resetModules()
	economy = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
	)
	shops = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/ShopServerService"
	)
	saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	economy:Use(MoneyDrawer)
	anna, ben = newPlayer(10), newPlayer(11)
	saves:OpenAsync(anna)
	saves:OpenAsync(ben)
	sold = {}
end)

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

describe("ShopServerService", function()
	it("takes the price and puts the thing near its sample", function()
		openShop(putOut)

		expect(shops:Buy(anna, "test", "small").No).toBeNil()

		expect(economy:GetCash(anna)).toBe(255)
		expect(sold).toEqual({ { Id = "small", Spot = RIGHT } })
	end)

	it("has all its goods in reach from the same step on, or none", function()
		openShop(putOut).Size = Vector3.new(16, 3, 3)
		local seen: { number } = {}
		-- From 12 studs to the counter, right before its left end
		for step = 0, 24 do
			table.insert(
				seen,
				#Uses.ofServer((COUNTER * CFrame.new(-8, 0, -12 + step / 2)).Position)
			)
		end
		expect(seen[1]).toBe(0)
		expect(seen[#seen]).toBe(2)
		expect(table.find(seen, 1)).toBeNil()
	end)

	it("uses the next place while something still stands there", function()
		openShop(putOut)
		shops:Buy(anna, "test", "small")
		shops:Buy(ben, "test", "small")
		expect(sold[2].Spot).toEqual(LEFT)

		local cara = newPlayer(12)
		saves:OpenAsync(cara)
		expect(shops:Buy(cara, "test", "small").No).toContain("full")
		expect(#sold).toBe(2)
		expect(economy:GetCash(cara)).toBe(300)
	end)

	it.each(MIRJAS_GOODS)("sees that a %s lies on its place", function(id)
		openShop(putOut)
		local model = ItemModels.build(id)
		for _, piece in model:GetDescendants() do
			if piece:IsA("BasePart") then
				piece.Anchored = true
			end
		end
		model:PivotTo(RIGHT * CFrame.new(0, model:GetExtentsSize().Y / 2, 0))
		model.Parent = workspace
		table.insert(made, model)

		shops:Buy(anna, "test", "small")

		expect(sold).toEqual({ { Id = "small", Spot = LEFT } })
	end)

	it("sells one for a double press", function()
		openShop(putOut)
		shops:Buy(anna, "test", "small")

		expect(shops:Buy(anna, "test", "small")).toEqual({})

		expect(#sold).toBe(1)
		expect(economy:GetCash(anna)).toBe(255)
	end)

	it("gives food straight to the buyer, and takes no money when it can't", function()
		local got: { number } = {}
		local no: string? = nil
		local block, counter = newCounter()
		local pie = newPart(LEFT, block)
		shops:AddShop({
			Id = "food",
			Counter = counter,
			Goods = {
				{
					Id = "pie",
					Name = "pie",
					Price = 18,
					At = pie,
					Give = function(buyer: Player): string?
						if no == nil then
							table.insert(got, buyer.UserId)
						end
						return no
					end,
				},
			},
			Spots = {},
			PutOut = putOut,
		})
		-- Or the key that bought a battery would buy the pie beside it as well.
		expect(pie:GetAttribute("UseWithFullHands")).never.toBe(true)

		no = "Your backpack is full."
		expect(shops:Buy(anna, "food", "pie").No).toBe("Your backpack is full.")
		expect(economy:GetCash(anna)).toBe(300)

		no = nil
		expect(shops:Buy(anna, "food", "pie").No).toBeNil()
		expect(got).toEqual({ 10 })
		expect(economy:GetCash(anna)).toBe(282)

		economy:TryPay(ben, 290)
		expect(shops:Buy(ben, "food", "pie").No).toContain("Not enough money")
		expect(got).toEqual({ 10 })
	end)

	it("asks before it sells another one of what went straight to the buyer", function()
		jest.useFakeTimers()
		local block, counter = newCounter()
		local function newGoods(id: string): any
			return {
				Id = id,
				Name = id,
				Price = 18,
				At = newPart(LEFT, block),
				Give = function(): string?
					return nil
				end,
			}
		end
		shops:AddShop({
			Id = "food",
			Counter = counter,
			Goods = { newGoods("pie"), newGoods("bun") },
			Spots = {},
			PutOut = putOut,
		})
		-- Presses after so many seconds, and says what Anna has then.
		local function buy(id: string, seconds: number): number?
			jest.advanceTimersByTime(seconds * 1000)
			shops:Buy(anna, "food", id)
			return economy:GetCash(anna)
		end
		local cash = {
			buy("pie", 0),
			-- The shop asks, and a double press doesn't answer it.
			buy("pie", 2.4),
			buy("pie", 0.3),
			buy("pie", 2.4),
			-- It asks for each one, but not for something else, or much later.
			buy("pie", 2.4),
			buy("bun", 2.4),
			buy("bun", 30),
		}
		jest.useRealTimers()

		expect(cash).toEqual({ 282, 282, 282, 264, 264, 246, 228 })
	end)

	it("says who bought what", function()
		openShop(putOut)
		local heard: { { any } } = {}
		shops.Bought:Connect(function(player: Player, shopId: string, goodsId: string)
			table.insert(heard, { player.UserId, shopId, goodsId } :: { any })
		end)

		shops:Buy(anna, "test", "big")
		economy:TryPay(ben, 299)
		shops:Buy(ben, "test", "big")

		local expected: { { any } } = { { 10, "test", "big" } }
		expect(heard).toEqual(expected)
	end)

	it("keeps both the money and the thing when the player has too little", function()
		openShop(putOut)
		economy:TryPay(anna, 260)

		expect(shops:Buy(anna, "test", "small").No).toContain("Not enough money")

		expect(economy:GetCash(anna)).toBe(40)
		expect(sold).toEqual({})
	end)

	it("takes no money when the thing can't be put out", function()
		openShop(function()
			error("no such thing")
		end)

		expect(function()
			shops:Buy(anna, "test", "small")
		end).toThrow("no such thing")

		expect(economy:GetCash(anna)).toBe(300)
	end)

	it("sells nothing to a player whose save isn't open", function()
		openShop(putOut)
		expect(shops:Buy(newPlayer(13), "test", "small").No).toBe("One moment, please.")
		expect(sold).toEqual({})
	end)
end)
