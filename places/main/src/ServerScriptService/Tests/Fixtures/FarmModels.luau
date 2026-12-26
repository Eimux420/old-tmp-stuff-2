--!strict

const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)

-- Written from assets/models/upload/farm_points.json of the branch farm-models.
-- Middle and size of every mesh, seen from the model's zero point.
export type Mesh = { Name: string, Middle: Vector3, Size: Vector3 }
export type Point = { Name: string, At: Vector3, Out: Vector3? }
export type Shape = { Meshes: { Mesh }, Points: { Point } }

const v = Vector3.new

const SHAPES: { [string]: Shape } = {
	barn = {
		Meshes = {
			{ Name = "Barn", Middle = v(0, 12.4424, 0), Size = v(62.8, 28.4848, 43.0317) },
			{ Name = "Inside", Middle = v(0, 7.6, 0), Size = v(58.4, 14.8, 38.4) },
			{ Name = "Glass", Middle = v(0, 8, 0), Size = v(59.24, 4, 6) },
		},
		Points = {},
	},
	barn_door_l = {
		Meshes = {
			{ Name = "Leaf", Middle = v(5.485, 6.15, 0), Size = v(10.97, 12.3, 0.48) },
		},
		Points = {},
	},
	barn_door_r = {
		Meshes = {
			{ Name = "Leaf", Middle = v(-5.485, 6.15, 0), Size = v(10.97, 12.3, 0.48) },
		},
		Points = {},
	},
	barn_snow = {
		Meshes = {
			{ Name = "Snow", Middle = v(0, 21.3956, 0), Size = v(62.8, 13.0891, 43.419) },
		},
		Points = {},
	},
	house = {
		Meshes = {
			{ Name = "House", Middle = v(0, 12.1, -0.9916), Size = v(42.8, 27.8, 35.0015) },
			{ Name = "Inside", Middle = v(0, 5.1, 0), Size = v(38.4, 9.8, 28.4) },
			{ Name = "Glass", Middle = v(0, 5.2, 0), Size = v(39.24, 3.6, 29.24) },
		},
		Points = {
			{ Name = "Smoke", At = v(-15, 26, 11.8), Out = v(0, 1, 0) },
		},
	},
	house_snow = {
		Meshes = {
			{ Name = "Snow", Middle = v(0, 14.759, -0.9845), Size = v(42.8, 12.4471, 35.3852) },
		},
		Points = {},
	},
	gate = {
		Meshes = {
			{ Name = "Gate", Middle = v(0, 7.3371, 0), Size = v(28.84, 17.0743, 1.8) },
		},
		Points = {
			{ Name = "Name", At = v(0, 13, 0), Out = v(0, 0, -1) },
		},
	},
	gate_snow = {
		Meshes = {
			{ Name = "Snow", Middle = v(0, 15.9, 0), Size = v(28.84, 0.7735, 1.8463) },
		},
		Points = {},
	},
	box_motor = {
		Meshes = {
			{ Name = "Crate", Middle = v(0, 1.18, 0), Size = v(5, 2.36, 3.2) },
			{ Name = "Lid", Middle = v(0, 2.482, 0), Size = v(5, 0.236, 3.2) },
			{ Name = "FrontMotor", Middle = v(0, 1.27, -1.555), Size = v(3.7, 1.3, 0.09) },
			{ Name = "TopMotor", Middle = v(0, 2.49, 0), Size = v(3.4, 0.06, 1.5) },
		},
		Points = {
			{ Name = "LidHinge", At = v(0, 2.36, 1.6), Out = v(0, 0, 1) },
		},
	},
	box_body = {
		Meshes = {
			{ Name = "Crate", Middle = v(0, 1.18, 0), Size = v(5, 2.36, 3.2) },
			{ Name = "Lid", Middle = v(0, 2.482, 0), Size = v(5, 0.236, 3.2) },
			{ Name = "FrontBody", Middle = v(0, 1.27, -1.555), Size = v(3.7, 1.3, 0.09) },
			{ Name = "TopBody", Middle = v(0, 2.49, 0), Size = v(3.4, 0.06, 1.5) },
		},
		Points = {
			{ Name = "LidHinge", At = v(0, 2.36, 1.6), Out = v(0, 0, 1) },
		},
	},
	box_seats = {
		Meshes = {
			{ Name = "Crate", Middle = v(0, 1.18, 0), Size = v(5, 2.36, 3.2) },
			{ Name = "Lid", Middle = v(0, 2.482, 0), Size = v(5, 0.236, 3.2) },
			{ Name = "FrontSeats", Middle = v(0, 1.27, -1.555), Size = v(3.7, 1.3, 0.09) },
			{ Name = "TopSeats", Middle = v(0, 2.49, 0), Size = v(3.4, 0.06, 1.5) },
		},
		Points = {
			{ Name = "LidHinge", At = v(0, 2.36, 1.6), Out = v(0, 0, 1) },
		},
	},
	workbench = {
		Meshes = {
			{ Name = "Bench", Middle = v(0, 1.6, 0.0025), Size = v(12, 3.2, 3.005) },
			{ Name = "Things", Middle = v(0.175, 2.505, -0.415), Size = v(9.45, 3.37, 3.01) },
			{ Name = "Tools", Middle = v(2.05, 5.8, 1.53), Size = v(7.5, 3, 0.1) },
		},
		Points = {},
	},
	bed = {
		Meshes = {
			{ Name = "Bed", Middle = v(0, 1.3, 0), Size = v(3.9, 2.6, 7.16) },
			{ Name = "Blanket", Middle = v(0, 1.37, -1.1), Size = v(3.8, 1.02, 4.4) },
		},
		Points = {},
	},
	stove = {
		Meshes = {
			{ Name = "Stove", Middle = v(0, 2.465, -0.0817), Size = v(3, 4.93, 3.1633) },
			{ Name = "Pipe", Middle = v(0, 6.89, 0.8), Size = v(1.24, 5.82, 1.24) },
			{ Name = "Door", Middle = v(-0.04, 2.19, -1.455), Size = v(2.04, 1.58, 0.29) },
			{ Name = "GlowDoor", Middle = v(0, 2.19, -1.445), Size = v(0.734, 0.72, 0.03) },
			{ Name = "GlowFire", Middle = v(0, 1.865, 0.33), Size = v(1.68, 0.67, 0.66) },
		},
		Points = {
			{ Name = "DoorHinge", At = v(-0.99, 2.19, -1.375), Out = v(-1, 0, 0) },
			{ Name = "Fire", At = v(0, 2.1, -0.2), Out = v(0, 0, -1) },
			{ Name = "Smoke", At = v(0, 9.8, 0.8), Out = v(0, 1, 0) },
		},
	},
	woodbox = {
		Meshes = {
			{ Name = "Woodbox", Middle = v(0, 1.04, 0), Size = v(5, 2.08, 2.72) },
		},
		Points = {},
	},
	log = {
		Meshes = {
			{ Name = "Log", Middle = v(0, 0.0047, 0.0208), Size = v(2, 0.6898, 0.7114) },
		},
		Points = {},
	},
	house_door = {
		Meshes = {
			{ Name = "Leaf", Middle = v(2.1833, 3.7, 0), Size = v(4.3933, 7.36, 0.6) },
			{ Name = "Glass", Middle = v(2.2, 5.55, 0), Size = v(2.96, 2.4, 0.02) },
		},
		Points = {},
	},
	home = {
		Meshes = {
			{ Name = "Home", Middle = v(0, 3.79, 0), Size = v(38.14, 7.18, 28.14) },
		},
		Points = {},
	},
	name_koivuranta = {
		Meshes = {
			{ Name = "Koivuranta", Middle = v(0, 0.125, 0), Size = v(18, 3.25, 0.4) },
		},
		Points = {},
	},
	name_granlund = {
		Meshes = {
			{ Name = "Granlund", Middle = v(0, 0.125, 0), Size = v(18, 3.25, 0.4) },
		},
		Points = {},
	},
	boards_house = {
		Meshes = {
			{
				Name = "House",
				Middle = v(-0.0048, -0.0441, -0.1775),
				Size = v(5.7812, 3.8032, 0.125),
			},
		},
		Points = {},
	},
	boards_barn = {
		Meshes = {
			{
				Name = "Barn",
				Middle = v(-0.0026, 0.1217, -0.1775),
				Size = v(7.7701, 4.9525, 0.125),
			},
		},
		Points = {},
	},
	sign_free_farm = {
		Meshes = {
			{ Name = "Sign", Middle = v(0, 2.8, 0.14), Size = v(7, 6.8, 0.56) },
		},
		Points = {},
	},
	work_lamp = {
		Meshes = {
			{ Name = "Stand", Middle = v(0, 3.21, 0.375), Size = v(2.7713, 6.42, 2.45) },
			{ Name = "Head", Middle = v(0, 6.4, -0.04), Size = v(1.6, 1.2, 0.58) },
			{ Name = "GlowHead", Middle = v(0, 6.3, -0.254), Size = v(1.24, 0.84, 0.028) },
		},
		Points = {
			{ Name = "Aim", At = v(0, 6.3, 0), Out = v(0, 0, -1) },
		},
	},
	barn_lamp = {
		Meshes = {
			{ Name = "Shade", Middle = v(0, -0.49, 0), Size = v(1.5599, 0.98, 1.6) },
			{ Name = "GlowBulb", Middle = v(0, -0.97, 0), Size = v(0.4375, 0.52, 0.46) },
		},
		Points = {
			{ Name = "Light", At = v(0, -1, 0), Out = v(0, -1, 0) },
		},
	},
	house_lamp = {
		Meshes = {
			{ Name = "ShadeHouse", Middle = v(0, -1.115, 0), Size = v(1.5599, 2.23, 1.6) },
			{ Name = "GlowHouse", Middle = v(0, -2.22, 0), Size = v(0.4375, 0.52, 0.46) },
		},
		Points = {
			{ Name = "Light", At = v(0, -2.3, 0), Out = v(0, -1, 0) },
		},
	},
}

