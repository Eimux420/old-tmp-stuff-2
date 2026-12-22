--!strict

--[[
	Moves bolt rings apart on the screen where they would overlap, so a finger
	can hit each one (file 01, section 5.2). The same bolts always give the
	same places, so rings do not shake while the camera moves.
]]

-- More rounds bring crowded rings nearer to their full gap. A ring of 8 bolts
-- is settled well before the last one.
const ROUNDS = 24
-- How much of an overlap one round takes away. Below 1, because a ring with
-- neighbours on both sides is pushed by each of them.
const PUSH = 0.6
-- Two rings this close count as on the same spot.
const SAME = 0.01
-- An overlap of less than half a pixel shows on no screen.
const HAIR = 0.5

local Module = {}

--[[
	Fills places with a place for each bolt's ring: on the bolt itself where
	there is room, and otherwise at least gap away from the other rings. All
	of them stay between low and high.
]]
function Module.spread(
	bolts: { Vector2 },
	gap: number,
	low: Vector2,
	high: Vector2,
	places: { Vector2 }
)
	table.clear(places)
	-- The edges come first: they can push rings together that were apart.
	for index, bolt in bolts do
		places[index] = bolt:Max(low):Min(high)
	end
	local pushes = table.create(#bolts, Vector2.zero)
	for _ = 1, ROUNDS do
		local isClear = true
		for one = 1, #places do
			for two = one + 1, #places do
				local apart = places[two] - places[one]
				local distance = apart.Magnitude
				if gap - distance > HAIR then
					isClear = false
					local way = if distance > SAME
						then apart / distance
						else Vector2.new(math.cos(one + two), math.sin(one + two))
					local push = way * (gap - distance) / 2 * PUSH
					pushes[one] -= push
					pushes[two] += push
				end
			end
		end
		for index, push in pushes do
			places[index] = (places[index] + push):Max(low):Min(high)
			pushes[index] = Vector2.zero
		end
		if isClear then
			break
		end
	end
end

return Module
