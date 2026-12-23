--!strict
--!native
--!optimize 2

-- A place on a road, the way the road goes there, and how many studs of road
-- lie before it.
export type Step = { Place: Vector2, Way: Vector2, Along: number }

-- Studs between two places that the length is measured with
const FINE = 2

--[[
	The smooth curve through the points of a road.
]]
local Module = {}

-- The place at part t, from 0 to 1, between the points from and to, and the
-- way there. A Catmull-Rom curve.
local function bend(
	before: Vector2,
	from: Vector2,
	to: Vector2,
	after: Vector2,
	t: number
): (Vector2, Vector2)
	local first, second = to - before, 2 * before - 5 * from + 4 * to - after
	local third = 3 * from - before - 3 * to + after
	return 0.5 * (2 * from + first * t + second * t ^ 2 + third * t ^ 3),
		(first + 2 * second * t + 3 * third * t ^ 2).Unit
end

--[[
	The steps along the curve, gap studs of road apart, from the first point to
	the last one. The last step may be a little shorter.
]]
function Module.walk(points: { Vector2 }, gap: number): { Step }
	assert(#points >= 2, "A road needs two points")
	local steps: { Step } = { { Place = points[1], Way = Vector2.zero, Along = 0 } }
	local along, last, way = 0, points[1], Vector2.zero
	for index = 1, #points - 1 do
		local from, to = points[index], points[index + 1]
		local before, after = points[index - 1] or from, points[index + 2] or to
		local count = math.max(math.ceil((to - from).Magnitude / FINE), 1)
		if index == 1 then
			local _, start = bend(before, from, to, after, 0)
			steps[1].Way = start
		end
		for number = 1, count do
			local place, newWay = bend(before, from, to, after, number / count)
			local length = (place - last).Magnitude
			while #steps * gap <= along + length do
				local wanted = #steps * gap
				table.insert(steps, {
					Place = last:Lerp(place, (wanted - along) / length),
					Way = newWay,
					Along = wanted,
				})
			end
			along += length
			last, way = place, newWay
		end
	end
	if along - steps[#steps].Along > 0.01 then
		table.insert(steps, { Place = last, Way = way, Along = along })
	end
	return steps
end

return Module
