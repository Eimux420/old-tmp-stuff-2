--!strict

--[[
	A player's body made of blocks, for specs of what its arms do. It has the pieces and
	the joints that every Roblox body has in its arms, and nothing else of it.
]]
local BlockBody = {}

-- From the shoulder to the middle of the hand, in studs
BlockBody.ArmLength = 1.6

local function newPart(parent: Instance, name: string, at: CFrame): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = Vector3.one
	part.CFrame = at
	part.Parent = parent
	return part
end

local function addJoint(piece: Instance, name: string, at: Vector3)
	local joint = Instance.new("Attachment")
	joint.Name = name
	joint.Position = at
	joint.Parent = piece
end

-- A body whose root is here. It isn't in the world yet.
function BlockBody.new(at: CFrame): Model
	local body = Instance.new("Model")
	body.PrimaryPart = newPart(body, "HumanoidRootPart", at)
	local torso = newPart(body, "UpperTorso", at)
	for _, side in { "Left", "Right" } do
		local out = if side == "Right" then 1 else -1
		addJoint(torso, `{side}ShoulderRigAttachment`, Vector3.new(out, 0.6, 0))
		local upper = newPart(body, `{side}UpperArm`, at)
		addJoint(upper, `{side}ShoulderRigAttachment`, Vector3.new(0, 0.4, 0))
		addJoint(upper, `{side}ElbowRigAttachment`, Vector3.new(0, -0.35, 0))
		local lower = newPart(body, `{side}LowerArm`, at)
		addJoint(lower, `{side}ElbowRigAttachment`, Vector3.new(0, 0.25, 0))
		addJoint(lower, `{side}WristRigAttachment`, Vector3.new(0, -0.5, 0))
		local hand = newPart(body, `{side}Hand`, at)
		addJoint(hand, `{side}WristRigAttachment`, Vector3.new(0, 0.1, 0))
	end
	Instance.new("Humanoid").Parent = body
	return body
end

return BlockBody
