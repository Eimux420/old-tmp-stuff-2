-- A grey car of blocks around the parts, only for the photo.
local old = workspace:FindFirstChild("Grey")
if old then old:Destroy() end
local grey = Instance.new("Folder")
grey.Name = "Grey"
grey.Parent = workspace

local GREY, INSIDE, DARK = Color3.fromHex("AEB4BC"), Color3.fromHex("737981"), Color3.fromHex("3A3D42")
local SILVER, LAMP, AMBER, RED = Color3.fromHex("D3D7DB"), Color3.fromHex("F1EEDD"), Color3.fromHex("D98A2B"), Color3.fromHex("A33A32")

local function part(size, cframe, colour, shape)
	local block = Instance.new("Part")
	block.Anchored = true
	block.Size = size
	block.CFrame = cframe
	block.Color = colour
	block.Material = Enum.Material.SmoothPlastic
	block.TopSurface = Enum.SurfaceType.Smooth
	block.BottomSurface = Enum.SurfaceType.Smooth
	if shape then block.Shape = shape end
	block.Parent = grey
	return block
end
local function box(x0, y0, z0, x1, y1, z1, colour)
	local a, b = Vector3.new(x0, y0, z0), Vector3.new(x1, y1, z1)
	part((b - a):Abs(), CFrame.new((a + b) / 2), colour)
end
local function both(x0, y0, z0, x1, y1, z1, colour)
	box(x0, y0, z0, x1, y1, z1, colour)
	box(-x0, y0, z0, -x1, y1, z1, colour)
end
local function beam(a, b, wide, deep, colour)
	for side = -1, 1, 2 do
		local from, to = Vector3.new(a.X * side, a.Y, a.Z), Vector3.new(b.X * side, b.Y, b.Z)
		local up = (to - from).Unit
		local right = up:Cross(Vector3.zAxis).Unit
		part(Vector3.new(wide, (to - from).Magnitude, deep), CFrame.fromMatrix((from + to) / 2, right, up), colour)
	end
end

both(2.53, 2.42, -6.62, 2.77, 3.02, -2.02, GREY)
both(2.42, 0.85, -6.72, 2.7, 2.42, -5.62, GREY)
both(2.5, 0.68, -2.95, 2.78, 2.42, -2.04, GREY)
box(-2.6, 1.3, -6.9, 2.6, 2.84, -6.62, GREY)
box(-2.45, 1.72, -6.96, 2.45, 2.62, -6.88, DARK)
box(-2.72, 1.02, -7.1, 2.72, 1.36, -6.86, SILVER)
both(1.55, 1.44, -6.96, 2.3, 1.62, -6.86, AMBER)
for side = -1, 1, 2 do
	part(Vector3.new(0.14, 0.78, 0.78), CFrame.new(side * 1.98, 2.17, -6.98) * CFrame.Angles(0, math.rad(90), 0), LAMP, Enum.PartType.Cylinder)
end
both(1.56, 1.3, -5.42, 1.64, 2.42, -2.4, INSIDE)
both(1.6, 2.36, -5.42, 2.53, 2.42, -2.2, INSIDE)
box(-2.5, 1.2, -6.62, 2.5, 1.3, -2.2, INSIDE)
box(-2.55, 1, -2.2, 2.55, 2.98, -2.08, INSIDE)
box(-2.6, 2.94, -2.2, 2.6, 3.1, -1.98, GREY)
box(-2.4, 0.86, -2.1, 2.4, 0.96, 3.9, DARK)
both(2.3, 0.62, -2.04, 2.74, 0.96, 2.2, GREY)
both(2.5, 2.42, 2.22, 2.78, 3.08, 7.4, GREY)
both(2.5, 0.68, 2.22, 2.78, 2.42, 2.95, GREY)
both(2.42, 0.85, 5.62, 2.72, 2.42, 7.4, GREY)
box(-2.5, 1, 7.2, 2.5, 3.06, 7.46, GREY)
box(-2.55, 3, 4.05, 2.55, 3.12, 7.4, GREY)
box(-2.5, 0.96, 2.9, 2.5, 3.06, 3.05, DARK)
box(-2.72, 1.02, 7.4, 2.72, 1.36, 7.62, SILVER)
box(-2.28, 4.78, -1.0, 2.28, 4.93, 3.4, GREY)
beam(Vector3.new(2.6, 3.06, -1.98), Vector3.new(2.28, 4.85, -0.93), 0.2, 0.13, GREY)
beam(Vector3.new(2.6, 3.06, 2.3), Vector3.new(2.28, 4.85, 2.3), 0.2, 0.17, GREY)
beam(Vector3.new(2.6, 3.06, 3.95), Vector3.new(2.28, 4.85, 3.28), 0.2, 0.3, GREY)
box(-0.32, 1.3, -4.95, 0.32, 2.42, -3.05, Color3.fromHex("8A9098"))
box(-0.26, 2.42, -4.85, 0.26, 2.62, -3.15, Color3.fromHex("8A9098"))
box(1.31, 1.3, -6.18, 2.19, 1.945, -5.42, Color3.fromHex("8A9098"))

-- A clean light ground, and nothing else in the photo.
if workspace:FindFirstChild("SpawnLocation") then workspace.SpawnLocation:Destroy() end
workspace.Baseplate:ClearAllChildren()
workspace.Baseplate.Color = Color3.fromHex("C9D3DC")
workspace.Baseplate.Material = Enum.Material.SmoothPlastic
workspace.Imports.Parent = game:GetService("ServerStorage")
workspace.Parts.Parent = game:GetService("ServerStorage")
if workspace:FindFirstChild("Show") then workspace.Show:Destroy() end

local opens = { door_l = CFrame.Angles(0, math.rad(-65), 0), door_r = CFrame.Angles(0, math.rad(65), 0), bonnet = CFrame.Angles(math.rad(55), 0, 0) }
for name, turn in opens do
	local model = workspace.Car[name]
	model:PivotTo(CFrame.new(model.PrimaryPart.Mount.WorldPosition) * turn)
end
game:GetService("ChangeHistoryService"):SetWaypoint("A grey car for the photo")
return #grey:GetChildren()