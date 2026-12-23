--!strict

const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const PlainEngine = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/PlainEngine"
)
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

const Metal = Enum.Material.Metal
const GREEN = Color3.fromRGB(74, 104, 84)
const IRON = Color3.fromRGB(66, 68, 74)
const RUBBER = Color3.fromRGB(32, 32, 35)
const BLUE = Color3.fromRGB(52, 92, 150)
const BORE = Color3.fromRGB(22, 22, 24)
const STEEL = Color3.fromRGB(176, 180, 188)

-- The floor of the barn, and the middle of the crankshaft over it
const FLOOR = 0.2
const CRANK_HEIGHT = 2.45

--[[
	The engine stand in the barn: an open frame on small wheels, with the bare
	block of the Kettu in it. The finished ones go over the plain blocks as soon as
	their files are there. The front of the engine looks at the barn's door.
	Each slot of the engine is an attachment on the block.
]]
local Module = {}

local function buildFrame(stand: Model, foot: CFrame)
	local function box(name: string, size: Vector3, at: Vector3, colour: Color3): Part
		return Shapes.box(stand, name, size, foot * CFrame.new(at), colour, Metal)
	end
	for _, side in { -1, 1 } do
		local x = side * 0.81
		box("Runner", Vector3.new(0.15, 0.13, 2.08), Vector3.new(x, 0.285, 0.06), GREEN)
		box("Post", Vector3.new(0.1, 1.95, 0.1), Vector3.new(x, 1.32, -0.43), GREEN)
		box("Rest", Vector3.new(0.24, 0.04, 0.24), Vector3.new(x, 2.31, -0.43), IRON)
		box("Post", Vector3.new(0.09, 2, 0.09), Vector3.new(side * 0.6, 1.34, 0.9), GREEN)
		for _, z in { -0.84, 0.96 } do
			local wheel = foot * CFrame.new(x, 0.13, z)
			Shapes.bar(stand, "Wheel", 0.07, 0.26, wheel, RUBBER, Enum.Material.Rubber)
		end
	end
	box("Bar", Vector3.new(1.5, 0.1, 0.1), Vector3.new(0, 0.3, 0.9), GREEN)
	-- The rear of the block stands on it.
	box("Tongue", Vector3.new(1.2, 0.08, 0.1), Vector3.new(0, 2.34, 0.86), IRON)
end

local function buildBlock(stand: Model, middle: CFrame): Part
	local function box(name: string, size: Vector3, at: Vector3, colour: Color3): Part
		return Shapes.box(stand, name, size, middle * CFrame.new(at), colour, Metal)
	end
	local block = box("Block", Vector3.new(0.7, 0.62, 1.6), Vector3.new(0, 0.33, 0), BLUE)
	for _, side in { -1, 1 } do
		-- The sides go lower than the middle, so the crankshaft shows from below.
		box("Side", Vector3.new(0.07, 0.42, 1.6), Vector3.new(side * 0.385, 0.14, 0), BLUE)
		box("Foot", Vector3.new(0.5, 0.1, 0.16), Vector3.new(side * 0.66, -0.07, -0.43), BLUE)
	end
	Shapes.bar(stand, "Crank", 1.7, 0.12, middle * CFrame.Angles(0, math.pi / 2, 0), STEEL, Metal)
	for _, z in PlainEngine.Cylinders do
		local bore = middle * CFrame.new(0, 0.636, z) * CFrame.Angles(0, 0, math.pi / 2)
		Shapes.bar(stand, "Bore", 0.01, 0.27, bore, BORE, Metal)
	end
	return block
end

local function addFinished(stand: Model, name: string, at: CFrame)
	local model = FinishedBody.new(name, at)
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.Anchored = true
		elseif piece:IsA("Attachment") then
			piece:Destroy()
		end
	end
	model.Parent = stand
end

--[[
	Builds the stand at place, on the floor of the barn, with the block in it.
]]
function Module.build(parent: Instance, place: CFrame): Model
	local stand = Instance.new("Model")
	stand.Name = "EngineStand"
	-- It only works whole.
	stand.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local foot = place * CFrame.new(0, FLOOR, 0)
	buildFrame(stand, foot)
	local middle = foot * CFrame.new(0, CRANK_HEIGHT, 0)
	local block = buildBlock(stand, middle)
	for slotId, at in PlainEngine.Slots :: { [string]: Vector3 } do
		local slot = Instance.new("Attachment")
		slot.Name = slotId
		slot.CFrame = block.CFrame:ToObjectSpace(middle * CFrame.new(at))
		slot.Parent = block
	end
	stand.PrimaryPart = block
	if FinishedBody.has("engine_stand", "block_1300") then
		FinishedBody.hide(stand:GetChildren())
		addFinished(stand, "engine_stand", foot)
		addFinished(stand, "block_1300", middle)
	end
	stand.Parent = parent
	return stand
end

return Module
