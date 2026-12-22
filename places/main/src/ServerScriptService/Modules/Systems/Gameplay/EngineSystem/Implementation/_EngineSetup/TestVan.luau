--!strict

const findSitter = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/findSitter"
)

const PAINT = Color3.fromRGB(93, 128, 138)
const DARK_PAINT = Color3.fromRGB(62, 86, 94)
const RUBBER = Color3.fromRGB(32, 33, 36)
const DASH = Color3.fromRGB(52, 47, 44)
const CLOTH = Color3.fromRGB(122, 84, 58)
const STEEL = Color3.fromRGB(128, 132, 138)
const DARK_STEEL = Color3.fromRGB(74, 78, 84)
const IRON = Color3.fromRGB(96, 104, 110)
const RED = Color3.fromRGB(178, 52, 40)
const WOOD = Color3.fromRGB(140, 104, 70)
const SNOW = Color3.fromRGB(236, 242, 250)
const RIM_PIECES = 16

--[[
	Half a Valko van to sit in, with its engine on a stand in front so that the
	driver sees it shake. Built from plain parts until the van has a model.

	Clients move some of it for their own player: the models Engine and Fan, and
	the parts ChokeKnob, Key and GasPedal. The dials are drawn on Gauges, and
	smoke comes from the emitter Smoke.
]]
local Module = {}

type Look = {
	Color: Color3,
	Material: Enum.Material?,
	-- Whether a character bumps into it. Small parts let them through.
	IsSolid: boolean?,
}

local function add(part: Part, name: string, cframe: CFrame, look: Look, parent: Instance): Part
	part.Name = name
	part.CFrame = cframe
	part.Anchored = true
	part.CanCollide = look.IsSolid == true
	part.Color = look.Color
	part.Material = look.Material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function block(
	name: string,
	size: Vector3,
	cframe: CFrame,
	look: Look,
	parent: Instance
): Part
	local part = Instance.new("Part")
	part.Size = size
	return add(part, name, cframe, look, parent)
end

-- A cylinder whose length runs along the look direction of its CFrame.
local function rod(
	name: string,
	diameter: number,
	length: number,
	cframe: CFrame,
	look: Look,
	parent: Instance
): Part
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(length, diameter, diameter)
	return add(part, name, cframe * CFrame.Angles(0, math.rad(90), 0), look, parent)
end

local function newModel(name: string, parent: Instance): Model
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

local function buildCab(van: Model, at: CFrame)
	local cab = newModel("Cab", van)
	local paint: Look = { Color = PAINT, IsSolid = true }
	local darkPaint: Look = { Color = DARK_PAINT, IsSolid = true }
	local cloth: Look = { Color = CLOTH, Material = Enum.Material.Fabric, IsSolid = true }
	local wood: Look = { Color = WOOD, Material = Enum.Material.WoodPlanks, IsSolid = true }

	for _, z in { -2, 2.6 } do
		block("Trestle", Vector3.new(6.8, 0.8, 0.8), at * CFrame.new(0, 0.4, z), wood, cab)
	end
	block("Floor", Vector3.new(6.4, 0.4, 6.4), at * CFrame.new(0, 1, 0.4), darkPaint, cab)
	block("Front", Vector3.new(6.4, 2.6, 0.3), at * CFrame.new(0, 2.3, -2.95), paint, cab)
	for _, x in { -3.08, 3.08 } do
		block("Pillar", Vector3.new(0.24, 2.9, 0.3), at * CFrame.new(x, 5, -2.95), paint, cab)
	end
	block("Roof edge", Vector3.new(6.4, 0.35, 0.6), at * CFrame.new(0, 6.6, -2.8), paint, cab)
	block("Door", Vector3.new(0.24, 2.6, 4), at * CFrame.new(3.08, 2.3, -0.8), paint, cab)

	for _, bench in { { X = -1.6, Width = 1.9 }, { X = 1.3, Width = 3.2 } } do
		local x, width = bench.X, bench.Width
		block("Box", Vector3.new(width, 0.75, 1.9), at * CFrame.new(x, 1.58, 0.7), darkPaint, cab)
		block(
			"Backrest",
			Vector3.new(width, 2.3, 0.4),
			at * CFrame.new(x, 3.5, 1.75) * CFrame.Angles(math.rad(8), 0, 0),
			cloth,
			cab
		)
	end
	block("Bench", Vector3.new(3.2, 0.5, 1.9), at * CFrame.new(1.3, 2.2, 0.7), cloth, cab)

	local seat = Instance.new("Seat")
	seat.Size = Vector3.new(1.9, 0.5, 1.9)
	add(seat :: any, "DriverSeat", at * CFrame.new(-1.6, 2.2, 0.7), cloth, van)
	-- Only its prompt sits a player down, or getting out would sit them again.
	seat.CanTouch = false
