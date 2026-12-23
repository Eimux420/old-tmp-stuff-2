--!strict

const TweenService = game:GetService("TweenService")

const FarmServerService = require("../../SystemPackage/FarmServerService")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const buildHouse = require("../buildHouse")

type Leaf = buildHouse.Door

export type Door = {
	FarmId: string,
	-- "House" or "Barn"
	Name: string,
	-- One leaf, or two that open together
	Leaves: { Leaf },
	Colour: Color3,
	-- How far away the button shows, in studs
	Reach: number,
}

const SWING_SECONDS = 0.8
const BUTTON_HEIGHT = 4
const TRIM = Color3.fromRGB(238, 236, 228)
const IRON = Color3.fromRGB(44, 44, 48)

type Hung = { Model: Model, Closed: CFrame, Turn: number }

-- A leaf reaches from its hinge to the middle of the doorway, and its pivot is
-- the hinge.
local function hang(parent: Instance, place: CFrame, door: Door, leaf: Leaf): Hung
	local toMiddle = if leaf.Hinge.X < 0 then 1 else -1
	local closed = place * leaf.Hinge
	local size = leaf.Size
	local model = Instance.new("Model")
	model.Name = "Leaf"
	local middle = closed * CFrame.new(toMiddle * size.X / 2, size.Y / 2, 0)
	Shapes.box(model, "Planks", size, middle, door.Colour, Enum.Material.WoodPlanks)
	for _, up in { -1, 1 } do
		local board = Vector3.new(size.X - 0.3, 0.6, size.Z + 0.12)
		local height = up * (size.Y / 2 - 1)
		Shapes.box(
			model,
			"Board",
			board,
			middle * CFrame.new(0, height, 0),
			TRIM,
			Enum.Material.Wood
		)
	end
	local handle = Vector3.new(0.25, 0.9, size.Z + 0.5)
	local at = CFrame.new(toMiddle * (size.X / 2 - 0.6), 3.6 - size.Y / 2, 0)
	Shapes.box(model, "Handle", handle, middle * at, IRON, Enum.Material.Metal)
	model.WorldPivot = closed
	model.Parent = parent
	return { Model = model, Closed = closed, Turn = toMiddle * leaf.Turn }
end

local function setSolid(leaves: { Hung }, isSolid: boolean)
	for _, leaf in leaves do
		for _, part in leaf.Model:GetChildren() do
			if part:IsA("BasePart") then
				part.CanCollide = isSolid
			end
		end
	end
end

-- The leaves are not solid while they move, so they push nobody and no car.
local function swingAsync(leaves: { Hung }, isOpening: boolean)
	setSolid(leaves, false)
	local passed = 0
	while passed < SWING_SECONDS do
		passed = math.min(passed + task.wait(), SWING_SECONDS)
		local share = TweenService:GetValue(
			passed / SWING_SECONDS,
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.InOut
		)
		local open = if isOpening then share else 1 - share
		for _, leaf in leaves do
			leaf.Model:PivotTo(leaf.Closed * CFrame.Angles(0, open * leaf.Turn, 0))
		end
	end
	setSolid(leaves, true)
end

--[[
	Hangs a door into a building at place, and gives it a button. It opens
	outwards. The doors of the game's own door system take its place.
]]
local function addDoor(building: Model, place: CFrame, door: Door)
	local root = building.PrimaryPart
	assert(root, "a door needs a building with a floor")
	local leaves: { Hung } = {}
	for _, leaf in door.Leaves do
		table.insert(leaves, hang(building, place, door, leaf))
	end

	local button = Instance.new("Attachment")
	button.Name = "DoorButton"
	button.Parent = root
	button.WorldPosition =
		place:PointToWorldSpace(Vector3.new(0, BUTTON_HEIGHT, door.Leaves[1].Hinge.Z))

	local isOpen, isMoving = false, false
	local id = `{door.FarmId}:{door.Name}`
	UseServerService:Add({
		Id = id,
		At = button,
		Text = "Open",
		Reach = door.Reach,
		WithFullHands = true,
		FarmId = door.FarmId,
		OnUse = function()
			if isMoving then
				return
			end
			isMoving = true
			isOpen = not isOpen
			UseServerService:SetText(id, if isOpen then "Close" else "Open")
			FarmServerService.DoorMoved:Fire(door.FarmId, door.Name, isOpen)
			task.spawn(function()
				swingAsync(leaves, isOpen)
				isMoving = false
			end)
		end,
	})
end

return addDoor
