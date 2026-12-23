--!strict

const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const buildHouse = require("../buildHouse")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")

type Leaf = buildHouse.Leaf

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
	Finished.put({
		Name = leaf.Finished,
		At = place * CFrame.new(leaf.Foot),
		Parent = part,
		Blocks = { part } :: { Instance },
		On = part,
	})
	return part
end

return buildLeaf
