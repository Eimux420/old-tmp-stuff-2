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
const ItemModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
)
const MoneyDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/MoneyDrawer"
)
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

type Economy =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
	))
type Farms = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
))
type Items = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
))
type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))
type Uses = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
))

-- Up in the air, away from everything the open place holds.
const COUNTER = CFrame.new(-4000, 900, 4000)
const BATTERY = "shop:test:battery_std"

local economy: Economy
local farms: Farms
local items: Items
local saves: Saves
local uses: Uses
local anna: Player
-- What a test made, to destroy after it.
local made: { Instance } = {}

local function newPart(place: CFrame, parent: Instance?): Part
	local part = Instance.new("Part")
	part.Size = Vector3.one
	part.Anchored = true
	part.CFrame = place
	part.Parent = parent or workspace
	table.insert(made, part)
	return part
end

-- A table that stands in for a player at the counter, as specs cannot make a real
-- one.
local function newPlayer(userId: number): Player
	local character = Instance.new("Model")
	local root = newPart(COUNTER * CFrame.new(0, 0, -4))
	root.Name = "HumanoidRootPart"
	root.Parent = character
	character.PrimaryPart = root
	Instance.new("Humanoid").Parent = character
	character.Parent = workspace
	table.insert(made, character)
	return {
		UserId = userId,
		Name = `Player{userId}`,
		Parent = game,
		Kick = function() end,
		Character = character,
		CharacterRemoving = Instance.new("BindableEvent").Event,
		SetAttribute = function() end,
		GetAttribute = function() end,
	} :: any
end

-- The seconds that a player needs for another press
local function waitForNextPress()
	jest.advanceTimersByTime(2400)
end

beforeEach(function()
	jest.useFakeTimers()
	-- The services remember their things, shops and players.
	jest.resetModules()
	local net: any = require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	)
	net.Send = function() end
	economy = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
	)
	items = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
	)
	uses = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
	)
	farms = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
	)
	saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	local shops = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/ShopServerService"
	)
	local putOut = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/putOut"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	economy:Use(MoneyDrawer)
	items:SetModels(ItemModels.build)
	anna = newPlayer(10)
	saves:OpenAsync(anna)
	items:AddPlayer(anna)

	local block = newPart(COUNTER * CFrame.new(0, -2, 0))
	local counter = Instance.new("Attachment")
	counter.Parent = block
	shops:AddShop({
		Id = "test",
		Counter = counter,
		Goods = {
			{
				Id = "battery_std",
				Name = "battery",
				Price = 120,
				At = newPart(COUNTER * CFrame.new(0, 0, 2), block),
			},
		},
		Spots = { COUNTER * CFrame.new(-1, 0, -1), COUNTER * CFrame.new(1, 0, -1) },
		PutOut = putOut,
	})
end)

afterEach(function()
	local folder = workspace:FindFirstChild("CarParts")
	if folder then
		folder:Destroy()
	end
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
	jest.useRealTimers()
end)

local function batteries(): number
	return #items:List(ThingId.farmOfPlayer(anna.UserId))
end

describe("putOut", function()
	it("puts what somebody buys into their hands", function()
		uses:Interact(anna, BATTERY)

		local item = items:GetCarried(anna)
		expect(item and item.Record.t).toBe("battery_std")
		expect(economy:GetCash(anna)).toBe(180)
	end)

	it("does so from as far away as the shop sells it", function()
		-- 9 studs before the counter, where no hand reaches what stands on it
		(anna.Character :: any):PivotTo(COUNTER * CFrame.new(0, 0, -9.5))

		uses:Interact(anna, BATTERY)

		local item = items:GetCarried(anna)
		expect(item and item.Record.t).toBe("battery_std")
	end)

	it("takes the money once for two presses in a row", function()
		uses:Interact(anna, BATTERY)
		waitForNextPress()
		uses:Interact(anna, BATTERY)

		expect(economy:GetCash(anna)).toBe(180)
		expect(batteries()).toBe(1)
	end)

	it("asks somebody who put the first one down before it sells them a second", function()
		uses:Interact(anna, BATTERY)
		waitForNextPress()
		items:Drop(anna)
		uses:Interact(anna, BATTERY)
		expect(economy:GetCash(anna)).toBe(180)
		expect(batteries()).toBe(1)

		waitForNextPress()
		uses:Interact(anna, BATTERY)
		expect(economy:GetCash(anna)).toBe(60)
		expect(batteries()).toBe(2)
	end)

	-- Anna is a guest on Ben's farm. Gives Ben and the id of his farm.
	local function makeGuest(): (Player, string)
		local ben = newPlayer(20)
		local farmId = ThingId.farmOfPlayer(ben.UserId)
		saves:OpenAsync(ben)
		local plots = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
		)
		for _, player in { ben, newPlayer(30), anna } do
			plots:Come(player)
		end
		farms:Add({
			Id = farmId,
			PlotId = "Farm1",
			Frame = COUNTER,
			Model = Instance.new("Folder"),
			KettuId = `{farmId}.2`,
			VanId = `{farmId}.1`,
		})
		return ben, farmId
	end

	it("gives what a guest buys to the farm where they are one", function()
		local _, farmId = makeGuest()

		uses:Interact(anna, BATTERY)

		local item = items:GetCarried(anna)
		expect(item and item.Record.t).toBe("battery_std")
		expect(#items:List(farmId)).toBe(1)
		expect(batteries()).toBe(0)
	end)

	it("gives it to the guest's own farm once the owner of the other one has gone", function()
		local ben, farmId = makeGuest()
		saves:SetStay(120)
		saves:Close(ben)

		uses:Interact(anna, BATTERY)

		expect(#items:List(farmId)).toBe(0)
		expect(batteries()).toBe(1)
	end)
end)
