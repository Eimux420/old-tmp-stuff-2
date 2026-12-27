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
		Thing: Model,
		-- The piece of the thing that the hands follow
		Root: BasePart,
		Pieces: { BasePart },
		Made: { Instance },
	},
	Module
))

--[[
	Puts both hands of a character on the thing they carry. Gives nil while a piece
	of either isn't there yet, and for a body that has no elbows.
]]
function Module.new(character: Model, thing: Model): Arms?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local body = if humanoid then humanoid.RootPart else nil
	local root = thing.PrimaryPart
	if humanoid == nil or body == nil or root == nil then
		return nil
	end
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

	local made: { Instance } = {}
	for number, side: HandPlaces.Side in SIDES do
		-- The pieces lie in the order of PIECES, first the left ones.
		local last = number * #PIECES
		local upperArm, hand = pieces[last - #PIECES + 1], pieces[last]
		local place = HandPlaces.find(thing, body.CFrame, hand.Size, side)
		local point = Instance.new("Attachment")
		point.Name = `{side}HandPlace`
		point.CFrame = root.CFrame:ToObjectSpace(place)
		point.Parent = root
		local control = Instance.new("IKControl")
		control.Name = `{side}ArmHolds`
		control.Type = Enum.IKControlType.Transform
		control.ChainRoot = upperArm
		control.EndEffector = hand
		control.Target = point
		control.Weight = 0
		control.Parent = humanoid
		TweenService:Create(control, REACHING, { Weight = 1 }):Play()
		table.insert(made, point)
		table.insert(made, control)
	end
	return setmetatable({
		Character = character,
		Thing = thing,
		Root = root,
		Pieces = pieces,
		Made = made,
	}, Module)
end

--[[
	Whether these arms still hold this thing for this body. A thing that changed its
	look has a new root, and a body that came back has new arms.
]]
function Module.Holds(self: Arms, character: Model, thing: Model): boolean
	return self.Character == character
		and self.Thing == thing
		and self.Root == thing.PrimaryPart
		and self.Pieces[1].Parent == character
end

function Module.Destroy(self: Arms)
	for _, thing in self.Made do
		thing:Destroy()
	end
	table.clear(self.Made)
end

return Module
