--!strict

const TweenService = game:GetService("TweenService")

const HandPlaces = require("../HandPlaces")
const ItemSharedService = require("../ItemSharedService")

--[[
	The two arms of one player that hold one thing. Roblox bends each arm by an
	IKControl, so it needs no animation, and it follows the thing by itself. The thing
	comes as near as the arms need it, on this device only.
]]
local Module = {}
Module.__index = Module

const SIDES: { HandPlaces.Side } = { "Left", "Right" }
-- What an arm is made of, after its side
const PIECES = { "UpperArm", "LowerArm", "Hand" }
-- How long the hands take to the thing
const REACHING = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
-- How near the middle of the body a thing may come. The belly ends a little before.
const BELLY = 0.65

export type Arms = typeof(setmetatable(
	{} :: {
		Character: Model,
		-- What keeps the thing at the body. The server makes it, and Held is where the
		-- server holds the thing.
		Weld: Weld,
		Held: CFrame,
		Mass: number, -- of the thing, in kg
		-- The box around the thing there, along the axes of the body
		Middle: Vector3,
		Half: Vector3,
		Reaches: { HandPlaces.Reach },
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

local function jointIn(piece: Instance?, name: string): Attachment?
	local joint = if piece then piece:FindFirstChild(name) else nil
	return if joint and joint:IsA("Attachment") then joint else nil
end

-- The shoulder and the length of an arm, from the joints that every Roblox body has. A
-- body without them reaches wherever the thing is.
local function reachOf(
	character: Model,
	body: BasePart,
	arm: { BasePart },
	side: HandPlaces.Side,
	place: Vector3
): HandPlaces.Reach?
	local socket = jointIn(character:FindFirstChild("UpperTorso"), `{side}ShoulderRigAttachment`)
	local shoulder = jointIn(arm[1], `{side}ShoulderRigAttachment`)
	local elbow1 = jointIn(arm[1], `{side}ElbowRigAttachment`)
	local elbow2 = jointIn(arm[2], `{side}ElbowRigAttachment`)
	local wrist1 = jointIn(arm[2], `{side}WristRigAttachment`)
	local wrist2 = jointIn(arm[3], `{side}WristRigAttachment`)
	if not (socket and shoulder and elbow1 and elbow2 and wrist1 and wrist2) then
		return nil
	end
	return {
		Place = place,
		Shoulder = body.CFrame:PointToObjectSpace(socket.WorldPosition),
		Length = (shoulder.Position - elbow1.Position).Magnitude + (
			elbow2.Position - wrist1.Position
		).Magnitude + wrist2.Position.Magnitude,
	}
end

--[[
	Puts both hands of a character on the thing they carry. Gives nil while a piece
	of either isn't there yet, and for a body that has no elbows.
]]
function Module.new(character: Model, thing: Model): Arms?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local body = if humanoid then humanoid.RootPart else nil
	local root = thing.PrimaryPart
	local weld = if root then root:FindFirstChild("Held") else nil
	local pieces = armsOf(character)
	if humanoid == nil or body == nil or root == nil or pieces == nil then
		return nil
	end
	-- A thing on the car has a weld of this name too.
	if not (weld and weld:IsA("Weld")) or weld.Part0 ~= body then
		return nil
	end

	-- The weld can come to a device before the thing has gone to its place. So this is
	-- the body from where the thing is, and not where the body is.
	local fromThing = root.CFrame * weld.C1 * weld.C0:Inverse()
	local middle, half = HandPlaces.boxOf(thing, fromThing)
	local reaches: { HandPlaces.Reach } = {}
	local made: { Instance } = {}
	for number, side: HandPlaces.Side in SIDES do
		-- The pieces lie in the order of PIECES, first the left ones.
		local arm = table.move(pieces, (number - 1) * #PIECES + 1, number * #PIECES, 1, {})
		local place = HandPlaces.find(thing, fromThing, arm[3].Size, side)
		local reach = reachOf(character, body, arm, side, place.Position)
		if reach then
			table.insert(reaches, reach)
		end
		local point = Instance.new("Attachment")
		point.Name = `{side}HandPlace`
		point.CFrame = root.CFrame:ToObjectSpace(fromThing * place)
		point.Parent = root
		local control = Instance.new("IKControl")
		control.Name = `{side}ArmHolds`
		control.Type = Enum.IKControlType.Transform
		control.ChainRoot = arm[1]
		control.EndEffector = arm[3]
		control.Target = point
		-- Or the hands trail behind the thing of somebody who runs
		control.SmoothTime = 0
		control.Weight = 0
		control.Parent = humanoid
		TweenService:Create(control, REACHING, { Weight = 1 }):Play()
		table.insert(made, point)
		table.insert(made, control)
	end
	local partType = thing:GetAttribute("PartType")
	return setmetatable({
		Character = character,
		Weld = weld,
		Held = weld.C0,
		Mass = if typeof(partType) == "string" then ItemSharedService:MassOf(partType) else 0,
		Middle = middle,
		Half = half,
		Reaches = reaches,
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

--[[
	Where the thing goes from where the server holds it, for both hands to reach it when
	it should be raised this much.
]]
function Module.WayTo(self: Arms, raised: number): Vector3
	local room = -BELLY - (self.Middle.Z + self.Half.Z)
	local way = Vector3.new(0, raised, 0)
	for _, reach in self.Reaches do
		way = way:Max(HandPlaces.comeCloser(reach, raised, room))
	end
	return way
end

--[[
	Moves the thing this way from where the server holds it, and turns it so many radians
	to the left around the body. The hands go with it.
]]
function Module.Move(self: Arms, way: Vector3, turned: number?)
	self.Weld.C0 = CFrame.Angles(0, turned or 0, 0) * CFrame.new(way) * self.Held
end

--[[
	Brings the thing where both hands reach it, while the arms go to it.
]]
function Module.BringNear(self: Arms)
	local near = CFrame.new(self:WayTo(0)) * self.Held
	TweenService:Create(self.Weld, REACHING, { C0 = near }):Play()
end

--[[
	Lets go. The thing is where the server holds it again, if it still does.
]]
function Module.Destroy(self: Arms)
	for _, piece in self.Made do
		piece:Destroy()
	end
	table.clear(self.Made)
	self:Move(Vector3.zero)
end

return Module