const HALF_TURN = CFrame.Angles(0, math.pi, 0)
const COLOURS = {
	Color3.fromRGB(196, 160, 84),
	Color3.fromRGB(84, 132, 160),
	Color3.fromRGB(120, 156, 96),
	Color3.fromRGB(168, 104, 96),
}

--[[
	Stand-ins for the finished models of the farm: plain boxes with their names,
	sizes, places and points. They are for specs and for a look in Studio, until
	the files are there.
]]
local Module = {}

Module.Shapes = SHAPES

local function build(name: string, shape: Shape): Model
	local model = Instance.new("Model")
	model.Name = name
	for number, mesh in shape.Meshes do
		local part = Instance.new("Part")
		part.Name = mesh.Name
		part.Size = mesh.Size
		-- Roblox turns a mesh half around when it comes in.
		part.CFrame = CFrame.new(mesh.Middle) * HALF_TURN
		part.Color = COLOURS[(number - 1) % #COLOURS + 1]
		part.Parent = model
		if number == 1 then
			model.PrimaryPart = part
		end
	end
	local main = model.PrimaryPart :: BasePart
	local function addPoint(point: string, at: CFrame)
		local attachment = Instance.new("Attachment")
		attachment.Name = point
		attachment.CFrame = main.CFrame:ToObjectSpace(at)
		attachment.Parent = main
	end
	addPoint("Mount", CFrame.identity)
	for _, point in shape.Points do
		addPoint(point.Name, CFrame.new(point.At))
	end
	return model
end

--[[
	The folder Models as it will stand in ReplicatedStorage. It belongs to the
	caller, and holds only these models, or all.
]]
function Module.build(names: { string }?): Folder
	local folder = Instance.new("Folder")
	folder.Name = "Models"
	for name, shape in SHAPES do
		if names == nil or table.find(names, name) then
			build(name, shape).Parent = folder
		end
	end
	return folder
end

--[[
	Adds a stand-in for the model of every piece of furniture in the house: one box, as big
	as its place. They are no part of build, because the real files aren't all made yet.
]]
function Module.addFurniture(folder: Folder)
	for _, piece in FarmLayout.Furniture do
		if folder:FindFirstChild(piece.Model) then
			continue
		end
		local size = piece.Size
		local middle = if piece.IsHanging then v(0, 0, -size.Z / 2) else v(0, size.Y / 2, 0)
		local shape: Shape = {
			Meshes = { { Name = "Piece", Middle = middle, Size = size } },
			Points = {},
		}
		build(piece.Model, shape).Parent = folder
	end
end

return Module
