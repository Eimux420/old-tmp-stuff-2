--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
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
type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))

local economy: Economy
local saves: Saves
local anna: Player
local ben: Player
-- What CashChanged said: who, how much now, and how much more than before.
local heard: { { any } } = {}
-- The messages to devices: the remote, to whom, and what.
local sent: { { any } } = {}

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
	-- The services remember their drawers and saves.
	jest.resetModules()
	economy = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
	)
	-- What goes out to a player's device, in place of the real remotes
	local net: any = require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	)
	sent = {}
	net.Send = function(_self: any, name: string, player: Player, ...: any)
		table.insert(sent, { name, player.UserId, ... } :: { any })
	end
	saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	economy:Use(MoneyDrawer)
	economy:Init()
	anna, ben = newPlayer(10), newPlayer(11)
	saves:OpenAsync(anna)
	heard = {}
	economy.CashChanged:Connect(function(player: Player, cash: number, change: number)
		table.insert(heard, { player.UserId, cash, change } :: { any })
	end)
end)

describe("EconomyServerService", function()
	it("gives a new player 300 D", function()
		expect(economy:GetCash(anna)).toBe(300)
	end)

	it("takes what a player pays, and says so", function()
		expect(economy:TryPay(anna, 120)).toBe(true)
		expect(economy:GetCash(anna)).toBe(180)
		expect(heard).toEqual({ { 10, 180, -120 } })
	end)

	it("takes nothing when it isn't enough", function()
		expect(economy:TryPay(anna, 301)).toBe(false)
		expect(economy:GetCash(anna)).toBe(300)
		expect(heard).toEqual({})
	end)

	it("adds what a player earns, and says so", function()
		expect(economy:Earn(anna, 80)).toBe(true)
		expect(economy:GetCash(anna)).toBe(380)
		expect(heard).toEqual({ { 10, 380, 80 } })
	end)

	it("tells each player only their own money, from when their save opens", function()
		saves:OpenAsync(ben)
		economy:TryPay(ben, 100)
		local expected: { { any } } = {
			{ "Delta", 10, "money", 300 },
			{ "Delta", 11, "money", 300 },
			{ "Delta", 11, "money", 200 },
		}
		expect(sent).toEqual(expected)
	end)

	it("does nothing for a player whose save isn't open", function()
		expect(economy:GetCash(ben)).toBeNil()
		expect(economy:TryPay(ben, 1)).toBe(false)
		expect(economy:Earn(ben, 1)).toBe(false)
		expect(heard).toEqual({})
	end)
end)
