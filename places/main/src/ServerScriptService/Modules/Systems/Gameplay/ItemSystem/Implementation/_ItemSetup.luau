--!strict

const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)

const ItemModels = require("./ItemModels")
const ItemServerService = require("../SystemPackage/ItemServerService")
const ItemSharedService = require("../SystemPackage/ItemSharedService")
const TryThings = require("./_TryThings")

--[[
	Gives the item system the looks of the Kettu's parts, and every vehicle in
	the world that has cargo places.

	A vehicle's Uid attribute is its id in the save. Whoever puts a farm's van
	out sets it before VehicleServerService:AddCar. A van without one, such as
	the one in the village, gets an id that no save uses.
]]
local Module = {}

local strays = 0

local function onCar(car: Model)
	local block = car.PrimaryPart
	if block == nil or #ItemSharedService:CargoPoints(block) == 0 then
		return
	end
	local uid = car:GetAttribute("Uid")
	if typeof(uid) == "string" then
		ItemServerService:AddCargo(uid, car)
	else
		strays += 1
		ItemServerService:AddCargo(`stray{strays}`, car)
		TryThings.layBeside(car)
	end
end

function Module:Init()
	ItemServerService:SetModels(ItemModels.build)
	VehicleServerService.CarAdded:Connect(onCar)
end

return Module
