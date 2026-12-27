--!strict

const TweenService = game:GetService("TweenService")

const HandPlaces = require("../HandPlaces")

--[[
	The two arms of one player that hold one thing. Roblox bends each arm by an
	IKControl, so it needs no animation, and it follows the thing by itself.
]]
local Module = {}
Module.__index = Module

const SIDES: { HandPlaces.Side } = { "Left", "Right" }
-- What an arm is made of, after its side
const PIECES = { "UpperArm", "LowerArm", "Hand" }
-- How long the hands take to the thing
const REACHING = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

export type Arms = typeof(setmetatable(
	{} :: {
		Character: Model,
		-- What keeps the thing at the body. The server makes it, and here is where it
		-- held the thing.
		Weld: Weld,
		Held: CFrame,
		-- The box around the thing, along the axes of the body
		Middle: Vector3,
		Half: Vector3,
		Pieces: { BasePart },
		Made: { Instance },
	},
	Module
))

local function armsOf(character: Model): { BasePart }?
	local pieces: { BasePart } = {}
	for _, side in SIDES do
		for _, name in PIECES do
			local piece = character:FindFirstChild(side .. name)
			if not (piece and piece:IsA("BasePart")) then
				return nil
			end
			table.insert(pieces, piece)
		end
	end
	return pieces
end

--[[
	Puts both hands of a character on the thing they carry. Gives nil while a piece
	of either isn't there yet, and for a body that has no elbows.
]]
function Module.new(character: Model, thing: Model): Arms?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = thing.PrimaryPart
	local weld = if root then root:FindFirstChild("Held") else nil
	local pieces = armsOf(character)
	if humanoid == nil or root == nil or pieces == nil then
		return nil
	end
	-- A thing on the car has a weld of this name too.
	if not (weld and weld:IsA("Weld")) or weld.Part0 == nil or weld.Part0 ~= humanoid.RootPart then
		return nil
	end

	-- The weld can come to a device before the thing has gone to its place. So this is
	-- the body from where the thing is, and not where the body is.
	local body = root.CFrame * weld.C1 * weld.C0:Inverse()
	local made: { Instance } = {}
	for number, side: HandPlaces.Side in SIDES do
		-- The pieces lie in the order of PIECES, first the left ones.
		local last = number * #PIECES
		local upperArm, hand = pieces[last - #PIECES + 1], pieces[last]
		local point = Instance.new("Attachment")
		point.Name = `{side}HandPlace`
		point.CFrame = root.CFrame:ToObjectSpace(HandPlaces.find(thing, body, hand.Size, side))
		point.Parent = root
		local control = Instance.new("IKControl")
		control.Name = `{side}ArmHolds`
		control.Type = Enum.IKControlType.Transform
		control.ChainRoot = upperArm
		control.EndEffector = hand
		control.Target = point
		-- Or the hands trail behind the thing of somebody who runs
		control.SmoothTime = 0
		control.Weight = 0
		control.Parent = humanoid
		TweenService:Create(control, REACHING, { Weight = 1 }):Play()
		table.insert(made, point)
		table.insert(made, control)
	end
	local middle, half = HandPlaces.boxOf(thing, body)
	return setmetatable({
		Character = character,
		Weld = weld,
		Held = weld.C0,
		Middle = middle,
		Half = half,
		Pieces = pieces,
		Made = made,
	}, Module)
end

--[[
	Whether these arms still hold this thing for this body. A thing that changed its
	look has a new weld, and a body that came back has new arms.
]]
function Module.Holds(self: Arms, character: Model, thing: Model): boolean
	return self.Character == character
		and self.Pieces[1].Parent == character
		and self.Weld:IsDescendantOf(thing)
end

function Module.Destroy(self: Arms)
	for _, piece in self.Made do
		piece:Destroy()
	end
	table.clear(self.Made)
end

return Module
