--!strict

--[[
	Tells the seat a humanoid sits in, now and each time it changes, or nil once
	it got up.

	It goes by SeatPart, because the seat that the Seated event names can't be
	trusted. The word that a player sits can reach their device a frame before
	the seat does. The event then names no seat, and it doesn't come again.

	SeatPart alone won't do either. Roblox sometimes leaves it set after a player
	got up (devforum.roblox.com/t/3657125), and then only Sit says so.
]]
local function watchSeat(humanoid: Humanoid, onChanged: (seat: BasePart?) -> ())
	local seat: BasePart? = nil
	local function check()
		local now = if humanoid.Sit then humanoid.SeatPart else nil
		if now ~= seat then
			seat = now
			onChanged(now)
		end
	end
	humanoid:GetPropertyChangedSignal("SeatPart"):Connect(check)
	humanoid.Seated:Connect(check)
	humanoid:GetPropertyChangedSignal("Sit"):Connect(function()
		-- It turns false while the seat still holds the player. Whoever moved
		-- them then would move the car along.
		if humanoid.Sit then
			check()
		end
	end)
	check()
end

return watchSeat
