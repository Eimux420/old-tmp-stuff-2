--!strict

const SeasonGround = require("../SystemPackage/SeasonGround")
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)

-- Tells the cars' wheels which ground they stand on, on both sides.
local Module = {}

function Module:Init()
	VehicleSharedService:SetGroundReader(SeasonGround.getSurface)
end

return Module
