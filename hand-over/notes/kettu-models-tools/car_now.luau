
local AssetService = game:GetService("AssetService")
local Slots = game:GetService("HttpService"):JSONDecode([==[{"wheel_fl": {"model": "wheel_steel", "at": [-2.357, 1.036, -4.286], "turn": 180, "corners": {"Rim": [[0.255, -0.6098, -0.2526], [0.255, 0.6098, 0.2526], [0.255, -0.2526, 0.6098], [0.255, 0.2526, -0.6098], [0.24, -0.0636, -0.0636], [0.02, -0.5081, 0.2105], [0.02, 0.2105, 0.5081], [0.02, 0.5081, -0.2105]], "Tyre": [[0.29, -0.5869, -0.5869], [0.29, 0.5869, 0.5869], [-0.29, -0.4384, 0.4384], [-0.29, 0.4384, -0.4384], [0.29, -0.7668, 0.3176], [0.29, 0.3176, -0.7668], [-0.29, -0.5728, -0.2373], [-0.29, 0.2373, 0.5728]]}}, "wheel_fr": {"model": "wheel_steel", "at": [2.357, 1.036, -4.286], "turn": 0, "corners": {"Rim": [[0.255, -0.6098, -0.2526], [0.255, 0.6098, 0.2526], [0.255, -0.2526, 0.6098], [0.255, 0.2526, -0.6098], [0.24, -0.0636, -0.0636], [0.02, -0.5081, 0.2105], [0.02, 0.2105, 0.5081], [0.02, 0.5081, -0.2105]], "Tyre": [[0.29, -0.5869, -0.5869], [0.29, 0.5869, 0.5869], [-0.29, -0.4384, 0.4384], [-0.29, 0.4384, -0.4384], [0.29, -0.7668, 0.3176], [0.29, 0.3176, -0.7668], [-0.29, -0.5728, -0.2373], [-0.29, 0.2373, 0.5728]]}}, "wheel_rl": {"model": "wheel_steel", "at": [-2.357, 1.036, 4.286], "turn": 180, "corners": {"Rim": [[0.255, -0.6098, -0.2526], [0.255, 0.6098, 0.2526], [0.255, -0.2526, 0.6098], [0.255, 0.2526, -0.6098], [0.24, -0.0636, -0.0636], [0.02, -0.5081, 0.2105], [0.02, 0.2105, 0.5081], [0.02, 0.5081, -0.2105]], "Tyre": [[0.29, -0.5869, -0.5869], [0.29, 0.5869, 0.5869], [-0.29, -0.4384, 0.4384], [-0.29, 0.4384, -0.4384], [0.29, -0.7668, 0.3176], [0.29, 0.3176, -0.7668], [-0.29, -0.5728, -0.2373], [-0.29, 0.2373, 0.5728]]}}, "wheel_rr": {"model": "wheel_steel", "at": [2.357, 1.036, 4.286], "turn": 0, "corners": {"Rim": [[0.255, -0.6098, -0.2526], [0.255, 0.6098, 0.2526], [0.255, -0.2526, 0.6098], [0.255, 0.2526, -0.6098], [0.24, -0.0636, -0.0636], [0.02, -0.5081, 0.2105], [0.02, 0.2105, 0.5081], [0.02, 0.5081, -0.2105]], "Tyre": [[0.29, -0.5869, -0.5869], [0.29, 0.5869, 0.5869], [-0.29, -0.4384, 0.4384], [-0.29, 0.4384, -0.4384], [0.29, -0.7668, 0.3176], [0.29, 0.3176, -0.7668], [-0.29, -0.5728, -0.2373], [-0.29, 0.2373, 0.5728]]}}, "battery": {"model": "battery_std", "at": [1.75, 1.95, -5.8], "turn": 0, "corners": {"Battery": [[-0.307, 0.64, -0.297], [0.13, 0.04, -0.262], [0.298, 0.625, 0.093], [0.175, 0.565, -0.305], [-0.298, 0.625, 0.093], [-0.13, 0.04, -0.32], [-0.175, 0.565, -0.115], [0.307, 0.64, -0.123]]}}, "carb": {"model": "carb_single", "at": [0.34, 2.1, -4.0], "turn": 0, "corners": {"Carburettor": [[1.06, 0.63, -0.745], [0.64, 0.33, 0.33], [0.61, 0.16, -0.34], [0.5828, 0.75, -0.0443], [0.955, 0.485, -0.3], [0.82, 0.12, 0.035], [0.58, 0.385, -0.13], [0.845, 0.49, -0.58]]}}, "door_l": {"model": "door_l", "at": [-2.8, 2.0, -1.97], "turn": 0, "opens": {"around": [0, 1, 0], "to": -65}, "corners": {"Door": [[0.643, 2.7, 4.1], [0.1653, -0.99, 0.0775], [0.1153, -0.99, 3.8357], [0.503, 2.7, 1.0736], [0.596, 0.33, 1.92], [0.167, 1.02, 0.0558], [0.0955, 0.9, 4.06], [0.405, 0.11, 3.09]], "Glass": [[0.552, 2.62, 4.02], [0.512, 2.62, 1.1223], [0.512, 2.62, 4.02], [0.552, 2.62, 1.1223]]}}, "door_r": {"model": "door_r", "at": [2.8, 2.0, -1.97], "turn": 0, "opens": {"around": [0, 1, 0], "to": 65}, "corners": {"Door": [[-0.643, 2.7, 4.1], [-0.1653, -0.99, 0.0775], [-0.1153, -0.99, 3.8357], [-0.503, 2.7, 1.0736], [-0.596, 0.33, 1.92], [-0.167, 1.02, 0.0558], [-0.0955, 0.9, 4.06], [-0.405, 0.11, 3.09]], "Glass": [[-0.552, 2.62, 4.02], [-0.512, 2.62, 1.1223], [-0.552, 2.62, 1.1223], [-0.512, 2.62, 4.02]]}}, "bonnet": {"model": "bonnet_steel", "at": [0, 3.22, -2.26], "turn": 0, "opens": {"around": [1, 0, 0], "to": 55}, "corners": {"Bonnet": [[-2.4994, -0.1474, -0.0], [2.2301, -0.3011, -4.29], [-2.2301, -0.3011, -4.29], [2.4994, -0.1474, -0.0], [0.0, -0.1492, -0.61], [0.0, -0.25, -3.42], [-2.4582, -0.1911, -1.94], [2.4582, -0.1911, -1.94]]}}}]==])
if workspace:FindFirstChild("Car") then
	workspace.Car:Destroy()
