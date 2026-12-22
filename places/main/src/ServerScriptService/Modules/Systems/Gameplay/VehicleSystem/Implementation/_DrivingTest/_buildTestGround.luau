--!strict

const TestGroundCatalog = require("../TestGroundCatalog")

const SNOW = Color3.fromRGB(236, 241, 247)
const BOARD = Color3.fromRGB(31, 58, 92)
const POLE = Color3.fromRGB(226, 88, 34)
const ICE = Color3.fromRGB(168, 204, 224)
const POLE_GAP = 75
const RAMP_LENGTH = 24
const RAMP_WIDTH = 120
const BANK_WIDTH = 14
const BANK_HEIGHT = 7
const VOXEL = 4
-- Terrain stands half a voxel higher than the block that fills it.
const TERRAIN_RISE = VOXEL / 2
-- How far the ice lies above the snow around it, so the two don't flicker
const ICE_LIP = 0.1

-- Fills the terrain so that its surface ends at the top of the block.
local function fill(from: Vector3, to: Vector3, material: Enum.Material)
	local middle = (from + to) / 2 - Vector3.new(0, TERRAIN_RISE, 0)
	workspace.Terrain:FillBlock(CFrame.new(middle), to - from, material)
end

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3
): Part
	local new = Instance.new("Part")
	new.Name = name
	new.Anchored = true
	new.Size = size
	new.CFrame = frame
	new.Color = colour
	new.Material = Enum.Material.SmoothPlastic
	new.TopSurface = Enum.SurfaceType.Smooth
	new.BottomSurface = Enum.SurfaceType.Smooth
	new.Parent = parent
	return new
end

local function write(board: Part, face: Enum.NormalId, text: string)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.MaxDistance = 1500
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.94, 0.88)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Text = text
	label.Parent = gui
	gui.Parent = board
end

-- A board on two legs that reads the same from both sides.
local function sign(parent: Instance, text: string, frame: CFrame, size: Vector2)
	local lift = size.Y / 2 + 5
	local board = part(
		parent,
		"Sign",
		Vector3.new(size.X, size.Y, 0.6),
		frame * CFrame.new(0, lift, 0),
		BOARD
	)
	board.CanCollide = false
	write(board, Enum.NormalId.Front, text)
	write(board, Enum.NormalId.Back, text)
	for _, side in { -1, 1 } do
		local leg = part(
			parent,
			"Leg",
			Vector3.new(0.6, lift, 0.6),
			frame * CFrame.new(side * size.X * 0.42, lift / 2, 0.6),
			Color3.fromRGB(70, 70, 74)
		)
		leg.CanCollide = false
	end
end

-- A sheet of ice. It is a part, because ice made of terrain has bumps up to
-- half a stud high, and a lake is flat.
local function layIce(parent: Instance, from: Vector2, to: Vector2)
	local size, middle = to - from, (from + to) / 2
	local sheet = part(
		parent,
		"Ice",
		Vector3.new(size.X, 1, size.Y),
		CFrame.new(middle.X, TestGroundCatalog.Top + ICE_LIP - 0.5, middle.Y),
		ICE
	)
	sheet.Material = Enum.Material.Ice
	sheet.Reflectance = 0.08
	sheet.CastShadow = false
end

local function buildLanes(parent: Instance)
	local top, reach = TestGroundCatalog.Top, TestGroundCatalog.LaneReach
	for _, lane in TestGroundCatalog.Lanes do
		if lane.Material == Enum.Material.Ice then
			layIce(parent, Vector2.new(lane.From, -reach), Vector2.new(lane.To, reach))
		else
			fill(
				Vector3.new(lane.From, top - 8, -reach),
				Vector3.new(lane.To, top, reach),
				lane.Material
			)
		end
		local middle = (lane.From + lane.To) / 2
		for _, z in { -reach - 20, -40, reach + 20 } do
			sign(parent, string.upper(lane.Name), CFrame.new(middle, top, z), Vector2.new(30, 6))
		end
		for _, x in { lane.From, lane.To } do
			for z = -reach, reach, POLE_GAP do
				local pole = part(
					parent,
					"Pole",
					Vector3.new(0.3, 5, 0.3),
					CFrame.new(x, top + 2.5, z),
					POLE
				)
				pole.CanCollide = false
				pole.CastShadow = false
			end
		end
	end
end

-- Banks of ploughed snow around the ground, so a sliding car stays on it. The
-- ramp leads through a gap in the west one.
local function buildSnowBanks()
	local from, to = TestGroundCatalog.From, TestGroundCatalog.To
	local bottom = TestGroundCatalog.Top - 4
	local top = TestGroundCatalog.Top + BANK_HEIGHT
	local gap = RAMP_WIDTH / 2 + BANK_WIDTH
	local function bank(fromX: number, fromZ: number, toX: number, toZ: number)
		fill(Vector3.new(fromX, bottom, fromZ), Vector3.new(toX, top, toZ), Enum.Material.Snow)
	end
	bank(from.X, from.Y, to.X, from.Y + BANK_WIDTH)
	bank(from.X, to.Y - BANK_WIDTH, to.X, to.Y)
	bank(to.X - BANK_WIDTH, from.Y, to.X, to.Y)
	bank(from.X, from.Y, from.X + BANK_WIDTH, -gap)
	bank(from.X, gap, from.X + BANK_WIDTH, to.Y)
