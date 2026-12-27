--!strict

const ContentProvider = game:GetService("ContentProvider")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const GlovedHand = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/GlovedHand"
)
const Models = require("@game/ServerScriptService/Modules/Shared/Models")

--[[
	The tool on a bolt that is being turned, and the hand that holds it. Its handle
	goes round with the bolt, once for all 8 steps, so it shows how far the bolt is
	even where a finger covers the ring.

	It is the finished model with the tool's id for a name, such as wrench. While
	there is none, it is made of a few plain parts.
]]
local Module = {}
Module.__index = Module

type Piece = {
	Size: Vector3,
	-- From the bolt's head: -Z looks out of it, and the handle goes along +Y.
	Place: CFrame,
	Colour: Color3,
	Material: Enum.Material,
	IsRound: boolean?, -- a cylinder along its X axis
}

const STEEL = Color3.fromRGB(188, 192, 200)
const RED = Color3.fromRGB(176, 42, 36)
const BLACK = Color3.fromRGB(30, 31, 36)
const METAL, PLASTIC = Enum.Material.Metal, Enum.Material.SmoothPlastic
-- Turn a cylinder to go out of the bolt, or along the handle.
const OUT = CFrame.Angles(0, math.pi / 2, 0)
const ALONG = CFrame.Angles(0, 0, math.pi / 2)
-- A wrench's handle leans away from the part, so the hand has room. Its model is
-- straight, like the plain parts below.
const LEAN: { [string]: CFrame? } = { wrench = CFrame.Angles(math.rad(-8), 0, 0) }
-- Where the hand goes around the handle, from the head of the bolt
const HANDLES: { [string]: Vector3? } = {
	wrench = Vector3.new(0, 0.86, -0.06),
	socket_set = Vector3.new(0, 0.74, -0.56),
	ratchet = Vector3.new(0, 0.8, -0.35),
}
-- Studs of the sleeve before it fades out. A longer one hides the car.
const SLEEVE = 0.34

const WRENCH: { Piece } = {
	{
		Size = Vector3.new(0.1, 0.34, 0.1),
		Place = CFrame.new(0.13, 0.02, -0.06),
		Colour = STEEL,
		Material = METAL,
	},
	{
		Size = Vector3.new(0.09, 0.26, 0.1),
		Place = CFrame.new(-0.12, 0.06, -0.06),
		Colour = STEEL,
		Material = METAL,
	},
	{
		Size = Vector3.new(0.35, 0.16, 0.1),
		Place = CFrame.new(0, 0.24, -0.06),
		Colour = STEEL,
		Material = METAL,
	},
	{
		Size = Vector3.new(0.14, 0.4, 0.06),
		Place = CFrame.new(0, 0.48, -0.06),
		Colour = STEEL,
		Material = METAL,
	},
	{
		Size = Vector3.new(0.18, 0.48, 0.1),
		Place = CFrame.new(0, 0.86, -0.06),
		Colour = RED,
		Material = PLASTIC,
	},
}

const SOCKET_SET: { Piece } = {
	{
		Size = Vector3.new(0.3, 0.22, 0.22),
		Place = CFrame.new(0, 0, -0.13) * OUT,
		Colour = STEEL,
		Material = METAL,
		IsRound = true,
	},
	{
		Size = Vector3.new(0.3, 0.11, 0.11),
		Place = CFrame.new(0, 0, -0.4) * OUT,
		Colour = STEEL,
		Material = METAL,
		IsRound = true,
	},
	{
		Size = Vector3.new(0.2, 0.2, 0.16),
		Place = CFrame.new(0, 0, -0.56),
		Colour = BLACK,
		Material = METAL,
	},
	{
		Size = Vector3.new(1.2, 0.1, 0.1),
		Place = CFrame.new(0, 0.42, -0.56) * ALONG,
		Colour = STEEL,
		Material = METAL,
		IsRound = true,
	},
}

