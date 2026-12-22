--!strict

--[[
	Tells the seat a humanoid sits in, now and each time it changes, or nil once
	it got up.

	It goes by SeatPart, because the Seated event can't be trusted. The word that
	a player sits can reach their device a frame before the seat does. The event
	then names no seat, and it doesn't come again.
]]
local function watchSeat(humanoid: Humanoid, onChanged: (seat: BasePart?) -> ())
	local seat: BasePart? = nil
	local function check()
		if humanoid.SeatPart ~= seat then
			seat = humanoid.SeatPart
			onChanged(seat)
		end
	end
	humanoid:GetPropertyChangedSignal("SeatPart"):Connect(check)
	check()
end

return watchSeat
