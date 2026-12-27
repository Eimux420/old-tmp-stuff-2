--!strict

const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const buildHouse = require("../buildHouse")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")

type Leaf = buildHouse.Leaf

-- Studs that a finished leaf grows on every side. Its wood is made a hair smaller
-- than its doorway, and one could look into the house past it.
const GROWTH = 0.035

-- Stretches a finished leaf until its wood reaches a hair into the frame all around.
local function fillDoorway(leaf: BasePart, finished: Model)
	local stretch = (leaf.Size + Vector3.new(2 * GROWTH, 2 * GROWTH, 0)) / leaf.Size
	for _, piece in finished:GetDescendants() do
		if piece:IsA("BasePart") then
			local place = leaf.CFrame:ToObjectSpace(piece.CFrame)
			-- Roblox turned the mesh, so its own x may be the door's z.
			piece.Size *= place:VectorToObjectSpace(stretch):Abs()
			-- A new CFrame would move the leaf along, because the two are welded. A
			-- new Position doesn't.
			piece.Position = leaf.CFrame * (place.Position * stretch)
		end
	end
end

--[[
	Builds one leaf of a door, shut, with its hinge and its finished model. It
	reaches from its hinge to the middle of the doorway.
]]
local function buildLeaf(parent: Instance, place: CFrame, leaf: Leaf, colour: Color3): Part
	local toMiddle = if leaf.Foot.X < 0 then 1 else -1
	local half = leaf.Size.X / 2
	local middle = place * CFrame.new(leaf.Foot + Vector3.new(toMiddle * half, leaf.Size.Y / 2, 0))
	local part = Shapes.box(parent, "DoorLeaf", leaf.Size, middle, colour, Enum.Material.WoodPlanks)
	local hinge = Instance.new("Attachment")
	hinge.Name = "Hinge"
	hinge.Position = Vector3.new(-toMiddle * half, 0, 0)
	hinge.Parent = part
	local finished = Finished.put({
		Name = leaf.Finished,
		At = place * CFrame.new(leaf.Foot),
		Parent = part,
		Blocks = { part } :: { Instance },
		On = part,
	})
	if finished then
		fillDoorway(part, finished)
	end
	return part
end

return buildLeaf