const RATCHET: { Piece } = {
	{
		Size = Vector3.new(0.3, 0.22, 0.22),
		Place = CFrame.new(0, 0, -0.13) * OUT,
		Colour = STEEL,
		Material = METAL,
		IsRound = true,
	},
	{
		Size = Vector3.new(0.15, 0.33, 0.33),
		Place = CFrame.new(0, 0, -0.35) * OUT,
		Colour = STEEL,
		Material = METAL,
		IsRound = true,
	},
	{
		Size = Vector3.new(0.1, 0.42, 0.09),
		Place = CFrame.new(0, 0.32, -0.35),
		Colour = STEEL,
		Material = METAL,
	},
	{
		Size = Vector3.new(0.08, 0.2, 0.2),
		Place = CFrame.new(0, 0.53, -0.35) * ALONG,
		Colour = RED,
		Material = PLASTIC,
		IsRound = true,
	},
	{
		Size = Vector3.new(0.5, 0.17, 0.17),
		Place = CFrame.new(0, 0.8, -0.35) * ALONG,
		Colour = BLACK,
		Material = PLASTIC,
		IsRound = true,
	},
}

const PIECES: { [string]: { Piece }? } = {
	wrench = WRENCH,
	socket_set = SOCKET_SET,
	ratchet = RATCHET,
}

export type HandTool = typeof(setmetatable(
	{} :: {
		ToolId: string,
		Colour: Color3, -- of the sleeve
		Model: Model,
		Hand: GlovedHand.GlovedHand,
		-- Of the model and of the middle of its handle, from the head of a bolt
		Pivot: CFrame,
		Handle: CFrame,
	},
	Module
))

local function buildPlain(toolId: string): Model
	local model = Instance.new("Model")
	local pieces: { Piece } = PIECES[toolId] or {}
	for _, piece in pieces do
		local part = Instance.new("Part")
		part.Size = piece.Size
		part.CFrame = piece.Place
		part.Color = piece.Colour
		part.Material = piece.Material
		if piece.IsRound then
			part.Shape = Enum.PartType.Cylinder
		end
		part.Parent = model
	end
	model.WorldPivot = CFrame.identity
	return model
end

local function modelOf(toolId: string): Model
	return Models:Get(toolId, function()
		return buildPlain(toolId)
	end)
end

-- Where a tool touches the bolt's head, from its model's pivot. Roblox turns a finished
-- mesh half around, so only its attachment Mount can say it.
local function zeroOf(model: Model): CFrame
	local mount = model:FindFirstChild("Mount", true)
	if mount and mount:IsA("Attachment") then
		return model:GetPivot():ToObjectSpace((mount.Parent :: BasePart).CFrame * mount.CFrame)
	end
	return CFrame.identity
end

--[[
	Loads what the finished tools look like, and waits until it is there. Without that the
	hand on the first bolt turns with nothing in it for a moment.
]]
function Module.load()
	local models: { Instance } = {}
	for toolId in PIECES do
		table.insert(models, modelOf(toolId))
	end
	ContentProvider:PreloadAsync(models)
end

--[[
	Makes a tool, with a hand on it whose sleeve has this colour.
]]
function Module.new(toolId: string, colour: Color3): HandTool
	local model = modelOf(toolId)
	model.Name = "Tool in hand"
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
		end
	end
	model.Parent = workspace
	local lean = LEAN[toolId] or CFrame.identity
	local hand = GlovedHand.new({ Colour = colour, Sleeve = SLEEVE, Pose = "Round" })
	hand:Show(true)
	return setmetatable({
		ToolId = toolId,
		Colour = colour,
		Model = model,
		Hand = hand,
		Pivot = lean * zeroOf(model):Inverse(),
		Handle = lean * CFrame.new(HANDLES[toolId] or Vector3.zero),
	}, Module)
end

--[[
	Puts the tool on a bolt whose head looks turned this far, from 0 to 8. The
	handle starts at the top and goes round like the ring's segments. arm is the way
	from the hand on it to the elbow, and the thumb is on the side of the bolt.
]]
function Module.Place(self: HandTool, point: Attachment, level: number, arm: Vector3)
	local turned = CFrame.Angles(0, 0, level / Bolting.StepsPerBolt * 2 * math.pi)
	local bolt = point.WorldCFrame * turned
	self.Model:PivotTo(bolt * self.Pivot)
	local handle = bolt * self.Handle
	local fist = CFrame.new(handle.Position) * GlovedHand.turnOf(-handle.UpVector, arm)
	self.Hand:Place(fist, fist * self.Hand.Wrist + arm)
end

function Module.Destroy(self: HandTool)
	self.Model:Destroy()
	self.Hand:Destroy()
end

return Module
