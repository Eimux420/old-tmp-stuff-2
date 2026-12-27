--!strict

--[[
	Where the frost lies on a windscreen: in soft patches, each of which is there once
	more of the glass is covered than its own share. So the whole picture follows
	from that one number, and everybody in the van has the same one.

	The frost comes from the top edge down, and it reaches least far before people's
	eyes. It melts the other way round, as over the vents of a heater.
]]
local Module = {}

export type Patch = {
	-- The share of covered glass from which on it is there
	From: number,
	-- Its middle, as parts of the glass from the left and from the top
	X: number,
	Y: number,
	-- As a part of the glass's width
	Size: number,
	-- Degrees
	Turn: number,
}

const COLUMNS, ROWS = 20, 11
-- The same picture every time
const SEED = 7
-- How far beside its place a patch can lie, as a part of a column and of a row
const ASTRAY = 0.4
-- How uneven the edge of the frost is, as a part of the glass's height
const ROUGH = 0.08
-- How many columns wide the patches are. They have to lie on each other, because one
-- alone is thin.
const SMALLEST, LARGEST = 2.1, 4.2
-- How far down the frost reaches before the eyes, and where nobody looks. Only what
-- the two are to each other counts.
const SHORTEST, LONGEST = 0.35, 1.8
-- The share of the glass that gets covered while one patch comes in
const SOFT = 0.05

-- How near a place is to the middle of somebody's view, from 0 to 1
local function nearEyes(x: number, eyes: { number }, wide: number): number
	local near = 0
	for _, eye in eyes do
		near = math.max(near, math.exp(-(((x - eye) / wide) ^ 2)))
	end
	return near
end

--[[
	The patches for glass of which no more than most gets covered. eyes says where
	people look through it, as parts of its width, and wide how wide their view stays.
]]
function Module.place(eyes: { number }, wide: number, most: number): { Patch }
	local random = Random.new(SEED)
	local places: { { Order: number, Patch: Patch } } = {}
	for row = 1, ROWS do
		for column = 1, COLUMNS do
			local x = (column - 0.5 + random:NextNumber(-ASTRAY, ASTRAY)) / COLUMNS
			local y = (row - 0.5 + random:NextNumber(-ASTRAY, ASTRAY)) / ROWS
			local reach = math.lerp(LONGEST, SHORTEST, nearEyes(x, eyes, wide))
			table.insert(places, {
				Order = (y + random:NextNumber(-ROUGH, ROUGH)) / reach,
				Patch = {
					From = 0,
					X = x,
					Y = y,
					Size = random:NextNumber(SMALLEST, LARGEST) / COLUMNS,
					Turn = random:NextNumber(0, 360),
				},
			})
		end
	end
	table.sort(places, function(a, b): boolean
		return a.Order < b.Order
	end)
	local patches: { Patch } = {}
	for index, place in places do
		place.Patch.From = (index - 1) / #places
		if place.Patch.From < most then
			table.insert(patches, place.Patch)
		end
	end
	return patches
end

--[[
	How much of a patch is there, from 0 to 1, when this share of the glass is
	covered.
]]
function Module.strength(patch: Patch, cover: number): number
	return math.clamp((cover - patch.From) / SOFT, 0, 1)
end

return Module
