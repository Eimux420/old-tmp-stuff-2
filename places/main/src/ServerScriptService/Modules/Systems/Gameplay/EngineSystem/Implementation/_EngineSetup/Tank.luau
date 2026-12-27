--!strict

const FuelRules = require("../../SystemPackage/FuelRules")
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const VehiclesDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/VehiclesDrawer"
)

type VehicleRecord = Types.VehicleRecord

--[[
	The petrol of a van in its farm's record, in litres. uid is the van's id. One
	that belongs to no farm, such as on the test ground, has no record.
]]
local Module = {}

-- Its key among the vehicle's values in Data/PartValues
const FUEL = "fuel"

local function findRecord(uid: string): VehicleRecord?
	local farmId = ThingId.farmOf(uid)
	local vehicles = if farmId then SaveServerService:FarmDrawer(farmId, VehiclesDrawer) else nil
	if vehicles == nil then
		return nil
	end
	for _, vehicle in vehicles do
		if vehicle.v == uid then
			return vehicle
		end
	end
	return nil
end

function Module.read(uid: string): number
	local record = findRecord(uid)
	return (if record then record.x[FUEL] else nil) or FuelRules.New
end

function Module.write(uid: string, litres: number)
	local record = findRecord(uid)
	if record then
		record.x[FUEL] = math.round(100 * litres) / 100
	end
end

return Module
