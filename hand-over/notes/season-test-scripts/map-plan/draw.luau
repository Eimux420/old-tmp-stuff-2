-- Writes the map of the season test as a plan, without Studio. From the folder of
-- the repository: lune run <this file> . <folder for the pictures>
-- Then: python draw.py <the same folder>
local fs = require("@lune/fs")
local process = require("@lune/process")
local Load = require("./load")
local Map = Load.load("SeasonTestMap")
local from = os.clock()
local plan = Map.plan()
print(
	string.format(
		"plan of %d x %d cells in %.0f ms",
		plan.Side,
		plan.Side,
		(os.clock() - from) * 1000
	)
)
for name, path in Map.Paths do
	print(string.format("%-14s %5.0f studs", name, Map.getLength(path)))
end
local lane = Map.getLength(Map.Paths.FarmLane)
print("muddy", math.round(lane * (Map.MuddyTo - Map.MuddyFrom)))
fs.writeFile(process.args[2] .. "/slots.bin", buffer.tostring(plan.Slots))
fs.writeFile(process.args[2] .. "/heights.bin", buffer.tostring(plan.Heights))
