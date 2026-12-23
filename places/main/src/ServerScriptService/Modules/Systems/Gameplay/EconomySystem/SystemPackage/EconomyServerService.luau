--!strict

const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

const EconomySharedService = require("./EconomySharedService")
const MoneyRules = require("./MoneyRules")

type Money = MoneyRules.Money

--[[
	Every player's money. Only this service changes it, and only the player it
	belongs to gets to know how much it is.
]]
local Module = {}

-- With a player, what they have now, and how much more that is than before.
Module.CashChanged = Signal.new() :: Signal.Signal<Player, number, number>

local drawer: SaveTypes.Drawer<Money>? = nil

local function moneyOf(player: Player): Money?
	assert(drawer, "[Money] EconomyServerService:Use comes first")
	return SaveServerService:PlayerDrawer(player, drawer)
end

local function set(player: Player, money: Money, cash: number)
	local change = cash - money.cash
	money.cash = cash
	Module.CashChanged:Fire(player, cash, change)
end

local function send(player: Player, cash: number)
	NetServerService:Send("Delta", player, EconomySharedService.CashMessage, cash)
end

--[[
	Sets which drawer of a player's save holds the money, and gives it to the
	save system.
]]
function Module:Use(newDrawer: SaveTypes.Drawer<Money>)
	SaveServerService:AddDrawer(newDrawer)
	drawer = newDrawer
end

--[[
	What a player has, or nil while their save isn't open.
]]
function Module:GetCash(player: Player): number?
	local money = moneyOf(player)
	return if money then money.cash else nil
end

--[[
	Takes this much from a player. When they have less, or their save isn't
	open, it takes nothing and answers false.
]]
function Module:TryPay(player: Player, amount: number): boolean
	local money = moneyOf(player)
	local left = if money then MoneyRules.pay(money.cash, amount) else nil
	if money == nil or left == nil then
		return false
	end
	set(player, money, left)
	return true
end

--[[
	Gives a player this much. It answers false when their save isn't open, and
	then they got nothing.
]]
function Module:Earn(player: Player, amount: number): boolean
	local money = moneyOf(player)
	if money == nil then
		return false
	end
	set(player, money, MoneyRules.earn(money.cash, amount))
	return true
end

function Module:Init()
	Module.CashChanged:Connect(function(player: Player, cash: number)
		send(player, cash)
	end)
	SaveServerService.FarmOpened:Connect(function(_farmId: string, owner: Player)
		local money = moneyOf(owner)
		if money then
			send(owner, money.cash)
		end
	end)
end

return Module
