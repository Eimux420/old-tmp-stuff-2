--!strict

const MapCatalog = require("./MapCatalog")
const Roads = require("./Roads")

export type Arrow = "Left" | "Right" | "Ahead"

-- One line on a signpost
export type Line = {
	Name: string,
	Arrow: Arrow,
	-- To the village's middle or to the end of the lane in the farm's yard, such as "1.3 km"
	Distance: string,
}

-- Somewhere that signs lead to
type Goal = {
	Name: string,
	-- Where on the loop road it lies, or where its lane begins
	Along: number,
	Lane: string?,
}

const METRES_PER_STUD = 0.28
-- Studs. A sign so close before a lane says which way to turn.
const TURN_WITHIN = 120

--[[
	Works out what the signs say, from the same tables that the roads are built
	from. So a sign can't point the wrong way.
]]
local Module = {}

const GOALS: { Goal } = { { Name = "VILLAGE", Along = MapCatalog.VillageAlong } }
for _, plot in MapCatalog.Plots do
	local junction = Roads.find(Roads.at(plot.Lane, 0).Place)
	assert(junction and junction.Road == "Loop", `{plot.Lane} begins on the loop road`)
	table.insert(GOALS, {
		Name = string.upper(plot.Name),
		Along = junction.Along,
		Lane = plot.Lane,
	})
end

-- Where on the loop road a lane begins, in studs from its start.
function Module.getJunction(lane: string): number
	for _, goal in GOALS do
		if goal.Lane == lane then
			return goal.Along
		end
	end
	error(`{lane} is no lane`)
end

local function toText(studs: number): string
	local metres = studs * METRES_PER_STUD
	return if metres < 950
		then `{math.max(math.round(metres / 50) * 50, 50)} m`
		else string.format("%.1f km", metres / 1000)
end

local function turn(way: Vector2, new: Vector2): Arrow
	local across = way:Cross(new)
	if math.abs(across) < 0.5 and way:Dot(new) > 0 then
		return "Ahead"
	end
	-- South is positive, so a positive cross turns to the right.
	return if across > 0 then "Right" else "Left"
end

--[[
	The lines for somebody who drives on the loop road, to the west (1) or to the
	east (-1), at so many studs from its start. The nearest goal comes first,
	and goals behind them are left out.
]]
function Module.onLoop(along: number, heading: number): { Line }
	local ahead: { Goal } = {}
	for _, goal in GOALS do
		if heading * (goal.Along - along) > 0 then
			table.insert(ahead, goal)
		end
	end
	table.sort(ahead, function(a: Goal, b: Goal): boolean
		return math.abs(a.Along - along) < math.abs(b.Along - along)
	end)
	local lines: { Line } = {}
	for _, goal in ahead do
		local lane = goal.Lane
		local distance = math.abs(goal.Along - along)
		local isNext = lane ~= nil and distance < TURN_WITHIN
		table.insert(lines, {
			Name = goal.Name,
			Arrow = if isNext and lane
				then turn(heading * Roads.at("Loop", goal.Along).Way, Roads.at(lane, 0).Way)
				else "Ahead",
			Distance = toText(distance + if lane then Roads.getLength(lane) else 0),
		})
	end
	return lines
end

-- The lines for somebody who comes out of a lane, the village first.
function Module.outOf(lane: string): { Line }
	local along = Module.getJunction(lane)
	local way = -Roads.at(lane, 0).Way
	local loop = Roads.at("Loop", along).Way
	local lines: { Line } = {}
	for _, goal in GOALS do
		if goal.Lane ~= lane then
			local heading = math.sign(goal.Along - along)
			table.insert(lines, {
				Name = goal.Name,
				Arrow = turn(way, heading * loop),
				Distance = toText(
					math.abs(goal.Along - along)
						+ if goal.Lane then Roads.getLength(goal.Lane) else 0
				),
			})
		end
	end
	return lines
end

return Module
