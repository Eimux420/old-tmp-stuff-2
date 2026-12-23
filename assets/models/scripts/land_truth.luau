--!nocheck
--[[
	Runs the game's own `_Ground.luau` outside of Studio and writes down what it says about many places, so that
	`check_land.py` can compare. It only reads the game's files.

	lune run land_truth.luau <the MapSystem folder> <file for the numbers> [land.json]

	With `land.json` it makes the change that docs/specs/land-models.md asks for, with `land_reader.luau`, and also says how
	long the whole land takes.
]]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local serde = require("@lune/serde")

local folder, out, new = process.args[1], process.args[2], process.args[3]
local Reader = new
	and luau.load(
		luau.compile(fs.readFile("land_reader.luau"), { optimizationLevel = 2 }),
		{ debugName = "land_reader", codegenEnabled = true }
	)()
local Land = new and Reader.new(serde.decode("json", fs.readFile(new)))
local loaded = {}
local slots = {
	Lane = 24,
	Bog = 27,
	Field = 28,
	ForestFloor = 29,
	Shore = 30,
	LoopRoad = 23,
	VillageStreet = 32,
}

local function open(path: string): any
	if loaded[path] then
		return loaded[path]
	end
	local source = fs.readFile(`{folder}/{path}.luau`):gsub("\nconst ", "\nlocal ")
	local function need(name: string): any
		if name:find("GroundCatalog") then
			return {
				getById = function(id: string)
					return { Slot = slots[id] }
				end,
			}
		end
		return open("SystemPackage/" .. name:match("[^/]+$"))
	end
	if new and path:find("_Ground") then
		-- The grey hills go, and the new ones come after the beach.
		local from = source:find("\tlocal rise = smooth", 1, true)
		local to = source:find("\tif inland < 0 then", from, true)
		assert(from and to, "_Ground.luau has changed")
		source = source:sub(1, from - 1) .. source:sub(to)
		local last = "return height + (MapCatalog.Ice + 0.4 - height) * (1 - smooth(inland / 80))"
		local at = source:find(last, 1, true)
		assert(at, "_Ground.luau has changed")
		source = source:sub(1, at - 1)
			.. "return Land.getHeight(place.X, place.Y, height + (MapCatalog.Ice + 0.4 - height) * (1 - smooth(inland / 80)), inland)"
			.. source:sub(at + #last)
	end
	loaded[path] = luau.load(luau.compile(source), {
		debugName = path,
		environment = setmetatable(
			{
				require = need,
				Land = Land,
				Vector2 = roblox.Vector2,
				Vector3 = roblox.Vector3,
				CFrame = roblox.CFrame,
			},
			{ __index = getfenv() }
		),
	})()
	return loaded[path]
end

local Ground = open("Implementation/_MapSetup/_Ground")
local lines = {}
local state = 1995
local function chance(low: number, high: number): number
	state = (state * 1103515245 + 12345) % 2147483648
	return low + (high - low) * (state / 2147483648)
end
for _ = 1, 6000 do
	local place = roblox.Vector2.new(chance(-3950, 850), chance(-6850, -2400))
	local height, slot = Ground.read(place)
	local ground = if Land then Land.getGround(place.X, place.Y) else "-"
	table.insert(
		lines,
		string.format(
			"%.6f %.6f %.6f %.6f %.6f %d %s",
			place.X,
			place.Y,
			Ground.getDistance(place),
			Ground.getInland(place),
			height,
			slot,
			ground
		)
	)
end
if Land then
	-- As many cells as the 149 pieces of land have
	local from, sum = os.clock(), 0
	for number = 0, 149 * 64 * 64 - 1 do
		local x, z = -3900 + 4 * (number % 1200), -6800 + 4 * (number // 1200) * 2
		sum += Land.getHeight(x, z, 6, 100)
	end
	print(string.format("the reader takes %.1f s here for the whole land", os.clock() - from))
end
fs.writeFile(out, table.concat(lines, "\n") .. "\n")
print(`{#lines} places`)
