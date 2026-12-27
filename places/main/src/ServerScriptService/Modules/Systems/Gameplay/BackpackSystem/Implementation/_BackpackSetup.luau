--!strict

const Players = game:GetService("Players")

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)

const BackpackDrawer = require("./BackpackDrawer")
const BackpackServerService = require("../SystemPackage/BackpackServerService")
const BackpackTest = require("./BackpackTest")

--[[
	Tells the backpack service where a player's food is kept, and lets them eat it. It
	does what the test panel's food buttons ask for as well.
]]
local Module = {}

const LOOKS_A_SECOND = 10

function Module:Init()
	BackpackServerService:Use(BackpackDrawer)
	NetServerService:On("Use", function(player: Player, foodId: string)
		BackpackServerService:Eat(player, foodId, os.clock())
	end)
	SaveServerService.FarmOpened:Connect(function(_farmId: string, owner: Player)
		BackpackServerService:AddPlayer(owner)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		BackpackServerService:RemovePlayer(player)
	end)
	DevToolsServerService:On(BackpackTest.Command, function(player: Player, args: string?)
		if args and table.find(BackpackTest.Foods, args) then
			BackpackServerService:Add(player, args)
		end
	end)
end

function Module:Start()
	SchedulerSharedService:Every("Meals", LOOKS_A_SECOND, function()
		BackpackServerService:Update(os.clock())
	end)
end

return Module
