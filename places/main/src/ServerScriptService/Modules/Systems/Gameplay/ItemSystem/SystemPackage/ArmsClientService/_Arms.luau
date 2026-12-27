--!strict

const TweenService = game:GetService("TweenService")

const BodyArms = require("../BodyArms")
const HandPlaces = require("../HandPlaces")
const ItemSharedService = require("../ItemSharedService")

--[[
	The two arms of one player's body that hold one thing. The thing comes as near as the
	arms need it, on this device only.
]]
local Module = {}
Module.__index = Module

-- The hand of a body has its fingers at -Y and its thumb at -Z, and HandPlaces has them
-- at -Z and +Y.
const TO_HAND = CFrame.Angles(math.pi / 2, 0, 0)

export type Arms = typeof(setmetatable(
	{} :: {
		Character: Model,
		Pieces: { BasePart },
		Thing: Model,
		-- What keeps the thing at the body. The server makes it, and Held is where the
		-- server holds the thing.
		Weld: Weld,
		Held: CFrame,
		Mass: number, -- of the thing, in kg
		-- How far the thing goes from there for both hands to reach it
		Near: Vector3,
		Made: { Instance },
	},
	Module
))

-- The body from where the thing is, with the thing where the server holds it. The weld can
-- come to a device before the thing has gone to its place, and the thing moves from there
-- on this device. So this isn't always where the body is.
local function bodyFrom(root: BasePart, weld: Weld, held: CFrame): CFrame
	return root.CFrame * weld.C1 * held:Inverse()
end

-- Where the middle of a hand goes that is this big. Many bodies have a plain block for
-- it, so it takes a thing from the near side like a fist, with the thumb inwards.
local function handOn(place: HandPlaces.Place, side: HandPlaces.Side, size: Vector3): CFrame
	local out = if side == "Right" then 1 else -1
	if place.On == "Bar" or place.On == "Front" then
		local back = if place.On == "Front" then size.Y / 2 else 0
		local fist = CFrame.Angles(0, 0, out * math.pi / 2) * TO_HAND
		return CFrame.new(place.Point - place.Into * back) * fist
	end
	local fingers = if place.On == "Beside" then Vector3.yAxis else -Vector3.zAxis
	return HandPlaces.lay(place, side, fingers) * CFrame.new(out * size.X / 2, 0, 0) * TO_HAND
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
	local arms = BodyArms.find(character)
	if humanoid == nil or body == nil or root == nil or arms == nil then
		return nil
	end
	-- A thing on the car has a weld of this name too.
	if not (weld and weld:IsA("Weld")) or weld.Part0 ~= body then
		return nil
	end

	local fromThing = bodyFrom(root, weld, weld.C0)
	local room = HandPlaces.roomBefore(thing, fromThing)
	local near = Vector3.zero
	local made: { Instance } = {}
	local pieces: { BasePart } = {}
	for _, arm in arms do
		table.insert(pieces, arm.Upper)
		table.insert(pieces, arm.Lower)
		table.insert(pieces, arm.Hand)
		local place = HandPlaces.find(thing, fromThing, arm.Side, false)
		if place == nil then
			continue
		end
		local hand = handOn(place, arm.Side, arm.Hand.Size)
		-- A body without joints reaches wherever the thing is.
		local shoulder, length = BodyArms.measure(character, body, arm)
		if shoulder then
			local reach = { Hand = hand.Position, Shoulder = shoulder, Length = length }
			near = near:Max(HandPlaces.comeCloser(reach, room))
		end
		local point = Instance.new("Attachment")
		point.Name = `{arm.Side}HandPlace`
		point.CFrame = root.CFrame:ToObjectSpace(fromThing * hand)
		point.Parent = root
		table.insert(made, point)
		table.insert(made, BodyArms.bend(humanoid, arm, point, Enum.IKControlType.Transform))
	end
	local partType = thing:GetAttribute("PartType")
	return setmetatable({
		Character = character,
		Pieces = pieces,
		Thing = thing,
		Weld = weld,
		Held = weld.C0,
		Mass = if typeof(partType) == "string" then ItemSharedService:MassOf(partType) else 0,
		Near = near,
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
	The body as the thing sees it where the server holds it, however far it has moved
	from there on this device.
]]
function Module.BodyFrom(self: Arms): CFrame
	return bodyFrom(self.Thing.PrimaryPart :: BasePart, self.Weld, self.Held)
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
	local near = CFrame.new(self.Near) * self.Held
	TweenService:Create(self.Weld, BodyArms.Reaching, { C0 = near }):Play()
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
