--!strict

const Ground = require("./_Ground")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const Roads = require("../../SystemPackage/Roads")
const Shapes = require("../../SystemPackage/Shapes")

const Wood = Enum.Material.Wood
const rgb = Color3.fromRGB

const FENCE = rgb(134, 112, 90)
const GATE = rgb(92, 34, 28)

const POST_STEP = 20
const POST_HEIGHT = 4.5
const GATE_HEIGHT = 15

--[[
	The two empty farm yards: a fence around each plot, and a gate where the lane
	comes in. The farms themselves come later.
]]
local Module = {}

Module.GateHeight = GATE_HEIGHT

-- Where a lane comes into its plot, and the way in
function Module.getGate(plot: MapCatalog.Plot): (Vector2, Vector2)
	for along = 0, Roads.getLength(plot.Lane) do
		local spot = Roads.at(plot.Lane, along)
		local offset = spot.Place - plot.Middle
		if math.abs(offset.X) <= plot.Size.X / 2 and math.abs(offset.Y) <= plot.Size.Y / 2 then
			return spot.Place, spot.Way
		end
	end
	error(`{plot.Lane} does not reach {plot.Name}`)
end

local function fence(parent: Instance, from: Vector2, to: Vector2, gate: Vector2, opening: number)
	local length = (to - from).Magnitude
	local way = (to - from).Unit
	for along = 0, length - POST_STEP / 2, POST_STEP do
		local start, stop = from + along * way, from + math.min(along + POST_STEP, length) * way
		local middle = (start + stop) / 2
		if (middle - gate).Magnitude < opening / 2 + POST_STEP / 2 then
			continue
		end
		local low, high = Ground.toWorld(start), Ground.toWorld(stop)
		Shapes.post(parent, "Post", POST_HEIGHT, 0.7, CFrame.new(low), FENCE, Wood)
		for _, height in { 2, 3.6 } do
			local up = Vector3.new(0, height, 0)
			Shapes.box(
				parent,
				"Rail",
				Vector3.new(0.3, 0.7, (high - low).Magnitude),
				CFrame.lookAt((low + high) / 2 + up, high + up),
				FENCE,
				Wood
			)
		end
	end
end

local function buildGate(parent: Instance, place: Vector2, way: Vector2, width: number)
	local ground = CFrame.lookAlong(Ground.toWorld(place), Vector3.new(way.X, 0, way.Y))
	for _, side in { -1, 1 } do
		local foot = ground * CFrame.new(side * width / 2, GATE_HEIGHT / 2, 0)
		Shapes.box(parent, "GatePost", Vector3.new(1.2, GATE_HEIGHT, 1.2), foot, GATE, Wood)
	end
	Shapes.box(
		parent,
		"GateBeam",
		Vector3.new(width + 4, 1, 1),
		ground * CFrame.new(0, GATE_HEIGHT, 0),
		GATE,
		Wood
	)
end

function Module.build(parent: Instance)
	for _, plot in MapCatalog.Plots do
		local yard = Shapes.folder(parent, plot.Id)
		local gate, way = Module.getGate(plot)
		local opening = Roads.at(plot.Lane, 0).Piece.Width + 6
		local half = plot.Size / 2
		local corners = {
			plot.Middle - half,
			plot.Middle + Vector2.new(half.X, -half.Y),
			plot.Middle + half,
			plot.Middle + Vector2.new(-half.X, half.Y),
		}
		for index, corner in corners do
			fence(yard, corner, corners[index % 4 + 1], gate, opening)
		end
		buildGate(yard, gate, way, opening)
	end
end

return Module
