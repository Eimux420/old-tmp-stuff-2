--!strict
--!native
--!optimize 2

const VOXEL = 4
-- Terrain thinner than 64 studs can go missing on a device while it loads.
const BOTTOM = -88
-- Under this height all of the ground is the same.
const DEEP = -24
-- Terrain stands this much higher than what is written.
const RISE = VOXEL / 2

-- The height of the ground and the number of its terrain slot in one cell. The
-- cells count from 0, east and south of the corner.
export type Read = (column: number, row: number) -> (number, number)

--[[
	Writes land into the terrain, in cells of one voxel.
]]
local Module = {}

Module.Voxel = VOXEL
-- Cells along each side of a piece that is written at once. A bigger one holds
-- the server up.
Module.Chunk = 64

type Channel = { { { number } } }

--[[
	Writes one piece of land, whose north-west corner is a place in studs of the
	world. Everything lower than water is under it.
]]
function Module.write(corner: Vector2, columns: number, rows: number, water: number, read: Read)
	assert(columns <= Module.Chunk and rows <= Module.Chunk, "A piece is one chunk at most")
	const HEIGHTS = buffer.create(4 * columns * rows)
	const SLOTS = buffer.create(columns * rows)
	local highest = water
	for column = 0, columns - 1 do
		for row = 0, rows - 1 do
			local height, slot = read(column, row)
			local cell = column * rows + row
			buffer.writef32(HEIGHTS, 4 * cell, height - RISE)
			buffer.writeu8(SLOTS, cell, slot)
			highest = math.max(highest, height - RISE)
		end
	end
	local layers = math.ceil((highest - DEEP) / VOXEL)

	local solids: Channel = table.create(columns)
	local amounts: Channel = table.create(columns)
	local waters: Channel = table.create(columns)
	for column = 1, columns do
		local first = (column - 1) * rows - 1
		local solidLayers: { { number } } = table.create(layers)
		local amountLayers: { { number } } = table.create(layers)
		local waterLayers: { { number } } = table.create(layers)
		for layer = 1, layers do
			local bottom = DEEP + (layer - 1) * VOXEL
			local isUnderWater = bottom < water
			local solidRow = table.create(rows, 0)
			local amountRow = table.create(rows, 0)
			local waterRow = table.create(rows, 0)
			for row = 1, rows do
				local height = buffer.readf32(HEIGHTS, 4 * (first + row))
				local amount = math.clamp((height - bottom) / VOXEL, 0, 1)
				if amount > 0 then
					solidRow[row] = buffer.readu8(SLOTS, first + row)
					amountRow[row] = amount
				end
				if isUnderWater and amount < 1 then
					waterRow[row] = 1
				end
			end
			solidLayers[layer] = solidRow
			amountLayers[layer] = amountRow
			waterLayers[layer] = waterRow
		end
		solids[column] = solidLayers
		amounts[column] = amountLayers
		waters[column] = waterLayers
	end

	local terrain = workspace.Terrain
	local from = Vector3.new(corner.X, DEEP, corner.Y)
	local size = Vector3.new(columns, layers, rows) * VOXEL
	terrain:WriteVoxelChannels(Region3.new(from, from + size), VOXEL, {
		SolidMaterialIndex = solids,
		SolidOccupancy = amounts,
		LiquidOccupancy = waters,
	})
	local below = Vector3.new(size.X, DEEP - BOTTOM, size.Z)
	terrain:FillBlock(
		CFrame.new(from + Vector3.new(size.X, BOTTOM - DEEP, size.Z) / 2),
		below,
		Enum.Material.Ground
	)
end

-- Gives all water of the game the look of a lake.
function Module.styleWater()
	local terrain = workspace.Terrain
	terrain.WaterColor = Color3.fromRGB(34, 84, 104)
	terrain.WaterReflectance = 0.6
	terrain.WaterTransparency = 0.35
	terrain.WaterWaveSize = 0.12
	terrain.WaterWaveSpeed = 8
end

return Module
