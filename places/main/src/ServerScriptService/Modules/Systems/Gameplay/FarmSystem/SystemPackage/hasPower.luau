--!strict

const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")

const BATTERY = "battery"
const CHARGE = "chg"

--[[
	Whether the battery in a car is tight and gives any current. The old one from the
	barn fits too, but it is broken.
]]
local function hasPower(carUid: string): boolean
	local uid = PartServerService:PartIn(carUid, BATTERY)
	local record = if uid then ItemServerService:Read(uid) else nil
	if record == nil or not PartServerService:IsTight(carUid, BATTERY) then
		return false
	end
	local ofType = PartValues.ByType[record.t]
	local value = if ofType then ofType[CHARGE] else nil
	local saved = if record.x then record.x[CHARGE] else nil
	local charge = saved or (if value then value.Default else nil) or 0
	return record.c > 0 and charge > 0
end

return hasPower
