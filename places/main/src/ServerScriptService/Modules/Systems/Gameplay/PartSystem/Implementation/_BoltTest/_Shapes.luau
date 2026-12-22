--!strict

--[[
	Small helpers to build the test's stand-ins out of plain parts. The model
	maker's real models take their place later.
]]

export type Look = {
	Color: Color3,
	Material: Enum.Material,
	Transparency: number?,
}

local Module = {}

local function make(parent: Instance, name: string, size: Vector3, place: CFrame, look: Look): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = place
	part.Color = look.Color
	part.Material = look.Material
	part.Transparency = look.Transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = true
	part.Parent = parent
	return part
end

function Module.box(parent: Instance, name: string, size: Vector3, place: CFrame, look: Look): Part
	return make(parent, name, size, place, look)
end

-- A round plate or tube, along the place's X axis.
function Module.disc(
	parent: Instance,
	name: string,
	length: number,
	width: number,
	place: CFrame,
	look: Look
): Part
	local part = make(parent, name, Vector3.new(length, width, width), place, look)
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- A square bar between two points, in the space of place.
function Module.bar(
	parent: Instance,
	name: string,
	from: Vector3,
	to: Vector3,
	thickness: number,
	place: CFrame,
	look: Look
): Part
	local size = Vector3.new(thickness, thickness, (to - from).Magnitude)
	return make(parent, name, size, place * CFrame.lookAt((from + to) / 2, to), look)
end

function Module.point(root: BasePart, name: string, place: CFrame): Attachment
	local point = Instance.new("Attachment")
	point.Name = name
	point.CFrame = place
	point.Parent = root
	return point
end

-- A bolt's point, which looks out of the bolt's head.
function Module.bolt(root: BasePart, number: number, at: Vector3, out: Vector3)
	Module.point(root, `Bolt{number}`, CFrame.lookAlong(at, out))
end

--[[
	Makes loose parts one thing that can be carried: all of them follow root.
]]
function Module.join(model: Model, root: BasePart)
	model.PrimaryPart = root
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			if part ~= root then
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = root
				weld.Part1 = part
				weld.Parent = part
			end
			part.Anchored = false
		end
	end
end

-- Words on one face of a part.
function Module.words(
	part: BasePart,
	face: Enum.NormalId,
	text: string,
	color: Color3,
	font: Enum.Font
): TextLabel
	local surface = Instance.new("SurfaceGui")
	surface.Face = face
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 40
	surface.LightInfluence = 0.3
	surface.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.Font = font
	label.Parent = surface
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0.08, 0)
	padding.PaddingBottom = UDim.new(0.08, 0)
	padding.PaddingLeft = UDim.new(0.05, 0)
	padding.PaddingRight = UDim.new(0.05, 0)
	padding.Parent = label
	return label
end

return Module
