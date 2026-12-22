--!strict

const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)

-- Seconds
const MOST_WAITING = 5

-- The type check can't call Sit on either of two classes at once.
local function sit(humanoid: Humanoid, seat: Seat | VehicleSeat)
	if seat:IsA("VehicleSeat") then
		seat:Sit(humanoid)
		return
	end
	VehicleServerService:LetIn(seat, humanoid)
	seat:Sit(humanoid)
end

--[[
	Seats somebody once the seat is free, and answers whether they sit in it.
	Whoever got out of it a moment ago still counts as sitting there.
]]
local function sitDownAsync(humanoid: Humanoid, seat: Seat | VehicleSeat): boolean
	local ends = os.clock() + MOST_WAITING
	while seat.Occupant ~= humanoid and os.clock() < ends do
		if not seat.Occupant and not humanoid.Sit then
			sit(humanoid, seat)
		end
		task.wait()
	end
	return seat.Occupant == humanoid
end

return sitDownAsync
