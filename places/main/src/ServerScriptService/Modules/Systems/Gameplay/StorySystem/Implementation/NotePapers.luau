--!strict

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const NoteCatalog = require("../SystemPackage/NoteCatalog")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

type Note = NoteCatalog.Note

--[[
	The paper with Halvor's words, on a wall of a farm or on the job board. Each
	farm has one, and it moves when the next note comes.
]]
local Module = {}

const SIZE = Vector3.new(2.4, 2.8, 0.1)
const PAPER = Color3.fromRGB(240, 232, 208)
const INK = Color3.fromRGB(38, 44, 72)
const PIXELS = 60
const REACH = 9
-- Beside the house door and on the job board another button is what most people
-- mean. So the paper is no farther in reach than that, and counts as this many studs
-- farther away. Whoever looks right at it still reads it.
const BESIDE_OTHERS = 6
const USE = "note-"
-- How high above the barn's floor the way to the back wall is free, over the car
const CLEAR = 8
const EYES = 6
-- To the right of the car, which would hide the paper from the doorway
const BESIDE_CAR = 9
const DOOR_FRAME = 0.9
const LONGEST_BARN = 100
const BOARD_EDGE = 0.3

const papers: { [string]: Part? } = {}
-- Where the notes of a farm hang on its own walls
const walls: { [string]: { House: CFrame?, Barn: CFrame? }? } = {}

-- The leaves of a building's door. While they are shut, their front is the
-- building's.
local function findLeaves(building: Model): { BasePart }
	local leaves: { BasePart } = {}
	for _, piece in building:GetChildren() do
		if piece.Name == "DoorLeaf" and piece:IsA("BasePart") then
			table.insert(leaves, piece)
		end
	end
	return leaves
end

-- Outside, beside the handle of the door, because the leaf swings to its hinge
local function besideHouseDoor(farmId: string): CFrame?
	local house = FarmServerService:Find(farmId, "House")
	local leaf = if house then findLeaves(house)[1] else nil
	return leaf and leaf.CFrame * CFrame.new(leaf.Size.X / 2 + SIZE.X / 2 + DOOR_FRAME, 0.6, -0.5)
end

-- Inside on the back wall, beside the car, where somebody looks who opens the doors
local function onBarnWall(farmId: string): CFrame?
	local barn = FarmServerService:Find(farmId, "Barn")
	if barn == nil then
		return nil
	end
	local leaves = findLeaves(barn)
	if #leaves == 0 then
		return nil
	end
	local middle = Vector3.zero
	for _, leaf in leaves do
		middle += leaf.Position / #leaves
	end
	local floor = middle - leaves[1].Size.Y / 2 * Vector3.yAxis
	local into = -leaves[1].CFrame.LookVector
	local start = floor + CLEAR * Vector3.yAxis + BESIDE_CAR * into:Cross(Vector3.yAxis) + into
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { barn }
	local hit = workspace:Raycast(start, into * LONGEST_BARN, params)
	if hit == nil then
		return nil
	end
	local place = hit.Position + (EYES - CLEAR) * Vector3.yAxis - into * SIZE.Z
	return CFrame.lookAlong(place, -into)
end

-- Every farm has its own place on the board, from one end to the other. In the middle
-- is the button that gives out the letters.
local function onJobBoard(farmId: string): CFrame?
	local board = workspace:FindFirstChild("JobBoard", true)
	local cork = if board and board:IsA("Model") then board.PrimaryPart else nil
	local farm = FarmServerService:GetFarm(farmId)
	if cork == nil or farm == nil then
		return nil
	end
	local number = 1
	for index, plot in MapCatalog.Plots do
		if plot.Id == farm.PlotId then
			number = index
		end
	end
	local room = cork.Size.X - SIZE.X - 2 * BOARD_EDGE
	local across = room * ((number - 1) / math.max(#MapCatalog.Plots - 1, 1) - 0.5)
	return cork.CFrame * CFrame.new(across, 0.2, -0.45)
end

const PLACES: { [NoteCatalog.Place]: (farmId: string) -> CFrame? } = {
	HouseDoor = function(farmId: string): CFrame?
		local wall = walls[farmId]
		return wall and wall.House
	end,
	BarnWall = function(farmId: string): CFrame?
		local wall = walls[farmId]
		return wall and wall.Barn
	end,
	JobBoard = onJobBoard,
}

local function write(paper: Part, note: Note)
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = PIXELS
	surface.LightInfluence = 0.6
	surface.MaxDistance = 80
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.86, 0.86)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.IndieFlower
	label.TextColor3 = INK
	label.TextScaled = true
	label.TextWrapped = true
	label.Text = `{table.concat(note.Lines, " ")}\nHalvor`
	label.Parent = surface
	surface.Parent = paper
end

--[[
	Measures the walls of a farm that was just built. Its doors are still shut then,
	and later they may stand open.
]]
function Module.measure(farmId: string)
	walls[farmId] = { House = besideHouseDoor(farmId), Barn = onBarnWall(farmId) }
end

function Module.forget(farmId: string)
	Module.take(farmId)
	walls[farmId] = nil
end

function Module.take(farmId: string)
	local paper = papers[farmId]
	if paper then
		papers[farmId] = nil
		UseServerService:Remove(USE .. farmId)
		paper:Destroy()
	end
end

--[[
	Hangs up a farm's note, and takes the one before away. onRead hears who reads
	it. Answers whether it hangs: the village with its job board can come later than
	the farm.
]]
function Module.hang(farmId: string, note: Note, onRead: (player: Player) -> ()): boolean
	Module.take(farmId)
	local place = PLACES[note.Place](farmId)
	if place == nil then
		return false
	end
	local paper = Shapes.box(workspace, "HalvorsNote", SIZE, place, PAPER)
	paper.CanCollide = false
	write(paper, note)
	papers[farmId] = paper
	local isAlone = note.Place == "BarnWall"
	UseServerService:Add({
		Id = USE .. farmId,
		At = paper,
		Text = "Read",
		Reach = if isAlone then REACH else nil,
		Weight = if isAlone then nil else BESIDE_OTHERS,
		WithFullHands = true,
		FarmId = farmId,
		OnUse = onRead,
	})
	return true
end

return Module
