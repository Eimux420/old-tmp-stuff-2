--!strict
--!native
--!optimize 2

const MapCatalog = require("./MapCatalog")
const RoadCurve = require("./RoadCurve")

type Piece = MapCatalog.Piece

-- A place on a road
export type Spot = {
	Piece: Piece,
	Road: string,
	-- The place on the middle line, and the way the road goes there
	Place: Vector2,
	Way: Vector2,
	-- Studs along the whole road, and to the side of its middle line
	Along: number,
	Off: number,
}

type Step = RoadCurve.Step & { Road: string, Piece: Piece }

-- Studs of road between two steps that a search looks at
const GAP = 8
const CELL = 64
-- A rough distance looks at every so many steps.
const ROUGH = 4

--[[
	Finds the road at a place, and places along a road.
]]
local Module = {}

local steps: { Step } = {}
-- Each road's own steps, in order
local stepsOf: { [string]: { Step } } = {}
-- The steps in each square of the map. The key is a Vector3, because two
-- Vector2 with the same numbers are two keys.
local cells: { [Vector3]: { Step } } = {}

local function cellOf(place: Vector2): Vector3
	return Vector3.new(place.X // CELL, 0, place.Y // CELL)
end

for _, road in MapCatalog.Roads do
	local own: { Step } = {}
	local number = 1
	for _, step in RoadCurve.walk(road.Points, GAP) do
		local piece = road.Pieces[number]
		if piece.Until and step.Along >= piece.Until then
			number += 1
			piece = road.Pieces[number]
		end
		local known: Step = {
			Place = step.Place,
			Way = step.Way,
			Along = step.Along,
			Road = road.Id,
			Piece = piece,
		}
		table.insert(own, known)
		table.insert(steps, known)
		local cell = cellOf(step.Place)
		local inCell = cells[cell] or {}
		cells[cell] = inCell
		table.insert(inCell, known)
	end
	stepsOf[road.Id] = own
end

local function toSpot(step: Step, place: Vector2): Spot
	local offset = place - step.Place
	local ahead = offset:Dot(step.Way)
	return {
		Piece = step.Piece,
		Road = step.Road,
		Place = step.Place + ahead * step.Way,
		Way = step.Way,
		Along = step.Along + ahead,
		Off = math.abs(offset:Cross(step.Way)),
	}
end

--[[
	The road at a place, or nil where none lies within reach studs of its edge.
	Reach is 48 at most. Where two roads meet it is the one whose edge is
	further away.
]]
function Module.find(place: Vector2, reach: number?): Spot?
	local best: Step? = nil
	local nearest = math.huge
	local cell = cellOf(place)
	for east = -1, 1 do
		for south = -1, 1 do
			local inCell = cells[cell + Vector3.new(east, 0, south)]
			if inCell then
				for _, step in inCell do
					local distance = (step.Place - place).Magnitude - step.Piece.Width / 2
					if distance < nearest then
						best, nearest = step, distance
					end
				end
			end
		end
	end
	if not best then
		return nil
	end
	-- Past the end of a road there is none.
	local own = stepsOf[best.Road]
	local ahead = (place - best.Place):Dot(best.Way)
	if best == own[1] and ahead < 0 or best == own[#own] and ahead > 0 then
		return nil
	end
	local spot = toSpot(best, place)
	return if spot.Off <= best.Piece.Width / 2 + (reach or 0) then spot else nil
end

-- About how far the nearest road is, for the land around it.
function Module.getDistance(place: Vector2): number
	local nearest = math.huge
	for index = 1, #steps, ROUGH do
		nearest = math.min(nearest, (steps[index].Place - place).Magnitude)
	end
	return nearest
end

function Module.getLength(road: string): number
	local own = stepsOf[road]
	return own[#own].Along
end

-- The place on a road so many studs from its start.
function Module.at(road: string, along: number): Spot
	local own = stepsOf[road]
	local step = own[math.clamp(math.round(along / GAP) + 1, 1, #own)]
	return toSpot(step, step.Place + (along - step.Along) * step.Way)
end

return Module