end

local function buildDash(van: Model, at: CFrame)
	local dash = newModel("Dash", van)
	local plastic: Look = { Color = DASH }
	local rubber: Look = { Color = RUBBER }
	local steel: Look = { Color = STEEL, Material = Enum.Material.Metal }

	block("Board", Vector3.new(6.16, 1, 1), at * CFrame.new(0, 3.4, -2.35), {
		Color = DASH,
		IsSolid = true,
	}, dash)
	block(
		"Hood",
		Vector3.new(3.5, 1.16, 0.5),
		at * CFrame.new(-1.6, 4.36, -2.32) * CFrame.Angles(math.rad(-18), 0, 0),
		plastic,
		dash
	)
	block(
		"Gauges",
		Vector3.new(3.3, 1, 0.06),
		at
			* CFrame.new(-1.6, 4.36, -2.32)
			* CFrame.Angles(math.rad(-18), 0, 0)
			* CFrame.new(0, 0, 0.27),
		{ Color = Color3.new(0, 0, 0) },
		van
	)

	local wheelAt = at * CFrame.new(-1.6, 3.2, -0.95) * CFrame.Angles(math.rad(-58), 0, 0)
	local radius = 0.78
	for i = 1, RIM_PIECES do
		local angle = 2 * math.pi * i / RIM_PIECES
		rod(
			"Rim",
			0.15,
			2 * math.pi * radius / RIM_PIECES + 0.04,
			wheelAt
				* CFrame.Angles(0, 0, angle)
				* CFrame.new(radius, 0, 0)
				* CFrame.Angles(math.rad(90), 0, 0),
			rubber,
			dash
		)
	end
	block("Spoke", Vector3.new(1.5, 0.16, 0.07), wheelAt, rubber, dash)
	rod("Hub", 0.42, 0.14, wheelAt, rubber, dash)
	rod("Column", 0.18, 1.5, wheelAt * CFrame.new(0, 0, -0.75), rubber, dash)

	block(
		"Choke plate",
		Vector3.new(0.6, 0.6, 0.06),
		at * CFrame.new(-0.2, 3.5, -1.83),
		steel,
		dash
	)
	rod("ChokeKnob", 0.34, 0.24, at * CFrame.new(-0.2, 3.5, -1.68), {
		Color = Color3.fromRGB(24, 24, 26),
	}, van)
	rod("ChokeRod", 0.1, 0.9, at * CFrame.new(-0.2, 3.5, -2.2), steel, van)
	block("Key", Vector3.new(0.08, 0.3, 0.3), at * CFrame.new(-0.75, 3.4, -1.72), steel, van)
	block(
		"GasPedal",
		Vector3.new(0.4, 0.8, 0.1),
		at * CFrame.new(-1, 1.75, -2.3) * CFrame.Angles(math.rad(-35), 0, 0),
		rubber,
		van
	)
end

