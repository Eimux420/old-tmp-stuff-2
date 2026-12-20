--!strict

const DirtTypes = require("./DirtTypes")

-- Every message starts with the vehicle id (u16) and an entry count (u16).
const HEADER_SIZE = 4
-- A layout cell is a position (3 x i16) and a normal (3 x i8).
const LAYOUT_CELL_SIZE = 9
-- A state cell is a kind (u8) and an amount (u8).
const STATE_CELL_SIZE = 2
-- A change is a cell id (u16) and an amount (u8).
const CHANGE_SIZE = 3

-- Positions travel in 0.01-stud steps, which reach 327 studs from the pivot.
const POSITION_SCALE = 100
const NORMAL_SCALE = 127
const AMOUNT_SCALE = 255

const KIND_CODES: { [DirtTypes.DirtKind]: number } = {
	Dust = 0,
	Mud = 1,
}
const KINDS_BY_CODE: { [number]: DirtTypes.DirtKind } = {
	[0] = "Dust",
	[1] = "Mud",
}

type Cell = DirtTypes.Cell
type DirtKind = DirtTypes.DirtKind

local Module = {}

local function createMessage(vehicleId: number, count: number, entrySize: number): buffer
	local data = buffer.create(HEADER_SIZE + count * entrySize)
	buffer.writeu16(data, 0, vehicleId)
	buffer.writeu16(data, 2, count)
	return data
end

local function readHeader(data: buffer): (number, number)
	return buffer.readu16(data, 0), buffer.readu16(data, 2)
end

local function packPosition(value: number): number
	return math.clamp(math.round(value * POSITION_SCALE), -32768, 32767)
end

local function packAmount(amount: number): number
	return math.clamp(math.round(amount * AMOUNT_SCALE), 0, AMOUNT_SCALE)
end

--[[
	Packs where each cell sits, with positions in the vehicle's pivot space.
	Cell ids are the indexes, as in DirtField.
]]
function Module.encodeLayout(vehicleId: number, cells: { Cell }): buffer
	local data = createMessage(vehicleId, #cells, LAYOUT_CELL_SIZE)
	for cellId, cell in cells do
		local offset = HEADER_SIZE + (cellId - 1) * LAYOUT_CELL_SIZE
		buffer.writei16(data, offset, packPosition(cell.Position.X))
		buffer.writei16(data, offset + 2, packPosition(cell.Position.Y))
		buffer.writei16(data, offset + 4, packPosition(cell.Position.Z))
		buffer.writei8(data, offset + 6, math.round(cell.Normal.X * NORMAL_SCALE))
		buffer.writei8(data, offset + 7, math.round(cell.Normal.Y * NORMAL_SCALE))
		buffer.writei8(data, offset + 8, math.round(cell.Normal.Z * NORMAL_SCALE))
	end
	return data
end

function Module.decodeLayout(data: buffer): (number, { Cell })
	local vehicleId, count = readHeader(data)
	local cells = table.create(count)
	for cellId = 1, count do
		local offset = HEADER_SIZE + (cellId - 1) * LAYOUT_CELL_SIZE
		local position = Vector3.new(
			buffer.readi16(data, offset),
			buffer.readi16(data, offset + 2),
			buffer.readi16(data, offset + 4)
		) / POSITION_SCALE
		local normal = Vector3.new(
			buffer.readi8(data, offset + 6),
			buffer.readi8(data, offset + 7),
			buffer.readi8(data, offset + 8)
		).Unit
		cells[cellId] = { Position = position, Normal = normal }
	end
	return vehicleId, cells
end

--[[
	Packs every cell's kind and amount, for a player who just joined or for
	everyone after the vehicle gets dirty again.
]]
function Module.encodeState(vehicleId: number, kinds: { DirtKind }, amounts: { number }): buffer
	local data = createMessage(vehicleId, #amounts, STATE_CELL_SIZE)
	for cellId, amount in amounts do
		local offset = HEADER_SIZE + (cellId - 1) * STATE_CELL_SIZE
		buffer.writeu8(data, offset, KIND_CODES[kinds[cellId]])
		buffer.writeu8(data, offset + 1, packAmount(amount))
	end
	return data
end

function Module.decodeState(data: buffer): (number, { DirtKind }, { number })
	local vehicleId, count = readHeader(data)
	local kinds: { DirtKind } = table.create(count)
	local amounts: { number } = table.create(count)
	for cellId = 1, count do
		local offset = HEADER_SIZE + (cellId - 1) * STATE_CELL_SIZE
		kinds[cellId] = KINDS_BY_CODE[buffer.readu8(data, offset)]
		amounts[cellId] = buffer.readu8(data, offset + 1) / AMOUNT_SCALE
	end
	return vehicleId, kinds, amounts
end

--[[
	Packs the amounts of the cells that changed, keyed by cell id.
]]
function Module.encodeChanges(vehicleId: number, changes: { [number]: number }): buffer
	local count = 0
	for _ in changes do
		count += 1
	end

	local data = createMessage(vehicleId, count, CHANGE_SIZE)
	local offset = HEADER_SIZE
	for cellId, amount in changes do
		buffer.writeu16(data, offset, cellId)
		buffer.writeu8(data, offset + 2, packAmount(amount))
		offset += CHANGE_SIZE
	end
	return data
end

function Module.decodeChanges(data: buffer): (number, { [number]: number })
	local vehicleId, count = readHeader(data)
	local changes = {}
	for index = 1, count do
		local offset = HEADER_SIZE + (index - 1) * CHANGE_SIZE
		changes[buffer.readu16(data, offset)] = buffer.readu8(data, offset + 2) / AMOUNT_SCALE
	end
	return vehicleId, changes
end

return Module
