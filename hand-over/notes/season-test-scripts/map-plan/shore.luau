-- Finds level places for a ride along the shore.
-- From the folder of the repository: lune run <this file> .
local loader = require("./load")
local Map = loader.load("SeasonTestMap")
local V2 = loader.roblox.Vector2
local plan = Map.plan()
for south = -800, 800, 40 do
	for off = 14, 24, 2 do
		local east = math.round(Map.getShore(south + 12) + off)
		local wrong, low, high = 0, math.huge, -math.huge
		for ahead = -7, 31, 2 do
			for side = -4, 4, 2 do
				local place = V2.new(east + side, south + ahead)
				if Map.getSlot(plan, place) ~= 30 then
					wrong += 1
				end
				local h = Map.getHeight(place)
				low, high = math.min(low, h), math.max(high, h)
			end
		end
		if wrong == 0 and high - low < 1.9 then
			print(south, east, string.format("%.2f..%.2f", low, high))
		end
	end
end
