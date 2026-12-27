--!strict

const Directions = require("../../SystemPackage/Directions")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const Ground = require("./_Ground")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const MapSharedService = require("../../SystemPackage/MapSharedService")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const Roads = require("../../SystemPackage/Roads")
const Shapes = require("../../SystemPackage/Shapes")
const Yards = require("./_Yards")
const buildSign = require("../../SystemPackage/buildSign")

const WHITE = Color3.new(1, 1, 1)
const SNOW = Color3.fromRGB(236, 242, 249)
const STEEL = Color3.fromRGB(120, 124, 130)
const YELLOW = Color3.fromRGB(245, 196, 40)
const BLACK = Color3.fromRGB(30, 30, 32)
const PIXELS = 24

const LINE_HEIGHT = 2.6
const SIGN_WIDTH = 21
const FROM_EDGE = 13
-- Studs before a lane, so there is time to brake
const BEFORE_LANE = 80
-- Studs before a place where a moose crosses
const BEFORE_MOOSE = 260
-- Studs from the start of the loop road to the signs that only say how far it is
const REMINDERS = { MapCatalog.VillageAlong + 372, 2500, 3900 }
-- The first one, ahead of the car that waits in the village
const FIRST = MapCatalog.VillageAlong + 100
-- The end of the snow wall that players see, from the end of the road
const WALL_FROM_END = 34
const WALL_WIDTH = 150

--[[
	The signs that show the way: before every lane, where each lane meets the
	loop road, along the road, at the village and at the gates, and the ones that
	warn of a moose. And the walls of snow that close both ends of the road.
]]
local Module = {}

-- Draws an arrow out of bars, because the font has none.
local function drawArrow(parent: GuiObject, arrow: Directions.Arrow)
	local turned = Instance.new("Frame")
	turned.Name = arrow
	turned.BackgroundTransparency = 1
	turned.Size = UDim2.fromOffset(44, 44)
	turned.AnchorPoint = Vector2.new(0.5, 0.5)
	turned.Position = UDim2.new(0, 36, 0.5, 0)
	turned.Rotation = if arrow == "Left" then -90 elseif arrow == "Right" then 90 else 0
	turned.Parent = parent
	local function bar(x: number, y: number, length: number, rotation: number)
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BorderSizePixel = 0
		line.BackgroundColor3 = WHITE
		line.Position = UDim2.fromOffset(22 + x, 22 + y)
		line.Size = UDim2.fromOffset(7, length)
		line.Rotation = rotation
		line.Parent = turned
	end
	bar(0, 3, 38, 0)
	bar(-8, -10, 27, 45)
	bar(8, -10, 27, -45)
end

local function writeText(parent: GuiObject, text: string, side: Enum.TextXAlignment)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(74, 0)
	label.Size = UDim2.new(1, -94, 1, 0)
	label.Font = Enum.Font.BuilderSansBold
	label.TextSize = 46
	label.TextColor3 = WHITE
	label.TextXAlignment = side
	label.Text = text
	label.Parent = parent
end

