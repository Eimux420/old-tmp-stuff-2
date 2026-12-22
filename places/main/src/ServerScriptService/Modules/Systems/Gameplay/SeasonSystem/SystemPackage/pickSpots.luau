--!strict

--[[
	Picks the nearest free spot for each position, in their order, and answers
	with the spots' numbers. When every spot is taken, two share one.
]]
local function pickSpots(positions: { Vector3 }, spots: { CFrame }): { number }
	local picked: { number } = {}
	local isTaken: { [number]: boolean } = {}
	for index, position in positions do
		local best, bestDistance, isBestFree = 0, math.huge, false
		for number, spot in spots do
			local distance = (spot.Position - position).Magnitude
			local isFree = not isTaken[number]
			local isBetter = if isFree == isBestFree then distance < bestDistance else isFree
			if isBetter then
				best, bestDistance, isBestFree = number, distance, isFree
			end
		end
		picked[index] = best
		isTaken[best] = true
	end
	return picked
end

return pickSpots