end

-- A smooth hill, which the fill methods cannot make: they build blocks and
-- balls, and a ball this flat would reach far under the ground.
local function buildHill()
	local hill = TestGroundCatalog.Hill
	local top = TestGroundCatalog.Top
	local corner =
		Vector3.new(hill.Middle.X - hill.Radius, top - VOXEL, hill.Middle.Y - hill.Radius)
	local region = Region3.new(
		corner,
		corner + Vector3.new(2 * hill.Radius, hill.Height + 2 * VOXEL, 2 * hill.Radius)
	):ExpandToGrid(VOXEL)
	local from = region.CFrame.Position - region.Size / 2
	local size = region.Size / VOXEL

	local materials: { { { Enum.Material } } } = table.create(size.X)
	local occupancies: { { { number } } } = table.create(size.X)
	for x = 1, size.X do
		materials[x] = table.create(size.Y)
		occupancies[x] = table.create(size.Y)
		for y = 1, size.Y do
			materials[x][y] = table.create(size.Z, Enum.Material.Glacier)
			occupancies[x][y] = table.create(size.Z, 0)
		end
		for z = 1, size.Z do
			local place = Vector2.new(from.X, from.Z) + Vector2.new(x - 0.5, z - 0.5) * VOXEL
			local out = math.min((place - hill.Middle).Magnitude / hill.Radius, 1)
			local height = top + hill.Height * (1 + math.cos(math.pi * out)) / 2 - TERRAIN_RISE
			for y = 1, size.Y do
				local filled = math.clamp((height - from.Y) / VOXEL - (y - 1), 0, 1)
				occupancies[x][y][z] = filled
				if filled == 0 then
					materials[x][y][z] = Enum.Material.Air
				end
			end
		end
	end
	workspace.Terrain:WriteVoxels(region, VOXEL, materials, occupancies)
end

local function wedge(parent: Instance, name: string, size: Vector3, frame: CFrame)
	local new = Instance.new("WedgePart")
	new.Name = name
	new.Anchored = true
	new.Size = size
	new.CFrame = frame
	new.Color = SNOW
	new.Material = Enum.Material.Concrete
	new:SetAttribute("Surface", "PackedSnow")
	new.Parent = parent
end

--[[
	Builds the driving test ground in the terrain, and returns its signs, poles
	and ramps.
]]
local function buildTestGround(): Model
	local ground = TestGroundCatalog
	local model = Instance.new("Model")
	model.Name = "DrivingTestGround"

	fill(
		Vector3.new(ground.From.X, ground.Bottom, ground.From.Y),
		Vector3.new(ground.To.X, ground.Top, ground.To.Y),
		Enum.Material.Glacier
	)
	buildLanes(model)
	buildSnowBanks()
	buildHill()

	local pad = ground.IcePad
	layIce(model, pad.From, pad.To)
	sign(
		model,
		"ICE TO SLIDE ON",
		CFrame.new(pad.From.X, ground.Top, 0) * CFrame.Angles(0, math.rad(90), 0),
		Vector2.new(40, 8)
	)

	sign(
		model,
		"HILL AND JUMP",
		CFrame.new(620, ground.Top, 480) * CFrame.Angles(0, math.rad(90), 0),
		Vector2.new(40, 8)
	)

	-- Both rise towards the back of the wedge: the way in goes up to +x, and
	-- the jump to -z. The way in covers the slope at the terrain's edge, which
	-- is one voxel wide.
	wedge(
		model,
		"WayIn",
		Vector3.new(RAMP_WIDTH, ground.Top, RAMP_LENGTH),
		CFrame.new(ground.From.X + VOXEL - RAMP_LENGTH / 2, ground.Top / 2, 0)
			* CFrame.Angles(0, math.rad(90), 0)
	)
	local jump = ground.Jump
	wedge(
		model,
		"Jump",
		jump.Size,
		CFrame.new(jump.Middle.X, ground.Top + jump.Size.Y / 2, jump.Middle.Y)
			* CFrame.Angles(0, math.rad(180), 0)
	)

	-- The board that shows the way from the spawn.
	sign(
		model,
		"DRIVE THE KETTU",
		CFrame.new(ground.From.X - RAMP_LENGTH, 0, -RAMP_WIDTH / 2 - 34)
			* CFrame.Angles(0, math.rad(90), 0),
		Vector2.new(56, 14)
	)
	return model
end

return buildTestGround