-- A signpost at a place on the ground that somebody who comes along way reads.
local function buildSignpost(
	parent: Instance,
	place: Vector3,
	way: Vector2,
	lines: { Directions.Line }
)
	if #lines == 0 then
		return
	end
	local size = Vector2.new(SIGN_WIDTH, LINE_HEIGHT * #lines + 0.6)
	local ground = CFrame.lookAlong(place, -Vector3.new(way.X, 0, way.Y))
	local board = buildSign(parent, `signpost_{#lines}`, "", ground, size, true)
	board.Name = "Signpost"
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = PIXELS
	surface.LightInfluence = 0.3
	surface.MaxDistance = 700
	for number, line in lines do
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Position = UDim2.fromOffset(0, PIXELS * (0.3 + LINE_HEIGHT * (number - 1)))
		row.Size = UDim2.new(1, 0, 0, PIXELS * LINE_HEIGHT)
		row.Parent = surface
		drawArrow(row, line.Arrow)
		writeText(row, line.Name, Enum.TextXAlignment.Left)
		writeText(row, line.Distance, Enum.TextXAlignment.Right)
	end
	surface.Parent = board
end

-- On the right of the loop road, for somebody who drives to the west (1) or to
-- the east (-1)
local function buildOnLoop(parent: Instance, along: number, heading: number)
	local spot = Roads.at("Loop", along)
	buildSignpost(
		parent,
		Ground.beside(spot, heading, spot.Piece.Width / 2 + FROM_EDGE),
		heading * spot.Way,
		Directions.onLoop(along, heading)
	)
end

-- Where a lane meets the loop road, on the other side of that road
local function buildAtLane(parent: Instance, lane: string)
	local along = Directions.getJunction(lane)
	buildOnLoop(parent, along - BEFORE_LANE, 1)
	buildOnLoop(parent, along + BEFORE_LANE, -1)
	local spot = Roads.at("Loop", along)
	local out = -Roads.at(lane, 0).Way
	local side = math.sign(Vector2.new(-spot.Way.Y, spot.Way.X):Dot(out))
	buildSignpost(
		parent,
		Ground.beside(spot, side, spot.Piece.Width / 2 + FROM_EDGE),
		side * Vector2.new(-spot.Way.Y, spot.Way.X),
		Directions.outOf(lane)
	)
end

local function buildNames(parent: Instance)
	for _, plot in MapCatalog.Plots do
		local gate, way = Yards.getGate(plot)
		local place = CFrame.lookAlong(Ground.toWorld(gate), -Vector3.new(way.X, 0, way.Y))
		local size = Vector2.new(18, 3)
		local boards: { Instance } = {}
		for _, turn in { 0, math.pi } do
			local at = place * CFrame.Angles(0, turn, 0) * CFrame.new(0, Yards.GateHeight - 2, -0.4)
			local board = Shapes.board(parent, string.upper(plot.Name), at, size)
			board.Name = "GateSign"
			table.insert(boards, board)
		end
		-- One board that reads the same from both sides
		Finished.put({
			Name = `name_{string.lower(plot.Name)}`,
			At = place * CFrame.new(0, Yards.GateHeight - 2, 0),
			Parent = parent,
			Blocks = boards,
		})
	end
	for _, heading in { -1, 1 } do
		local along = if heading == 1 then 60 else 2 * MapCatalog.VillageAlong + 30
		local spot = Roads.at("Loop", along)
		local place = Ground.beside(spot, heading, spot.Piece.Width / 2 + FROM_EDGE)
		local look = -heading * Vector3.new(spot.Way.X, 0, spot.Way.Y)
		buildSign(
			parent,
			"sign_frostvik",
			"FROSTVIK",
			CFrame.lookAlong(place, look),
			Vector2.new(18, 4),
			true
		)
	end
end

-- The plain shape of the model "sign_moose" (docs/specs/road-models.md): a yellow
-- triangle on a post, with a moose on it. It looks to -z.
local function buildMooseSign(): Model
	local model = Instance.new("Model")
	Shapes.post(model, "Post", 5.6, 0.3, CFrame.identity, STEEL)
	for _, side in { -1, 1 } do
		-- Two halves of a triangle, back to back
		Shapes.wedge(
			model,
			"Triangle",
			Vector3.new(0.2, 3.5, 2),
			CFrame.new(side, 7.15, 0) * CFrame.Angles(0, -side * math.pi / 2, 0),
			YELLOW
		)
		Shapes.box(
			model,
			"Legs",
			Vector3.new(0.12, 0.6, 0.3),
			CFrame.new(side * 0.4, 6.1, 0),
			BLACK
		)
	end
	Shapes.box(model, "Moose", Vector3.new(1.1, 0.5, 0.3), CFrame.new(0, 6.6, 0), BLACK)
	Shapes.box(model, "Moose", Vector3.new(0.4, 0.4, 0.3), CFrame.new(-0.6, 7, 0), BLACK)
	model.WorldPivot = CFrame.identity
	return model
end

-- One on each side of a crossing, on the right of whoever comes
local function buildMooseSigns(parent: Instance)
	for _, crossing in MapCatalog.MooseCrossings do
		for _, heading in { -1, 1 } do
			local spot = Roads.at(crossing.Road, crossing.Along - heading * BEFORE_MOOSE)
			local place = Ground.beside(spot, heading, spot.Piece.Width / 2 + FROM_EDGE)
			local look = -heading * Vector3.new(spot.Way.X, 0, spot.Way.Y)
			local sign = Models:Get("sign_moose", buildMooseSign)
			for _, part in sign:GetDescendants() do
				if part:IsA("BasePart") then
					part.Anchored = true
					-- It bends away under a car, as the poles do.
					part.CanCollide = false
					part.CastShadow = false
				end
			end
			sign:PivotTo(CFrame.lookAlong(place, look))
			sign:AddTag(MapSharedService.MooseSignTag)
			sign.Parent = parent
		end
	end
end

-- Closes one end of the loop road. Heading is the way that players come.
local function buildSnowWall(parent: Instance, along: number, heading: number)
	local spot = Roads.at("Loop", along)
	local way = heading * Vector3.new(spot.Way.X, 0, spot.Way.Y)
	local ground = CFrame.lookAlong(Ground.toWorld(spot.Place), way)
	local bars: { Instance } = {}
	for _, bank in { { -9, 0, 22 }, { -9, 9, 20 }, { -20, 4, 30 } } do
		table.insert(
			bars,
			Shapes.bar(
				parent,
				"SnowWall",
				WALL_WIDTH,
				bank[3],
				ground * CFrame.new(0, bank[2], bank[1]),
				SNOW,
				Enum.Material.Snow
			)
		)
	end
	Finished.put({ Name = "snow_wall", At = ground, Parent = parent, Blocks = bars })
	buildSign(
		parent,
		"sign_closed",
		"ROAD CLOSED\nSNOW",
		ground * CFrame.new(0, 0, 6) * CFrame.Angles(0, math.pi, 0),
		Vector2.new(20, 6),
		true
	)
end

function Module.build(parent: Instance)
	local signs = Shapes.folder(parent, "Signs")
	for _, plot in MapCatalog.Plots do
		buildAtLane(signs, plot.Lane)
	end
	buildOnLoop(signs, FIRST, 1)
	for _, along in REMINDERS do
		buildOnLoop(signs, along, 1)
		buildOnLoop(signs, along + 60, -1)
	end
	buildNames(signs)
	buildMooseSigns(signs)
	buildSnowWall(signs, WALL_FROM_END, -1)
	buildSnowWall(signs, Roads.getLength("Loop") - WALL_FROM_END, 1)
end

return Module
