--!nocheck
--[[
	Runs the game's own `_Ground.luau` outside of Studio and writes down what it says about many places, so that
	`check_land.py` can compare. It only reads the game's files.

	lune run land_truth.luau <the MapSystem folder> <file for the numbers>
]]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local folder, out = process.args[1], process.args[2]
local loaded = {}
local slots = { Lane = 24, Bog = 27, Field = 28, ForestFloor = 29, Shore = 30, LoopRoad = 23, VillageStreet = 32 }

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
	loaded[path] = luau.load(luau.compile(source), {
		debugName = path,
		environment = setmetatable(
			{ require = need, Vector2 = roblox.Vector2, Vector3 = roblox.Vector3, CFrame = roblox.CFrame },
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
	table.insert(
		lines,
		string.format(
			"%.6f %.6f %.6f %.6f %.6f %d",
			place.X, place.Y, Ground.getDistance(place), Ground.getInland(place), height, slot
		)
	)
end
fs.writeFile(out, table.concat(lines, "\n") .. "\n")
print(`{#lines} places`)
