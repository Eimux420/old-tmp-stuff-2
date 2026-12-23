--!strict

const GeometryService = game:GetService("GeometryService")

const CONE_CORNERS = 8
-- Studs from the ground to a sign's lower edge
const LEG = 4
const BOARD = Color3.fromRGB(31, 58, 92)
const POST = Color3.fromRGB(94, 72, 52)
const SIGN_PIXELS = 24

--[[
	Builds stand-ins out of plain shapes. The real models take their place
	later.
]]
local Module = {}

local cone: BasePart? = nil

local function finish(
	part: BasePart,
	parent: Instance,
	name: string,
	size: Vector3,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
)
	part.Name = name
	part.Anchored = true
	part.CanTouch = false
	part.Size = size
	part.CFrame = place
	part.Color = colour
	part.Material = material or Enum.Material.SmoothPlastic
	part.Parent = parent
end

local function shaped(shape: Enum.PartType): Part
	local part = Instance.new("Part")
	part.Shape = shape
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

function Module.box(
	parent: Instance,
	name: string,
	size: Vector3,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
): Part
	local part = shaped(Enum.PartType.Block)
	finish(part, parent, name, size, place, colour, material)
	return part
end

-- Its full side looks to +Z, and it slopes down to -Z.
function Module.wedge(
	parent: Instance,
	name: string,
	size: Vector3,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
): Part
	local part = shaped(Enum.PartType.Wedge)
	finish(part, parent, name, size, place, colour, material)
	return part
end

-- A round bar that lies along X.
function Module.bar(
	parent: Instance,
	name: string,
	length: number,
	width: number,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
): Part
	local part = shaped(Enum.PartType.Cylinder)
	finish(part, parent, name, Vector3.new(length, width, width), place, colour, material)
	return part
end

-- A round post that stands on place.
function Module.post(
	parent: Instance,
	name: string,
	height: number,
	width: number,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
): Part
	local up = place * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
	return Module.bar(parent, name, height, width, up, colour, material)
end

function Module.ball(
	parent: Instance,
	name: string,
	size: Vector3,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
): Part
	local part = shaped(Enum.PartType.Ball)
	finish(part, parent, name, size, place, colour, material)
	return part
end

--[[
	Makes the cone that the trees are cut from, out of corner wedges. Call it
	once before cone. Without it the trees are blocks.
]]
function Module.makeConeAsync()
	if cone then
		return
	end
	local corners: { Part } = {}
	for index = 1, CONE_CORNERS do
		local corner = shaped(Enum.PartType.CornerWedge)
		corner.Size = Vector3.new(4, 8, 4)
		corner.CFrame = CFrame.Angles(0, index * 2 * math.pi / CONE_CORNERS, 0)
			* CFrame.new(-2, 0, 2)
		corners[index] = corner
	end
	local first = table.remove(corners) :: Part
	local isMade, made = pcall(function(): { Instance }
		return GeometryService:UnionAsync(first, corners, {
			CollisionFidelity = Enum.CollisionFidelity.Box,
			RenderFidelity = Enum.RenderFidelity.Automatic,
			SplitApart = false,
		})
	end)
	local union = if isMade then made[1] else nil
	if union and union:IsA("PartOperation") then
		union.UsePartColor = true
		cone = union
	else
		warn(`No cone for the trees: {made}`)
	end
end

-- A cone whose middle is at place.
function Module.cone(
	parent: Instance,
	name: string,
	size: Vector3,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
): BasePart
	local part: BasePart = if cone then cone:Clone() else shaped(Enum.PartType.Block)
	finish(part, parent, name, size, place, colour, material)
	return part
end

function Module.folder(parent: Instance, name: string): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function write(board: Part, face: Enum.NormalId, text: string)
	local surface = Instance.new("SurfaceGui")
	surface.Face = face
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = SIGN_PIXELS
	surface.LightInfluence = 0.3
	surface.MaxDistance = 700
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.92, 0.84)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.BuilderSansBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Text = text
	label.Parent = surface
	surface.Parent = board
end

-- A board with its middle at place, that reads from the front only.
function Module.board(parent: Instance, text: string, place: CFrame, size: Vector2): Part
	local board = Module.box(parent, "Sign", Vector3.new(size.X, size.Y, 0.4), place, BOARD)
	if text ~= "" then
		write(board, Enum.NormalId.Front, text)
	end
	return board
end

--[[
	A board on two legs that stands on place. It reads the same from both sides,
	or only from the front.
]]
function Module.sign(
	parent: Instance,
	text: string,
	place: CFrame,
	size: Vector2,
	isOneSided: boolean?
): Part
	local middle = place * CFrame.new(0, LEG + size.Y / 2, 0)
	local board = Module.board(parent, text, middle, size)
	if not isOneSided then
		write(board, Enum.NormalId.Back, text)
	end
	for _, side in { -1, 1 } do
		Module.box(
			parent,
			"Leg",
			Vector3.new(0.5, LEG, 0.4),
			place * CFrame.new(side * size.X * 0.4, LEG / 2, 0),
			POST,
			Enum.Material.Wood
		)
	end
	return board
end

return Module
