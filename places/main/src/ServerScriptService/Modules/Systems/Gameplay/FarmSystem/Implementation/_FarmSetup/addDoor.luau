--!strict

const DoorServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorServerService"
)
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const buildHouse = require("../buildHouse")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")

type Leaf = buildHouse.Leaf

export type Door = {
	FarmId: string,
	-- "House" or "Barn"
	Name: string,
	-- One leaf, or two that open together
	Leaves: { Leaf },
	Colour: Color3,
	-- Seconds until it shuts by itself, or nil for as long as other doors take
	ShutAfter: number?,
}

-- A leaf reaches from its hinge to the middle of the doorway.
local function build(parent: Instance, place: CFrame, door: Door, leaf: Leaf): Part
	local toMiddle = if leaf.Foot.X < 0 then 1 else -1
	local half = leaf.Size.X / 2
	local middle = place * CFrame.new(leaf.Foot + Vector3.new(toMiddle * half, leaf.Size.Y / 2, 0))
	local part =
		Shapes.box(parent, "DoorLeaf", leaf.Size, middle, door.Colour, Enum.Material.WoodPlanks)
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

--[[
	Hangs a door into a building of a farm. Its id is the farm's and its name,
	such as "4ldqpds:Barn".
]]
local function addDoor(building: Model, place: CFrame, door: Door)
	local leaves: { BasePart } = {}
	for _, leaf in door.Leaves do
		table.insert(leaves, build(building, place, door, leaf))
	end
	DoorServerService:Add({
		Id = `{door.FarmId}:{door.Name}`,
		Leaves = leaves,
		FarmId = door.FarmId,
		ShutAfter = door.ShutAfter,
	})
end

return addDoor
