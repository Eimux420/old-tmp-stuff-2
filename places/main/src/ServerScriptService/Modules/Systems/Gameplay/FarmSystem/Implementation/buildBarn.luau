--!strict

const FarmLayout = require("./FarmLayout")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const buildHall = require("./buildHall")
const buildHouse = require("./buildHouse")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")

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
const PAPER = rgb(232, 222, 196)
const LAMPLIGHT = rgb(255, 226, 178)

const PIXELS = 40
const BOX_SIZE = Vector3.new(5, 2.6, 3.2)

local Module = {}

local function leaf(side: number, finished: string): Leaf
	return {
		Foot = Vector3.new(side * DOORWAY.Width / 2, FLOOR, -FarmLayout.BarnSize.Y / 2 + 0.4),
		Size = Vector3.new(DOORWAY.Width / 2, DOORWAY.Top - FLOOR, 0.4),
		Finished = finished,
	}
end

-- The two leaves of the big door, seen from the barn. The first hangs at -X.
Module.Leaves = { leaf(-1, "barn_door_l"), leaf(1, "barn_door_r") }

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
	-- The boards and the note of one that is nailed shut stay to be seen.
	Finished.put({
		Name = `box_{info.Id}`,
		At = place * CFrame.new(0, FLOOR, 0),
		Parent = box,
		Blocks = { body } :: { Instance },
	})
	box.Parent = parent
end

-- The finished lamp stands upright and turned to what it shines on. Only its
-- head is tilted, like the plain one's.
local function dressWorkLamp(lamp: Model, foot: Vector3, head: CFrame)
	local flat = Vector3.new(head.LookVector.X, 0, head.LookVector.Z)
	local stand = CFrame.lookAlong(foot, flat)
	local finished = Finished.put({
		Name = "work_lamp",
		At = stand,
		Parent = lamp,
		Blocks = { lamp } :: { Instance },
	})
	Finished.paint(finished, "GlowHead", LAMPLIGHT)
	local straight = CFrame.lookAlong(head.Position, flat)
	local parts: { Instance } = if finished then finished:GetChildren() else {}
	for _, part in parts do
		if part:IsA("BasePart") and (part.Name == "Head" or part.Name == "GlowHead") then
			part.CFrame = head * straight:ToObjectSpace(part.CFrame)
		end
	end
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
	beam.Brightness = 1.5
	beam.Shadows = true
	beam.Parent = head
	lamp.PrimaryPart = head
	dressWorkLamp(lamp, foot.Position, head.CFrame)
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
		light.Brightness = 0.9
		light.Shadows = true
		light.Parent = bulb
		local finished = Finished.put({
			Name = "barn_lamp",
			At = place * CFrame.new(x, HEIGHT, 0),
			Parent = parent,
			Blocks = { bulb } :: { Instance },
		})
		Finished.paint(finished, "GlowBulb", LAMPLIGHT)
	end
end

--[[
	Builds the barn of a farm with the boxes and the lamps. The Kettu, its wheels,
	its battery and its engine on the stand are not part of it.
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
		Finished = "barn",
	}, place)
	for _, box in FarmLayout.Boxes do
		buildBox(model, box, place * box.Place)
	end
	buildLamps(model, place)

	local bench = place * CFrame.new(10, FLOOR, 17.6)
	local top = Shapes.box(
		model,
		"Workbench",
		Vector3.new(12, 0.4, 3),
		bench * CFrame.new(0, 3, 0),
		WOOD,
		Material.Wood
	)
	local blocks: { Instance } = { top }
	for _, x in { -5.6, 5.6 } do
		local leg = bench * CFrame.new(x, 1.4, 0)
		local legSize = Vector3.new(0.5, 2.8, 2.6)
		table.insert(blocks, Shapes.box(model, "Leg", legSize, leg, WOOD, Material.Wood))
	end
	Finished.put({ Name = "workbench", At = bench, Parent = model, Blocks = blocks })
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

return Module
