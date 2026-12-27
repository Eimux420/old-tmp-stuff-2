--!strict

const TweenService = game:GetService("TweenService")

const HandPlaces = require("./HandPlaces")

--[[
	The two arms of a Roblox body. Roblox bends an arm by an IKControl, so it needs no
	animation, and the hand follows its place by itself.
]]
local Module = {}

const SIDES: { HandPlaces.Side } = { "Left", "Right" }

-- How long the hands take to their places
Module.Reaching = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

export type Arm = {
	Side: HandPlaces.Side,
	Upper: BasePart,
	Lower: BasePart,
	Hand: BasePart,
}

local function pieceOf(character: Model, name: string): BasePart?
	local piece = character:FindFirstChild(name)
	return if piece and piece:IsA("BasePart") then piece else nil
end

local function jointIn(piece: BasePart?, name: string): Attachment?
	local joint = if piece then piece:FindFirstChild(name) else nil
	return if joint and joint:IsA("Attachment") then joint else nil
end

--[[
	The left arm and the right one. Gives nil while a piece of either isn't there yet,
	and for a body that has no elbows.
]]
function Module.find(character: Model): { Arm }?
	local arms: { Arm } = {}
	for _, side: HandPlaces.Side in SIDES do
		local upper = pieceOf(character, `{side}UpperArm`)
		local lower = pieceOf(character, `{side}LowerArm`)
		local hand = pieceOf(character, `{side}Hand`)
		if not (upper and lower and hand) then
			return nil
		end
		table.insert(arms, { Side = side, Upper = upper, Lower = lower, Hand = hand })
	end
	return arms
end

--[[
	The shoulder of an arm, from the body's root, and how long the arm is up to the middle
	of the hand. Both come from the joints that every Roblox body has. Gives nil for a body
	without them.
]]
function Module.measure(character: Model, root: BasePart, arm: Arm): (Vector3?, number)
	local side = arm.Side
	local socket = jointIn(pieceOf(character, "UpperTorso"), `{side}ShoulderRigAttachment`)
	local shoulder = jointIn(arm.Upper, `{side}ShoulderRigAttachment`)
	local elbow1 = jointIn(arm.Upper, `{side}ElbowRigAttachment`)
	local elbow2 = jointIn(arm.Lower, `{side}ElbowRigAttachment`)
	local wrist1 = jointIn(arm.Lower, `{side}WristRigAttachment`)
	local wrist2 = jointIn(arm.Hand, `{side}WristRigAttachment`)
	if not (socket and shoulder and elbow1 and elbow2 and wrist1 and wrist2) then
		return nil, 0
	end
	local upper = (shoulder.Position - elbow1.Position).Magnitude
	local lower = (elbow2.Position - wrist1.Position).Magnitude
	return root.CFrame:PointToObjectSpace(socket.WorldPosition),
		upper + lower + wrist2.Position.Magnitude
end

--[[
	Bends an arm until its hand is at this place, and turns the hand like the place too if
	the kind is Transform. elbow is what the elbow points at, and without one Roblox finds
	a way itself. The arm hangs down again once the IKControl is destroyed.
]]
function Module.bend(
	humanoid: Humanoid,
	arm: Arm,
	to: Attachment,
	kind: Enum.IKControlType,
	elbow: Attachment?
): IKControl
	local control = Instance.new("IKControl")
	control.Name = `{arm.Side}ArmHolds`
	control.Type = kind
	control.ChainRoot = arm.Upper
	control.EndEffector = arm.Hand
	control.Target = to
	if elbow then
		control.Pole = elbow
	end
	-- Or the hands trail behind the thing of somebody who runs
	control.SmoothTime = 0
	control.Weight = 0
	control.Parent = humanoid
	TweenService:Create(control, Module.Reaching, { Weight = 1 }):Play()
	return control
end

return Module