end
local car = Instance.new("Folder")
car.Name = "Car"
car.Parent = workspace

-- How far a place is from the mesh itself. A ray would only find its rough collision shape.
local meshes = {}
local function distance(part, place)
	meshes[part.MeshId] = meshes[part.MeshId] or AssetService:CreateEditableMeshAsync(part.MeshContent)
	local _, near = meshes[part.MeshId]:FindClosestPointOnSurface(place)
	return (near - place).Magnitude
end

local report = {}
for name, slot in Slots do
	local source = workspace.Parts:FindFirstChild(slot.model)
	if not source then
		table.insert(report, string.format("%s: EMPTY, because Workspace.Parts has no %s", name, slot.model))
		continue
	end
	local model = source:Clone()
	local home = CFrame.new(slot.at[1], slot.at[2], slot.at[3]) * CFrame.Angles(0, math.rad(slot.turn), 0)
	model.Name = name
	local main, bolts = model.PrimaryPart, {}
	main.Anchored = true
	-- The game's part system puts a part on its slot in the same way.
	model:PivotTo(home * main.Mount.CFrame:Inverse())
	model.Parent = car
	for _, point in main:GetChildren() do
		if point:IsA("Attachment") and point.Name ~= "Mount" then
			table.insert(bolts, string.format("%s %.3f", point.Name, distance(main, point.Position)))
		end
	end
	table.sort(bolts)
	-- Where the corners of the file belong on the car. The Mount was just put on the slot, so its own
	-- place would prove nothing.
	local off = 0
	for mesh, corners in slot.corners do
		for _, corner in corners do
			local place = home * Vector3.new(corner[1], corner[2], corner[3])
			off = math.max(off, distance(model[mesh], model[mesh].CFrame:PointToObjectSpace(place)))
		end
	end
	local line = "%s: at most %.4f studs from its place on the car, bolts from the metal: %s"
	table.insert(report, string.format(line, name, off, table.concat(bolts, ", ")))
end
table.sort(report)
return table.concat(report, "\n")

