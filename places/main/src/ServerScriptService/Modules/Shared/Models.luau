--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Holds each finished model under its own name, on the server and on every
-- player's device.
const FOLDER = "Models"

--[[
	Hands out the finished models by name, such as "stove", and plain blocks for
	one that isn't finished:

		Models:Get("stove", function()
			return Models.block(Vector3.new(3, 4, 3), Color3.fromRGB(60, 60, 64))
		end)

	So a system can be built before its models are. A finished one shows up by
	itself once it is in the game (docs/specs/phase-1-shared-2.md).

	A thing that stands in the world has its pivot where it stands, in the
	blocks and in the finished model, or it moves when that one comes. A car part
	is different: its place is the attachment Mount in its PrimaryPart, and its
	pivot is just that part's own (assets/models/Models done.md). So block is not
	for car parts.
]]
local Module = {}

local function find(name: string): Model?
	local folder = ReplicatedStorage:FindFirstChild(FOLDER)
	local model = folder and folder:FindFirstChild(name)
	return if model and model:IsA("Model") then model else nil
end

--[[
	Whether the finished model is there.
]]
function Module:Has(name: string): boolean
	return find(name) ~= nil
end

--[[
	A new model with this name, which belongs to the caller. It isn't in the
	world yet, and nothing in it is anchored. Anchor what comes back and not only
	the plain blocks, or the finished model falls over.

	name is a model's and not a part type's: the part type door has the models
	door_l and door_r.
]]
function Module:Get(name: string, buildPlain: () -> Model): Model
	local finished = find(name)
	local model = if finished then finished:Clone() else buildPlain()
	model.Name = name
	return model
end

--[[
	A plain block that stands on its pivot. middle is where its middle is
	instead, seen from the pivot.
]]
function Module.block(size: Vector3, color: Color3, middle: Vector3?): Model
	local block = Instance.new("Part")
	block.Name = "Block"
	block.Size = size
	block.Color = color
	block.Material = Enum.Material.SmoothPlastic
	block.TopSurface = Enum.SurfaceType.Smooth
	block.BottomSurface = Enum.SurfaceType.Smooth
	block.CFrame = CFrame.new(middle or Vector3.new(0, size.Y / 2, 0))
	block.PivotOffset = block.CFrame:Inverse()

	local model = Instance.new("Model")
	block.Parent = model
	model.PrimaryPart = block
	return model
end

return Module
