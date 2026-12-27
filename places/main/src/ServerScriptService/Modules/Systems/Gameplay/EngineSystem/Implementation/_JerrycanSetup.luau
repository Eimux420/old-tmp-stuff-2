--!strict

const CollectionService = game:GetService("CollectionService")

const CanRules = require("./CanRules")
const ColdStartTest = require("./ColdStartTest")
const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

--[[
	The jerrycans in the world. Each says on its button how much petrol is in it, and a
	full one is heavier in the hands than an empty one.
]]
local Module = {}

-- Studs before a developer where the can of the test panel comes
const BEFORE = CFrame.new(0, 0, -3)

local function show(model: Instance)
	local uid = model:GetAttribute("Uid")
	if model:GetAttribute("PartType") ~= CanRules.Type or typeof(uid) ~= "string" then
		return
	end
	local record = ItemServerService:Read(uid)
	if record then
		local litres = CanRules.read(record)
		model:SetAttribute(ItemSharedService.Note, CanRules.describe(litres))
	end
end

local function weigh(player: Player)
	local item = ItemServerService:GetCarried(player)
	if item and item.Record.t == CanRules.Type then
		UseServerService:SetHands(player, CanRules.weigh(CanRules.read(item.Record)))
	end
end

-- Puts one into the hands of a developer.
local function give(player: Player, change: string?)
	local litres = if change then ColdStartTest.Cans[change] else nil
	local character = player.Character
	if litres and character then
		local uid = ItemServerService:Add(FarmServerService:GetKeeperOf(player), {
			Type = CanRules.Type,
			At = character:GetPivot() * BEFORE,
			Values = CanRules.toValues(litres),
		})
		ItemServerService:PickUp(player, uid)
	end
end

function Module:Init()
	CollectionService:GetInstanceAddedSignal(ItemSharedService.Tag):Connect(show)
	for _, model in CollectionService:GetTagged(ItemSharedService.Tag) do
		show(model)
	end
	ItemServerService.Moved:Connect(function(_uid: string, _at: string, player: Player?)
		if player then
			weigh(player)
		end
	end)
	DevToolsServerService:On(ColdStartTest.CanCommand, give)
end

return Module
