--!strict

-- Seconds
const MOST_WAITING = 5

-- Written twice because the type check can't call Sit on either of two classes.
local function sit(humanoid: Humanoid, seat: Seat | VehicleSeat)
	if seat:IsA("VehicleSeat") then
		seat:Sit(humanoid)
	elseif seat:IsA("Seat") then
		seat:Sit(humanoid)
	end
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
