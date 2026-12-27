--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const Ground = require("./_Ground")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const Roads = require("../../SystemPackage/Roads")
const Shapes = require("../../SystemPackage/Shapes")

const Wood = Enum.Material.Wood
const rgb = Color3.fromRGB

const FENCE = rgb(134, 112, 90)
const GATE = rgb(92, 34, 28)

const POST_STEP = 20
const RAIL_TOP = 4
const POST_HEIGHT = 4.5
const FENCE_MODEL = "fence_yard"
const GATE_HEIGHT = 15
-- A gate so many studs from a side of the plot stands in that side.
const GATE_NEAR = 2

--[[
	The two empty farm yards: a fence around each plot, and a gate where the lane
	comes in. The farms themselves come later.
]]
local Module = {}

-- The finished fence, for the yards that are being built
local copiers: { [string]: Finished.Copy? } = {}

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

-- One step of the finished fence with its snow, and a clear board to bump into
local function buildFinishedStep(parent: Instance, low: Vector3, high: Vector3)
	local length = (high - low).Magnitude
	local x = (high - low).Unit
	local z = x:Cross(Vector3.yAxis).Unit
	local place = CFrame.fromMatrix(low, x, z:Cross(x), z)
	local scale = Vector3.new(length / POST_STEP, 1, 1)
	for _, name in { FENCE_MODEL, "fence_yard_snow" } do
		local copy = copiers[name]
		if copy then
			copy(parent, place, scale)
		end
	end
	local size = Vector3.new(length, RAIL_TOP, 0.5)
	local block = Shapes.box(
		parent,
		"FenceBlock",
		size,
		place * CFrame.new(length / 2, RAIL_TOP / 2, 0),
		FENCE
	)
	block.Transparency = 1
	block.CastShadow = false
end

local function buildFence(parent: Instance, from: Vector2, to: Vector2)
	local pieces = math.ceil((to - from).Magnitude / POST_STEP)
	for number = 1, pieces do
		local low = Ground.toWorld(from:Lerp(to, (number - 1) / pieces))
		local high = Ground.toWorld(from:Lerp(to, number / pieces))
		if copiers[FENCE_MODEL] then
			buildFinishedStep(parent, low, high)
			continue
		end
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

-- One side of a plot. The side with the gate stays open between its posts.
local function buildSide(
	parent: Instance,
	from: Vector2,
	to: Vector2,
	gate: Vector2,
	opening: number
)
	local way = (to - from).Unit
	if math.abs(way:Cross(gate - from)) > GATE_NEAR then
		buildFence(parent, from, to)
		return
	end
	local along = way:Dot(gate - from)
	buildFence(parent, from, from + (along - opening / 2) * way)
	buildFence(parent, from + (along + opening / 2) * way, to)
end

-- The finished gate is made for a lane of 18 studs, like both we have.
local function buildGate(parent: Instance, place: Vector2, way: Vector2, width: number)
	local ground = CFrame.lookAlong(Ground.toWorld(place), Vector3.new(way.X, 0, way.Y))
	local blocks: { Instance } = {}
	for _, side in { -1, 1 } do
		local foot = ground * CFrame.new(side * width / 2, GATE_HEIGHT / 2, 0)
		local size = Vector3.new(1.2, GATE_HEIGHT, 1.2)
		table.insert(blocks, Shapes.box(parent, "GatePost", size, foot, GATE, Wood))
	end
	local beam = Shapes.box(
		parent,
		"GateBeam",
		Vector3.new(width + 4, 1, 1),
		ground * CFrame.new(0, GATE_HEIGHT, 0),
		GATE,
		Wood
	)
	table.insert(blocks, beam)
	Finished.put({ Name = "gate", At = ground, Parent = parent, Blocks = blocks })
	-- Beside the gate, so summer can take it away as it does on a roof
	Finished.put({ Name = "gate_snow", At = ground, Parent = parent })
end

function Module.build(parent: Instance)
	for _, name in { FENCE_MODEL, "fence_yard_snow" } do
		copiers[name] = Finished.copier(name)
	end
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
			buildSide(yard, corner, corners[index % 4 + 1], gate, opening)
		end
		buildGate(yard, gate, way, opening)
	end
end

return Module