local function buildEngine(van: Model, at: CFrame)
	local stand = newModel("Stand", van)
	local iron: Look = { Color = IRON, Material = Enum.Material.Metal }
	local steel: Look = { Color = STEEL, Material = Enum.Material.Metal }
	local darkSteel: Look = { Color = DARK_STEEL, Material = Enum.Material.Metal, IsSolid = true }
	local red: Look = { Color = RED }
	local rubber: Look = { Color = RUBBER }

	for _, x in { -1.1, 1.1 } do
		for _, z in { -0.9, 0.9 } do
			block("Leg", Vector3.new(0.3, 2.6, 0.3), at * CFrame.new(x, 1.3, z), darkSteel, stand)
		end
		block("Rail", Vector3.new(0.3, 0.3, 2.6), at * CFrame.new(x, 2.7, 0), darkSteel, stand)
	end

	-- The fan faces the driver, who sees how fast the engine turns.
	local engine = newModel("Engine", van)
	local body = at * CFrame.new(0, 3.5, 0)
	local engineBlock = block("Block", Vector3.new(1.6, 1.5, 2.2), body, iron, engine)
	engine.PrimaryPart = engineBlock
	block("Sump", Vector3.new(1.2, 0.5, 1.8), body * CFrame.new(0, -0.95, 0), rubber, engine)
	block("Head", Vector3.new(1.3, 0.45, 2.2), body * CFrame.new(0, 0.95, 0), steel, engine)
	block("Rocker cover", Vector3.new(0.8, 0.35, 2), body * CFrame.new(-0.15, 1.33, 0), red, engine)
	rod(
		"Oil cap",
		0.3,
		0.16,
		body * CFrame.new(-0.15, 1.55, 0.6) * CFrame.Angles(math.rad(90), 0, 0),
		rubber,
		engine
	)
	for i = 0, 3 do
		rod(
			"Manifold",
			0.24,
			0.8,
			body * CFrame.new(1, 0.75, -0.8 + 0.5 * i) * CFrame.Angles(0, math.rad(90), 0),
			iron,
			engine
		)
	end
	block(
		"Carburettor",
		Vector3.new(0.5, 0.6, 0.6),
		body * CFrame.new(-0.95, 1.1, 0),
		steel,
		engine
	)
	rod(
		"Air filter",
		1.3,
		0.4,
		body * CFrame.new(-0.95, 1.65, 0) * CFrame.Angles(math.rad(90), 0, 0),
		rubber,
		engine
	)
	rod("Starter motor", 0.5, 1, body * CFrame.new(-1, -0.45, -0.5), rubber, engine)
	rod("Alternator", 0.6, 0.6, body * CFrame.new(1.05, 0, 0.8), steel, engine)
	block(
		"Belt",
		Vector3.new(0.06, 0.9, 0.12),
		body * CFrame.new(0.55, -0.2, 1.2) * CFrame.Angles(0, 0, math.rad(-60)),
		rubber,
		engine
	)

	local fan = newModel("Fan", van)
	local hub = rod("Hub", 0.5, 0.24, body * CFrame.new(0, 0.1, 1.3), rubber, fan)
	fan.PrimaryPart = hub
	for i = 0, 3 do
		block(
			"Blade",
			Vector3.new(0.38, 0.85, 0.05),
			body
				* CFrame.new(0, 0.1, 1.34)
				* CFrame.Angles(0, 0, math.rad(90 * i))
				* CFrame.new(0, 0.6, 0)
				* CFrame.Angles(0, math.rad(25), 0),
			{ Color = Color3.fromRGB(214, 176, 60) },
			fan
		)
	end

	local pipe = at * CFrame.new(1.9, 3.6, -0.1)
	rod("Exhaust", 0.36, 5, pipe * CFrame.Angles(math.rad(90), 0, 0), darkSteel, stand)
	local outlet = Instance.new("Attachment")
	outlet.Name = "Outlet"
	-- The long side of a cylinder is its X, and here X points up.
	outlet.CFrame = CFrame.new(2.6, 0, 0)
	outlet.Parent = stand:FindFirstChild("Exhaust")
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Enabled = false
	smoke.EmissionDirection = Enum.NormalId.Right
	smoke.Speed = NumberRange.new(2, 4)
	smoke.SpreadAngle = Vector2.new(14, 14)
	smoke.Lifetime = NumberRange.new(1.5, 2.6)
	smoke.Acceleration = Vector3.new(0.6, 0.8, 0)
	smoke.RotSpeed = NumberRange.new(-40, 40)
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.LightInfluence = 1
	smoke.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 3.2),
	})
	smoke.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	smoke.Parent = outlet

	block("Shelf", Vector3.new(1.4, 0.2, 1.2), at * CFrame.new(-2.5, 2.6, 0.4), {
		Color = WOOD,
		Material = Enum.Material.WoodPlanks,
	}, stand)
	for _, z in { 0, 0.8 } do
		block("Shelf leg", Vector3.new(0.2, 2.5, 0.2), at * CFrame.new(-2.5, 1.25, z), {
			Color = WOOD,
		}, stand)
	end
	block("Battery", Vector3.new(1.1, 0.8, 0.7), at * CFrame.new(-2.5, 3.1, 0.4), rubber, stand)
	rod(
		"Plus",
		0.16,
		0.16,
		at * CFrame.new(-2.8, 3.55, 0.4) * CFrame.Angles(math.rad(90), 0, 0),
		red,
		stand
	)
	rod(
		"Minus",
		0.16,
		0.16,
		at * CFrame.new(-2.2, 3.55, 0.4) * CFrame.Angles(math.rad(90), 0, 0),
		steel,
		stand
	)
