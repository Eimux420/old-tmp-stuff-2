--!strict

const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)

-- The air outside in half degrees, so it changes now and then and not always.
local function readAir(): number
	return math.round(ClockSharedService:GetAir() * 2) / 2
end

return readAir
