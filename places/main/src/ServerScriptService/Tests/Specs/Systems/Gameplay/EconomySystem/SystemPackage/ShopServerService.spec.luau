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
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")

type Economy =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
	))
type Shops = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/ShopServerService"
))

-- Up in the air, away from everything the open place holds.
const COUNTER = CFrame.new(-4000, 900, -4000)
const LEFT, RIGHT = COUNTER * CFrame.new(-3, 0, 0), COUNTER * CFrame.new(3, 0, 0)

local economy: Economy
local shops: Shops
local anna: Player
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

local function newPart(place: CFrame): Part
	local part = Instance.new("Part")
	part.Size = Vector3.one
	part.Anchored = true
	part.CFrame = place
	part.Parent = workspace
	table.insert(made, part)
	return part
end

-- Stands a thing on a spot, as a player finds it there.
local function putOut(_buyer: Player, id: string, spot: CFrame)
	table.insert(sold, { Id = id, Spot = spot })
	newPart(spot * CFrame.new(0, 0.6, 0))
end

local function openShop(put: typeof(putOut))
	local block = newPart(COUNTER * CFrame.new(0, -2, 0))
	local counter = Instance.new("Attachment")
	counter.Parent = block
	shops:AddShop({
		Id = "test",
		Counter = counter,
		Goods = {
			{
				Id = "big",
				Name = "big thing",
				Price = 140,
				At = newPart(LEFT * CFrame.new(0, 0, 3)),
			},
			{
				Id = "small",
				Name = "small thing",
				Price = 45,
				At = newPart(RIGHT * CFrame.new(0, 0, 3)),
			},
		},
		Spots = { LEFT, RIGHT },
		PutOut = put,
	})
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
	local saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	economy:Use(MoneyDrawer)
	anna = newPlayer(10)
	saves:OpenAsync(anna)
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

	it("uses the next place while something still stands there", function()
		openShop(putOut)
		shops:Buy(anna, "test", "small")
		shops:Buy(anna, "test", "small")
		expect(sold[2].Spot).toEqual(LEFT)

		expect(shops:Buy(anna, "test", "small").No).toContain("full")
		expect(#sold).toBe(2)
		expect(economy:GetCash(anna)).toBe(210)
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
		expect(shops:Buy(newPlayer(11), "test", "small").No).toBe("One moment, please.")
		expect(sold).toEqual({})
	end)
end)