end

local function writeOn(part: Part, face: Enum.NormalId, lines: { { Text: string, Share: number } })
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	local top = 0
	for _, line in lines do
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.04, top)
		label.Size = UDim2.fromScale(0.92, line.Share)
		label.FontFace = Font.fromEnum(Enum.Font.BuilderSansExtraBold)
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextScaled = true
		label.Text = line.Text
		label.Parent = gui
		top += line.Share
	end
	gui.Parent = part
end

local function buildSign(van: Model, at: CFrame)
	local sign = newModel("Sign", van)
	local wood: Look = { Color = WOOD, Material = Enum.Material.WoodPlanks, IsSolid = true }
	-- Beside the way from the spawn, where it is behind the driver in both
	-- views.
	for _, x in { 7, 21 } do
		block("Post", Vector3.new(0.4, 6, 0.4), at * CFrame.new(x, 3, 19.5), wood, sign)
	end
	local board = block("Board", Vector3.new(20, 5, 0.5), at * CFrame.new(14, 5.5, 20), {
		Color = Color3.fromRGB(34, 58, 92),
	}, sign)
	writeOn(board, Enum.NormalId.Back, {
		{ Text = "COLD START TEST", Share = 0.6 },
		{ Text = "Sit in the van and start the engine", Share = 0.34 },
	})
end

--[[
	The van at a spot on the ground, facing along its look direction, and its
	driver's seat. The caller parents the van.
]]
function Module.build(at: CFrame): (Model, Seat)
	local van = Instance.new("Model")
	van.Name = "Cold start van"
	-- The whole van arrives together, so a client never finds half of it.
	van.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	block("Snow", Vector3.new(34, 0.2, 34), at * CFrame.new(0, 0.1, -3), {
		Color = SNOW,
		Material = Enum.Material.Snow,
		IsSolid = true,
	}, van)
	local ground = at * CFrame.new(0, 0.2, 0)
	-- The middle of the cab, which standBeside looks for room from. The sign
	-- and the engine stand would pull it away from there.
	van.WorldPivot = ground
	buildCab(van, ground)
	buildDash(van, ground)
	buildEngine(van, ground * CFrame.new(0.3, 0, -7))
	buildSign(van, ground)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Sit"
	prompt.ActionText = "Sit down"
	prompt.ObjectText = "Valko van"
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	local seat = van:FindFirstChild("DriverSeat") :: Seat
	prompt.Parent = seat
	prompt.Triggered:Connect(function(player: Player)
		local humanoid = findSitter(player, seat, prompt)
		if humanoid then
			seat:Sit(humanoid)
		end
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		prompt.Enabled = seat.Occupant == nil
	end)
	return van, seat
end

return Module
