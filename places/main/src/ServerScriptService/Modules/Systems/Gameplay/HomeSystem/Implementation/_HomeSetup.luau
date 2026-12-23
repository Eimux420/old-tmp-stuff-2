--!strict

const BarnRules = require("../SystemPackage/BarnRules")
const DoorServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorServerService"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const HomeServerService = require("../SystemPackage/HomeServerService")
const HouseRules = require("../SystemPackage/HouseRules")
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const Rooms = require("./Rooms")
const StoveView = require("./StoveView")
const SurvivalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

--[[
	Makes the house of every farm a home: a stove that one tap lights, a woodbox
	that gets emptier, and rooms with an air of their own.
]]
local Module = {}

-- Studs from the stove's middle. That is 6 from its front, so whoever can put a
-- log in gets warm there too.
const STOVE_REACH = 7.5
const STOVE_FRONT_REACH = 6
-- Studs from the work lamp. That is the whole Kettu, and the wheels at the wall.
const LAMP_REACH = 24

const views: { [string]: StoveView.StoveView? } = {}

local function stoveUse(farmId: string): string
	return `{farmId}:Stove`
end

local function show(farmId: string)
	local house, view = HomeServerService:GetHouse(farmId), views[farmId]
	if house == nil or view == nil then
		return
	end
	local isBurning = HouseRules.isBurning(house)
	StoveView.show(view, isBurning, house.Logs)
	UseServerService:SetText(
		stoveUse(farmId),
		if isBurning then "Add a log" else "Light the stove",
		if house.Logs == 1 then "1 log left" else `{house.Logs} logs left`
	)
end

local function onUseStove(player: Player, farmId: string)
	local no = HomeServerService:AddLog(player, farmId)
	if no then
		HudServerService:Refuse(player, no)
	end
end

local function open(farmId: string)
	local stove = FarmServerService:Find(farmId, "Stove")
	assert(stove, `the farm {farmId} has no stove`)
	HomeServerService:Open(farmId, {
		IsHouseOpen = function()
			return DoorServerService:IsOpen(`{farmId}:House`)
		end,
		IsBarnOpen = function()
			return DoorServerService:IsOpen(`{farmId}:Barn`)
		end,
	})
	local view = StoveView.new(stove, FarmServerService:Find(farmId, "Woodbox"))
	views[farmId] = view
	UseServerService:Add({
		Id = stoveUse(farmId),
		At = view.Door,
		Text = "Light the stove",
		Reach = STOVE_FRONT_REACH,
		FarmId = farmId,
		OnUse = function(player: Player)
			onUseStove(player, farmId)
		end,
	})
	show(farmId)
end

local function close(farmId: string)
	UseServerService:Remove(stoveUse(farmId))
	views[farmId] = nil
	HomeServerService:Close(farmId)
end

local function airAround(_player: Player, body: Vector3): number?
	for _, farm in FarmServerService:GetFarms() do
		local house = HomeServerService:GetHouse(farm.Id)
		if house and Rooms.isInside(FarmServerService:Find(farm.Id, "House"), body) then
			local stove = FarmServerService:Find(farm.Id, "Stove")
			return HouseRules.exposure(house, Rooms.isNear(stove, body, STOVE_REACH))
		elseif Rooms.isInside(FarmServerService:Find(farm.Id, "Barn"), body) then
			local air = HomeServerService:GetBarn(farm.Id)
			local lamp = FarmServerService:Find(farm.Id, "WorkLamp")
			return if air
				then BarnRules.exposure(air, Rooms.isNear(lamp, body, LAMP_REACH))
				else nil
		end
	end
	return nil
end

function Module:Init()
	HomeServerService.Changed:Connect(show)
	FarmServerService.Ready:Connect(open)
	FarmServerService.Gone:Connect(close)
end

function Module:Start()
	-- After the cars, which add theirs in Init: a car in the barn has its own air.
	SurvivalServerService:AddShelter(airAround)
end

return Module
