-- Is each ride of the test car on one kind of ground only, and how level is it?
-- From the folder of the repository: lune run <this file> .
local loader = require("./load")
local Map = loader.load("SeasonTestMap")
local Places = loader.load("_Places")
local Catalog = loader.load("GroundCatalog")
local V2 = loader.roblox.Vector2
local plan = Map.plan()
for _, ride in Places.getRides() do
	local wanted = Catalog.getById(ride.Ground).Slot
	local across = V2.new(-ride.Way.Y, ride.Way.X)
	local wrong, seen = 0, {}
	local low, high = math.huge, -math.huge
	for ahead = -5, Places.Roll + 5, 2 do
		for side = -3, 3, 3 do
			local place = ride.Place + ride.Way * ahead + across * side
			local slot = Map.getSlot(plan, place)
			if slot ~= wanted then
				wrong += 1
				seen[slot] = (seen[slot] or 0) + 1
			end
			local h = Map.getHeight(place)
			low, high = math.min(low, h), math.max(high, h)
		end
	end
	local text = {}
	for slot, count in seen do
		table.insert(text, `{slot}x{count}`)
	end
	print(
		string.format(
			"%-14s at %4.0f,%5.0f way %.2f,%.2f wrong %d %s heights %.1f..%.1f",
			ride.Ground,
			ride.Place.X,
			ride.Place.Y,
			ride.Way.X,
			ride.Way.Y,
			wrong,
			table.concat(text, " "),
			low,
			high
		)
	)
end
local spots = Places.getShore()
print(#spots, "spots on the shore")
