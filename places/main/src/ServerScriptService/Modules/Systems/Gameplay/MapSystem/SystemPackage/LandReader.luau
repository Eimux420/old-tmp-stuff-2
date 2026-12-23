--!strict
--!native
--!optimize 2

--[[
	Reads `land.json`: how much higher the new land lies than the land under the
	roads, where the streams run, and what kind of ground is where. The coder can
	take this file as it is (docs/specs/land-models.md).
]]
local DIGITS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+/"

export type File = {
	x: number,
	z: number,
	step: number,
	columns: number,
	rows: number,
	parts: number,
	lift: { string },
	ground: { string },
	grounds: { [string]: string },
	streams: { { name: string, half: number, bank: number, points: { { number } } } },
}

local function smooth(t: number): number
	local part = math.clamp(t, 0, 1)
	return part * part * (3 - 2 * part)
end

local function new(file: File)
	local columns, rows, step = file.columns, file.rows, file.step
	local value: { [number]: number } = {}
	for number = 1, #DIGITS do
		value[string.byte(DIGITS, number)] = number - 1
	end
	local lifts = buffer.create(4 * columns * rows)
	for row, line in file.lift do
		for column = 0, columns - 1 do
			local high, low = string.byte(line, 2 * column + 1, 2 * column + 2)
			local lift = (64 * value[high] + value[low]) / file.parts
			buffer.writef32(lifts, 4 * ((row - 1) * columns + column), lift)
		end
	end

	-- The soft curve through the four points of one row around a place
	local function along(row: number, column: number, a: number, b: number, c: number, d: number)
		local first = 4 * (row * columns + column)
		return a * buffer.readf32(lifts, first - 4)
			+ b * buffer.readf32(lifts, first)
			+ c * buffer.readf32(lifts, first + 4)
			+ d * buffer.readf32(lifts, first + 8)
	end

	-- Which points have only 0 around them. Most places near a road do.
	local flat = buffer.create(columns * rows)
	for row = 1, rows - 3 do
		for column = 1, columns - 3 do
			local most = 0
			for south = row - 1, row + 2 do
				for east = column - 1, column + 2 do
					most = math.max(most, buffer.readf32(lifts, 4 * (south * columns + east)))
				end
			end
			buffer.writeu8(flat, row * columns + column, if most == 0 then 1 else 0)
		end
	end

	local function getLift(x: number, z: number): number
		local east, south = (x - file.x) / step, (z - file.z) / step
		local column, row = math.floor(east), math.floor(south)
		if column < 1 or row < 1 or column > columns - 3 or row > rows - 3 then
			return 0
		end
		if buffer.readu8(flat, row * columns + column) == 1 then
			return 0
		end
		local f, g = east - column, south - row
		local f2, g2, f0, g0 = f * f, g * g, 1 - f, 1 - g
		local f3, g3 = f2 * f, g2 * g
		local a, b = f0 * f0 * f0 / 6, (3 * f3 - 6 * f2 + 4) / 6
		local c, d = (3 * (f + f2 - f3) + 1) / 6, f3 / 6
		return g0 * g0 * g0 / 6 * along(row - 1, column, a, b, c, d)
			+ (3 * g3 - 6 * g2 + 4) / 6 * along(row, column, a, b, c, d)
			+ (3 * (g + g2 - g3) + 1) / 6 * along(row + 1, column, a, b, c, d)
			+ g3 / 6 * along(row + 2, column, a, b, c, d)
	end

	local boxes: { { number } } = {}
	for number, stream in file.streams do
		local box = { math.huge, math.huge, -math.huge, -math.huge }
		for _, point in stream.points do
			box[1], box[2] = math.min(box[1], point[1]), math.min(box[2], point[2])
			box[3], box[4] = math.max(box[3], point[1]), math.max(box[4], point[2])
		end
		boxes[number] = box
	end

	-- Studs to the middle of a stream that is near, how high its ice lies there,
	-- and which stream it is.
	local function getStream(x: number, z: number): (number, number, number)
		local nearest, level, which = math.huge, 0, 0
		for number, stream in file.streams do
			local box, reach = boxes[number], stream.half + stream.bank
			if
				x < box[1] - reach
				or z < box[2] - reach
				or x > box[3] + reach
				or z > box[4] + reach
			then
				continue
			end
			for index = 1, #stream.points - 1 do
				local from, to = stream.points[index], stream.points[index + 1]
				local wayX, wayZ = to[1] - from[1], to[2] - from[2]
				local part = ((x - from[1]) * wayX + (z - from[2]) * wayZ)
					/ (wayX * wayX + wayZ * wayZ)
				part = math.clamp(part, 0, 1)
				local offX, offZ = x - from[1] - part * wayX, z - from[2] - part * wayZ
				local distance = math.sqrt(offX * offX + offZ * offZ)
				if distance < nearest then
					nearest, level, which = distance, from[3] + part * (to[3] - from[3]), number
				end
			end
		end
		return nearest, level, which
	end

	local Land = {}

	--[[
		The height of the new land at a place. Height is what `_Ground.luau` works
		out there without its grey hills, and inland the studs from the shore.
	]]
	function Land.getHeight(x: number, z: number, height: number, inland: number): number
		if inland <= 0 then
			return height
		end
		local land = height + getLift(x, z) * smooth(inland / 24)
		local distance, level, which = getStream(x, z)
		if which == 0 then
			return land
		end
		local stream = file.streams[which]
		if distance >= stream.half + stream.bank then
			return land
		end
		local cut = level + (land - level) * smooth((distance - stream.half) / stream.bank)
		return math.min(land, cut)
	end

	-- Is there the ice of a stream at a place?
	function Land.isStream(x: number, z: number): boolean
		local distance, _, which = getStream(x, z)
		return which > 0 and distance < file.streams[which].half
	end

	-- The kind of ground at a place that is no road, no lane and no yard, by its id
	-- in GroundCatalog. Its edges wind a little, or they would go in steps.
	function Land.getGround(x: number, z: number): string
		local east = x + 26 * math.noise(x / 60, z / 60, 3.7)
		local south = z + 26 * math.noise(x / 60, z / 60, 8.2)
		local column = math.clamp(math.round((east - file.x) / step), 0, columns - 1)
		local row = math.clamp(math.round((south - file.z) / step), 0, rows - 1)
		return file.grounds[string.sub(file.ground[row + 1], column + 1, column + 1)]
	end

	return Land
end

return { new = new }
