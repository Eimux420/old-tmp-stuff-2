--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const BackpackDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/Implementation/BackpackDrawer"
)
const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")

type Backpacks =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackServerService"
	))
type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))

-- Anna starts without the first bread, so that only what a spec gives her is in there.
const drawer = table.clone(BackpackDrawer)
drawer.Blank = function()
	return { places = {} }
end

local backpacks: Backpacks
local saves: Saves
local anna: Player
-- What the use system says that Anna does
local state = "Walking"
-- What the survival system was told to give her, in order
local given: { { any } } = {}
-- What her device shows: the places, and what she eats
local shown: { Places: { any }?, Eating: string? } = {}
local refusals: { string } = {}

-- A table that stands in for a player, as specs cannot make a real one.
local function newPlayer(userId: number): Player
	return {
		UserId = userId,
		Name = `Player{userId}`,
		Parent = game,
		Kick = function() end,
	} :: any
end

beforeEach(function()
	jest.resetModules()
	local net: any = require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	)
	shown, refusals, given, state = {}, {}, {}, "Walking"
	net.Send = function(_self: any, name: string, _player: Player, ...: any)
		local first, second, third = ...
		if name == "Notify" then
			table.insert(refusals, third)
		elseif first == "backpack" then
			shown.Places = second
		elseif first == "eating" then
			shown.Eating = second
		end
	end
	local use: any = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
	)
	use.GetState = function()
		return state
	end
	local survival: any = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
	)
	survival.Give = function(_self: any, _player: Player, gains: any, buff: any, seconds: any)
		table.insert(given, { gains, buff, seconds } :: { any })
	end
	saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	backpacks = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackServerService"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	backpacks:Use(drawer)
	anna = newPlayer(10)
	saves:OpenAsync(anna)
end)

describe("BackpackServerService", function()
	it("shows a pie, and gives what it does two seconds after the tap", function()
		expect(backpacks:Add(anna, "meat_pie")).toBeNil()
		expect(shown.Places).toEqual({ { id = "meat_pie", left = 1 } })

		backpacks:Eat(anna, "meat_pie", 100)
		expect(shown.Eating).toBe("meat_pie")
		backpacks:Update(101.9)
		expect(#given).toBe(0)
		backpacks:Update(102)

		expect(given).toEqual({ { { Hunger = 45, Warmth = 20 }, "WellFed", 360 } :: { any } })
		expect(shown).toEqual({ Places = {} })
	end)

	it("eats one thing at a time", function()
		backpacks:Add(anna, "rye_bread")
		backpacks:Eat(anna, "rye_bread", 100)
		backpacks:Eat(anna, "rye_bread", 101)
		backpacks:Update(110)
		backpacks:Update(120)

		expect(#given).toBe(1)
		expect(backpacks:GetContents(anna)).toEqual({ { id = "rye_bread", left = 3 } })
	end)

	it("says who ate what", function()
		local heard: { string } = {}
		backpacks.Ate:Connect(function(_player: Player, id: string)
			table.insert(heard, id)
		end)
		backpacks:Add(anna, "coffee_cup")
		backpacks:Eat(anna, "coffee_cup", 0)
		backpacks:Update(2)
		expect(heard).toEqual({ "coffee_cup" })
	end)

	it("refuses what isn't there, and drops what nobody can eat", function()
		backpacks:Eat(anna, "meat_pie", 0)
		expect(refusals).toEqual({ "You have none left." })
		backpacks:Eat(anna, "battery_std", 0)
		backpacks:Update(10)
		expect(#refusals).toBe(1)
		expect(#given).toBe(0)
	end)

	it("leaves the pie to somebody who faints over it", function()
		backpacks:Add(anna, "meat_pie")
		backpacks:Eat(anna, "meat_pie", 0)
		state = "Down"
		backpacks:Update(2)
		expect(shown.Eating).toBeNil()
		backpacks:Eat(anna, "meat_pie", 3)
		backpacks:Update(5)

		expect(#given).toBe(0)
		expect(backpacks:GetContents(anna)).toEqual({ { id = "meat_pie", left = 1 } })
	end)

	it("says that the ninth has no room", function()
		for _ = 1, 8 do
			backpacks:Add(anna, "coffee_cup")
		end
		expect(backpacks:Add(anna, "coffee_cup")).toContain("full")
		expect(#(backpacks:GetContents(anna) :: { any })).toBe(8)
	end)

	it("keeps the food in the save", function()
		backpacks:Add(anna, "rye_bread")
		backpacks:Eat(anna, "rye_bread", 0)
		backpacks:Update(2)
		saves:Close(anna)
		backpacks:RemovePlayer(anna)
		expect(backpacks:Add(anna, "rye_bread")).toBe("One moment, please.")

		local again = newPlayer(10)
		saves:OpenAsync(again)
		backpacks:AddPlayer(again)
		expect(shown.Places).toEqual({ { id = "rye_bread", left = 3 } })
	end)
end)
