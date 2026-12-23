--!strict

const Directions = require("../../SystemPackage/Directions")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const Ground = require("./_Ground")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const Roads = require("../../SystemPackage/Roads")

-- How long and how wide the models are
const LENGTH = 23
const END_LENGTH = 15
const WIDTH = 5.4
-- How far a bank lies over the edge of the road
const OVER_EDGE = 0.6
-- From one bank to the next, and from the corner of a lane's mouth to the next
const STEP = 20
-- A bank this close to the one after a corner would be the same one twice.
const SAME = 3

const NAMES = {
	"snow_bank_a",
	"snow_bank_b",
	"snow_bank_end_left",
	"snow_bank_end_right",
	"snow_bank_corner",
}

type Lane = {
	Side: number,
	-- Where its mouth goes from and to on the loop road, and on the lane for each
	-- of its sides. Everything in it is done by the mouth.
	OnLoop: NumberRange,
	OnLane: { [number]: number },
}

--[[
	The finished banks of ploughed snow. They follow the ground, run out where a
	row ends, and go around the corners where a lane begins.
]]
local Module = {}

local function flat(way: Vector2): Vector3
	return Vector3.new(way.X, 0, way.Y)
end

-- To the right of somebody who goes this way
local function rightOf(way: Vector2): Vector2
	return Vector2.new(-way.Y, way.X)
end

local function offOf(spot: Roads.Spot, width: number): number
	return (spot.Piece.Width + width) / 2 - OVER_EDGE
end

--[[
	Whether every model of a bank is in the game.
]]
function Module.has(): boolean
	for _, name in NAMES do
		if not Models:Has(name) then
			return false
		end
	end
	return true
end

--[[
	The model for one bank. side is 1 on the right of the road. isAfter says
	whether the row goes on ahead of it, and isBefore the same behind it.
]]
function Module.pick(side: number, isBefore: boolean, isAfter: boolean, dice: number): string
	if isBefore == isAfter then
		return if dice < 0.5 then "snow_bank_a" else "snow_bank_b"
	end
	-- Left and right are those of somebody who stands on the road and looks at it.
	const runsOutLeft = isBefore == (side == 1)
	return if runsOutLeft then "snow_bank_end_left" else "snow_bank_end_right"
end

--[[
	Where two rows of banks cross at the mouth of a lane. ahead says on which side
	of the lane, along the loop road.
]]
function Module.cross(loop: Roads.Spot, lane: Roads.Spot, side: number, ahead: number): Vector2
	const out = side * rightOf(loop.Way)
	const across = ahead * math.sign(rightOf(lane.Way):Dot(loop.Way)) * rightOf(lane.Way)
	const onLoop = loop.Place + offOf(loop, WIDTH) * out
	const onLane = lane.Place + offOf(lane, WIDTH) * across
	const share = lane.Way:Cross(onLane - onLoop) / lane.Way:Cross(loop.Way)
	return onLoop + share * loop.Way
end

-- Lays a bank so that it looks at the road and leans with the ground.
local function placeAt(middle: Vector2, out: Vector2, length: number): CFrame
	const way = Vector2.new(out.Y, -out.X)
	const from = Ground.toWorld(middle - length / 2 * way)
	const to = Ground.toWorld(middle + length / 2 * way)
	const x = (to - from).Unit
	const z = x:Cross(Vector3.yAxis).Unit
	const height = math.min((from.Y + to.Y) / 2, Ground.getHeight(middle))
	return CFrame.fromMatrix(Vector3.new(middle.X, height, middle.Y), x, z:Cross(x), z)
end

--[[
	Lays all banks. isFree says whether a bank may lie at a place beside a road.
]]
function Module.build(
	parent: Instance,
	random: Random,
	isFree: (spot: Roads.Spot, side: number) -> boolean
)
	const copiers: { [string]: Finished.Copy } = {}
	for _, name in NAMES do
		copiers[name] = assert(Finished.copier(name), `there is no {name}`)
	end
	local function lay(name: string, at: CFrame, wide: number)
		for _, part in copiers[name](parent, at, Vector3.new(1, 1, wide)) do
			part.CastShadow = false
		end
	end
	local function layBeside(name: string, spot: Roads.Spot, side: number, length: number)
		const width = random:NextNumber(4.4, 6.4)
		const out = side * rightOf(spot.Way)
		lay(name, placeAt(spot.Place + offOf(spot, width) * out, out, length), width / WIDTH)
	end

	local function buildMouth(id: string): Lane
		const junction = Directions.getJunction(id)
		const loop, lane = Roads.at("Loop", junction), Roads.at(id, 0)
		const side = math.sign(rightOf(loop.Way):Dot(lane.Way))
		const ends: { [number]: number }, onLane: { [number]: number } = {}, {}
		for _, ahead in { -1, 1 } do
			const corner = Module.cross(loop, lane, side, ahead)
			-- The arms are at a right angle, and not every lane is. So both arms
			-- share what is wrong.
			const middle = (ahead * loop.Way + lane.Way).Unit
			const x = flat((middle - rightOf(middle)).Unit)
			lay(
				"snow_bank_corner",
				CFrame.fromMatrix(Ground.toWorld(corner), x, Vector3.yAxis, x:Cross(Vector3.yAxis)),
				1
			)
			const onLoop = junction + (corner - loop.Place):Dot(loop.Way) + ahead * STEP
			layBeside("snow_bank_a", Roads.at("Loop", onLoop), side, LENGTH)
			ends[ahead] = onLoop
			const laneSide = math.sign(rightOf(lane.Way):Dot(corner - lane.Place))
			const along = (corner - lane.Place):Dot(lane.Way) + STEP
			layBeside("snow_bank_b", Roads.at(id, along), laneSide, LENGTH)
			onLane[laneSide] = along
		end
		return { Side = side, OnLoop = NumberRange.new(ends[-1], ends[1]), OnLane = onLane }
	end

	const lanes: { [string]: Lane } = {}
	for _, plot in MapCatalog.Plots do
		lanes[plot.Lane] = buildMouth(plot.Lane)
	end

	-- Whether the mouth of a lane has laid its snow here already
	local function isMouth(road: string, along: number, side: number): boolean
		const own = lanes[road]
		if own then
			return along < own.OnLane[side] + SAME
		end
		for _, lane in lanes do
			if
				road == "Loop"
				and side == lane.Side
				and along > lane.OnLoop.Min - SAME
				and along < lane.OnLoop.Max + SAME
			then
				return true
			end
		end
		return false
	end

	for _, road in MapCatalog.Roads do
		const last = Roads.getLength(road.Id)
		local function hasSnow(along: number, side: number): boolean
			return along > 0
				and along < last
				and (isMouth(road.Id, along, side) or isFree(Roads.at(road.Id, along), side))
		end
		for _, side in { -1, 1 } do
			for along = STEP / 2, last, STEP do
				if isMouth(road.Id, along, side) or not hasSnow(along, side) then
					continue
				end
				const isBefore, isAfter = hasSnow(along - STEP, side), hasSnow(along + STEP, side)
				const name = Module.pick(side, isBefore, isAfter, random:NextNumber())
				if isBefore == isAfter then
					layBeside(name, Roads.at(road.Id, along), side, LENGTH)
				else
					-- It is shorter, so it stays with the bank beside it.
					const back = (LENGTH - END_LENGTH) / 2 * (if isBefore then -1 else 1)
					layBeside(name, Roads.at(road.Id, along + back), side, END_LENGTH)
				end
			end
		end
	end
end

return Module
