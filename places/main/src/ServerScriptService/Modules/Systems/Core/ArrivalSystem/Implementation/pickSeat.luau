--!strict

const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)

-- The best one first: at the window beside the driver, then between the two, then
-- on the box in the back.
const GUEST_SEATS = { "PassengerSeat", "MiddleSeat", "CargoSeat" }

--[[
	The free seat of the van for somebody who arrives in it, or nil. A guest never
	gets the wheel.
]]
local function pickSeat(van: Model, isDriver: boolean): Seat?
	local names: { string } = if isDriver then { VehicleSharedService.DriverSeat } else GUEST_SEATS
	for _, name in names do
		local seat = van:FindFirstChild(name)
		if seat and seat:IsA("Seat") and seat.Occupant == nil then
			return seat
		end
	end
	return nil
end

return pickSeat
