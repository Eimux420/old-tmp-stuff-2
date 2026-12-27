--!strict

const BOARD = Color3.fromRGB(31, 58, 92)
const LEG = Color3.fromRGB(70, 70, 74)
const THICKNESS = 0.6
-- Studs from the ground to the bottom of the board
const LEG_LENGTH = 5

local function newPart(parent: Instance, name: string, size: Vector3, frame: CFrame): Part
	local new = Instance.new("Part")
	new.Name = name
	new.Anchored = true
	new.CanCollide = false
	new.Size = size
	new.CFrame = frame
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

--[[
	Puts up a board on two legs that reads the same from both sides. The frame
	is on the ground under its middle.
]]
local function addSign(parent: Instance, text: string, frame: CFrame, size: Vector2): Part
	local lift = size.Y / 2 + LEG_LENGTH
	local board = newPart(
		parent,
		"Sign",
		Vector3.new(size.X, size.Y, THICKNESS),
		frame * CFrame.new(0, lift, 0)
	)
	board.Color = BOARD
	write(board, Enum.NormalId.Front, text)
	write(board, Enum.NormalId.Back, text)
	for _, side in { -1, 1 } do
		local leg = newPart(
			parent,
			"Leg",
			Vector3.new(THICKNESS, lift, THICKNESS),
			frame * CFrame.new(side * size.X * 0.42, lift / 2, THICKNESS)
		)
		leg.Color = LEG
	end
	return board
end

return addSign
