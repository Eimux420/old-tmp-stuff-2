--!strict

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")

--[[
	The tool on a bolt that is being turned, made of a few plain parts. Its
	handle goes round with the bolt, once for all 8 steps, so it shows how far
	the bolt is even where a finger covers the ring.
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
-- A wrench's handle leans away from the part, so the hand has room.
const LEAN = CFrame.Angles(math.rad(-8), 0, 0)

const WRENCH: { Piece } = {
	{
		Size = Vector3.new(0.1, 0.34, 0.1),
		Place = LEAN * CFrame.new(0.13, 0.02, -0.06),
		Colour = STEEL,
		Material = METAL,
	},
	{
		Size = Vector3.new(0.09, 0.26, 0.1),
		Place = LEAN * CFrame.new(-0.12, 0.06, -0.06),
		Colour = STEEL,
		Material = METAL,
	},
	{
		Size = Vector3.new(0.35, 0.16, 0.1),
		Place = LEAN * CFrame.new(0, 0.24, -0.06),
		Colour = STEEL,
		Material = METAL,
	},
	{
		Size = Vector3.new(0.14, 0.4, 0.06),
		Place = LEAN * CFrame.new(0, 0.48, -0.06),
		Colour = STEEL,
		Material = METAL,
	},
	{
		Size = Vector3.new(0.18, 0.48, 0.1),
		Place = LEAN * CFrame.new(0, 0.86, -0.06),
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
		Model: Model,
	},
	Module
))

function Module.new(toolId: string): HandTool
	local model = Instance.new("Model")
	model.Name = "Tool in hand"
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
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Parent = model
	end
	model.WorldPivot = CFrame.identity
	model.Parent = workspace
	return setmetatable({ ToolId = toolId, Model = model }, Module)
end

--[[
	Puts the tool on a bolt whose head looks turned this far, from 0 to 8. The
	handle starts at the top and goes round like the ring's segments.
]]
function Module.Place(self: HandTool, point: Attachment, level: number)
	local turned = CFrame.Angles(0, 0, level / Bolting.StepsPerBolt * 2 * math.pi)
	self.Model:PivotTo(point.WorldCFrame * turned)
end

function Module.Destroy(self: HandTool)
	self.Model:Destroy()
end

return Module
