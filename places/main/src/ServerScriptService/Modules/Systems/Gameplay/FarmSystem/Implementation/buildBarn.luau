--!strict

const FarmLayout = require("./FarmLayout")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const buildHall = require("./buildHall")
const buildHouse = require("./buildHouse")

type Leaf = buildHouse.Leaf

const Material = Enum.Material
const rgb = Color3.fromRGB

const HEIGHT = 15
const FLOOR = 0.2
const DOORWAY = { Width = 22, Top = 12.5 }

const RED = rgb(122, 44, 36)
const WOOD = rgb(150, 112, 74)
const CRATE = rgb(172, 134, 88)
const IRON = rgb(66, 68, 74)
const CAST_IRON = rgb(96, 98, 104)
const YELLOW = rgb(214, 160, 40)
const PAPER = rgb(232, 222, 196)
const LAMPLIGHT = rgb(255, 226, 178)

const PIXELS = 40
const BOX_SIZE = Vector3.new(5, 2.6, 3.2)

local Module = {}

local function leaf(side: number): Leaf
	return {
		Foot = Vector3.new(side * DOORWAY.Width / 2, FLOOR, -FarmLayout.BarnSize.Y / 2 + 0.4),
		Size = Vector3.new(DOORWAY.Width / 2, DOORWAY.Top - FLOOR, 0.4),
	}
end

-- The two leaves of the big door, seen from the barn. The first hangs at -X.
Module.Leaves = { leaf(-1), leaf(1) }

local function write(part: Part, face: Enum.NormalId, text: string)
	local screen = Instance.new("SurfaceGui")
	screen.Face = face
	screen.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	screen.PixelsPerStud = PIXELS
	screen.LightInfluence = 0.6
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	if face == Enum.NormalId.Top then
		-- The top's own words run from the back to the front.
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.5)
		label.Size = UDim2.fromOffset(part.Size.X * PIXELS, part.Size.Z * PIXELS)
		label.Rotation = -90
	end
	label.BackgroundTransparency = 1
	label.FontFace = Font.fromEnum(Enum.Font.SpecialElite)
	label.Text = text
	label.TextColor3 = rgb(30, 26, 22)
	label.TextScaled = true
	label.Parent = screen
	screen.Parent = part
end

local function boxName(id: string): string
	return `Box{string.upper(string.sub(id, 1, 1))}{string.sub(id, 2)}`
end

-- Two boards over a box, and the words on a sheet that is pinned to them.
local function nailShut(box: Model, body: Part, words: string)
	for _, x in { -1.5, 1.5 } do
		local board = body.CFrame * CFrame.new(x, 0, 0) * CFrame.Angles(0, 0, math.rad(x * 3))
		local size = Vector3.new(0.6, BOX_SIZE.Y + 0.16, BOX_SIZE.Z + 0.16)
		Shapes.box(box, "Board", size, board, WOOD, Material.Wood)
	end
	local lid = body.CFrame * CFrame.new(0, BOX_SIZE.Y / 2 + 0.12, 0)
	local sheet = Shapes.box(box, "Note", Vector3.new(2.6, 0.03, 1.7), lid, PAPER)
	write(sheet, Enum.NormalId.Top, words)
end

local function buildBox(parent: Instance, info: FarmLayout.Box, place: CFrame)
	local box = Instance.new("Model")
	box.Name = boxName(info.Id)
	local body = Shapes.box(
		box,
		"Crate",
		BOX_SIZE,
		place * CFrame.new(0, FLOOR + BOX_SIZE.Y / 2, 0),
		CRATE,
		Material.WoodPlanks
	)
	box.PrimaryPart = body
	write(body, Enum.NormalId.Front, info.Text)
	if info.Nailed then
		nailShut(box, body, info.Nailed)
	else
		write(body, Enum.NormalId.Top, info.Text)
	end
	box.Parent = parent
end

local function buildEngineStand(parent: Instance, place: CFrame)
	local stand = Instance.new("Model")
	stand.Name = "EngineStand"
	local foot = place * CFrame.new(0, FLOOR, 0)
	stand.PrimaryPart = Shapes.box(
		stand,
		"Base",
		Vector3.new(3, 0.3, 0.4),
		foot * CFrame.new(0, 0.2, 1.4),
		YELLOW,
		Material.Metal
	)
	Shapes.box(
		stand,
		"Base",
		Vector3.new(0.4, 0.3, 4),
		foot * CFrame.new(0, 0.2, 0),
		YELLOW,
		Material.Metal
	)
	Shapes.box(
		stand,
		"Post",
		Vector3.new(0.4, 3, 0.4),
		foot * CFrame.new(0, 1.7, 1.4),
		YELLOW,
		Material.Metal
	)
	Shapes.box(
		stand,
		"Arm",
		Vector3.new(1, 0.3, 0.6),
		foot * CFrame.new(0, 2.9, 1.1),
		YELLOW,
		Material.Metal
	)
	stand.Parent = parent
