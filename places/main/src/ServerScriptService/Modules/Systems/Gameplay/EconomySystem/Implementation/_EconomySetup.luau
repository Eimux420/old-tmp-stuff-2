--!strict

const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)

const MoneyDrawer = require("./MoneyDrawer")

--[[
	Gives the save system the drawer for money.
]]
local Module = {}

function Module:Init()
	SaveServerService:AddDrawer(MoneyDrawer)
end

return Module
