--!strict

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

const EconomySharedService = require("./EconomySharedService")

--[[
	What this player's device knows of their own money. The server tells it, and
	nothing here can change it.
]]
local Module = {}

-- With what the player has now, and how much more that is than before. The first
-- one comes when the save is open, and is no change.
Module.CashChanged = Signal.new() :: Signal.Signal<number, number>

local cash: number? = nil

--[[
	What the player has, or nil until the server has said it.
]]
function Module:GetCash(): number?
	return cash
end

function Module:Init()
	NetClientService:Listen("Delta", function(name: string, value: number)
		if name ~= EconomySharedService.CashMessage then
			return
		end
		local change = if cash then value - cash else 0
		cash = value
		self.CashChanged:Fire(value, change)
	end)
end

return Module