end

-- A lamp on a stand that shines on the car, and one under the ceiling that lets
-- you see every box at night
local function buildLamps(parent: Instance, place: CFrame)
	local lamp = Instance.new("Model")
	lamp.Name = "WorkLamp"
	local foot = place * FarmLayout.WorkLamp * CFrame.new(0, FLOOR, 0)
	Shapes.post(lamp, "Post", 6, 0.25, foot, IRON, Material.Metal)
	for index = 0, 2 do
		local leg = foot * CFrame.Angles(0, index * 2 * math.pi / 3, 0) * CFrame.new(0, 0.2, 0.8)
		Shapes.box(lamp, "Leg", Vector3.new(0.2, 0.2, 1.6), leg, IRON, Material.Metal)
	end
	local target = (place * FarmLayout.Kettu).Position + Vector3.new(0, 2, 0)
	local head = Shapes.box(
		lamp,
		"Head",
		Vector3.new(1.4, 1, 0.5),
		CFrame.lookAt((foot * CFrame.new(0, 6.3, 0)).Position, target),
		LAMPLIGHT,
		Material.Neon
	)
	local beam = Instance.new("SpotLight")
	beam.Angle = 100
	beam.Face = Enum.NormalId.Front
	beam.Color = LAMPLIGHT
	beam.Range = 34
	beam.Brightness = 2.4
	beam.Shadows = true
	beam.Parent = head
	lamp.PrimaryPart = head
	lamp.Parent = parent

	for _, x in { -15, 15 } do
		local bulb = Shapes.ball(
			parent,
			"Bulb",
			Vector3.one * 0.9,
			place * CFrame.new(x, HEIGHT - 1, 0),
			LAMPLIGHT,
			Material.Neon
		)
		bulb.CanCollide = false
		local light = Instance.new("PointLight")
		light.Color = LAMPLIGHT
		light.Range = 36
		light.Brightness = 1.1
		light.Shadows = true
		light.Parent = bulb
	end
end

--[[
	Builds the barn of a farm with the boxes, the engine stand and the lamps. The
	Kettu, its wheels, its battery and its engine are not part of it.
]]
function Module.build(parent: Instance, place: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "Barn"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model.Parent = parent
	local size = FarmLayout.BarnSize
	buildHall(model, {
		Size = Vector3.new(size.X, HEIGHT, size.Y),
		Rise = 11,
		Colour = RED,
		Floor = rgb(120, 102, 82),
		Openings = {
			{
				Side = "Front",
				Kind = "Door",
				At = 0,
				Width = DOORWAY.Width,
				Bottom = 0,
				Top = DOORWAY.Top,
			},
			{ Side = "Left", Kind = "Window", At = 0, Width = 6, Bottom = 6, Top = 10 },
			{ Side = "Right", Kind = "Window", At = 0, Width = 6, Bottom = 6, Top = 10 },
		},
	}, place)
	for _, box in FarmLayout.Boxes do
		buildBox(model, box, place * box.Place)
	end
	buildEngineStand(model, place * FarmLayout.EngineStand)
	buildLamps(model, place)

	local bench = place * CFrame.new(10, FLOOR, 17.6)
	Shapes.box(
		model,
		"Workbench",
		Vector3.new(12, 0.4, 3),
		bench * CFrame.new(0, 3, 0),
		WOOD,
		Material.Wood
	)
	for _, x in { -5.6, 5.6 } do
		local leg = bench * CFrame.new(x, 1.4, 0)
		Shapes.box(model, "Leg", Vector3.new(0.5, 2.8, 2.6), leg, WOOD, Material.Wood)
	end
	return model
end

--[[
	The crate of a box in a barn, by its id in FarmLayout.
]]
function Module.findBox(barn: Model, id: string): BasePart
	local box = barn:FindFirstChild(boxName(id))
	local crate = if box and box:IsA("Model") then box.PrimaryPart else nil
	assert(crate, `the barn has no box {id}`)
	return crate
end

--[[
	Puts the bare engine block of the Kettu on the stand of a barn at place.
]]
function Module.addBlock(barn: Model, place: CFrame)
	local block = Instance.new("Model")
	block.Name = "EngineBlock"
	local middle = place * FarmLayout.EngineStand * CFrame.new(0, FLOOR + 2.9, -0.3)
	block.PrimaryPart =
		Shapes.box(block, "Block", Vector3.new(1.6, 1.5, 2), middle, CAST_IRON, Material.Metal)
	for index = -1.5, 1.5 do
		local bore = middle * CFrame.new(0, 0.74, index * 0.45) * CFrame.Angles(0, 0, math.pi / 2)
		Shapes.bar(block, "Bore", 0.06, 0.38, bore, rgb(26, 26, 28), Material.Metal)
	end
	block.Parent = barn
end

return Module
