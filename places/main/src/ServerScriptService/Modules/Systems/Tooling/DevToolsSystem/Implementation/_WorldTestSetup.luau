--!strict

const DevToolsServerService = require("../SystemPackage/DevToolsServerService")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const WorldTest = require("./WorldTest")
const bringPlayerAsync = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/bringPlayerAsync"
)

-- The old start, among the boards of the tests of Phase 0
const TESTS = CFrame.new(0, 4, 0)
const STANDING = Vector3.new(0, 4, 0)
-- Seconds that a player gets at most to get out of a seat
const MOST_STAND_UP = 1
-- The boxes stand around the player in a square, on several floors.
const MOST_BOXES = 10000
const BOXES_A_ROW = 20
const BOXES_A_FLOOR = BOXES_A_ROW * BOXES_A_ROW
const BOX_SIZE = 3
const BOX_GAP = 9
const ABOVE = 20

--[[
	The server's side of the test panel's own buttons: it takes a developer to
	a place, and fills the world with boxes to see what a phone can take.
]]
local Module = {}

local boxes: Folder? = nil

-- Moving somebody in a seat would move the car with them.
local function standUpAsync(player: Player)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not (humanoid and humanoid.SeatPart) then
		return
	end
	humanoid.Sit = false
	local latest = os.clock() + MOST_STAND_UP
	while humanoid.SeatPart and os.clock() < latest do
		task.wait()
	end
end

local function findPlace(id: string): CFrame?
	if id == WorldTest.Tests then
		return TESTS
	elseif id == WorldTest.Village then
		local start = workspace:FindFirstChildOfClass("SpawnLocation")
		return if start then start.CFrame + STANDING else nil
	end
	for _, plot in MapSharedService:GetPlots() do
		if plot.Id == id then
			return CFrame.new(plot.Middle.X, plot.Height, plot.Middle.Y) + STANDING
		end
	end
	return nil
end

local function getFolder(): Folder
	if boxes then
		return boxes
	end
	local folder = Instance.new("Folder")
	folder.Name = "TestBoxes"
	folder.Parent = workspace
	boxes = folder
	return folder
end

local function addBoxes(middle: Vector3, count: number)
	local folder = getFolder()
	local there = #folder:GetChildren()
	local corner = middle
		+ Vector3.new(-BOXES_A_ROW / 2 * BOX_GAP, ABOVE, -BOXES_A_ROW / 2 * BOX_GAP)
	for index = there, math.min(there + count, MOST_BOXES) - 1 do
		local onFloor = index % BOXES_A_FLOOR
		local box = Instance.new("Part")
		box.Name = "TestBox"
		box.Anchored = true
		box.Size = Vector3.one * BOX_SIZE
		box.Color = Color3.fromHSV(index % 97 / 97, 0.5, 0.9)
		box.Position = corner
			+ Vector3.new(
				onFloor % BOXES_A_ROW * BOX_GAP,
				index // BOXES_A_FLOOR * BOX_GAP,
				onFloor // BOXES_A_ROW * BOX_GAP
			)
		box.Parent = folder
	end
end

local function onBoxes(player: Player, args: string?)
	local count = tonumber(args)
	if count == 0 then
		if boxes then
			boxes:Destroy()
			boxes = nil
		end
		return
	end
	local character = player.Character
	if character and count and count == WorldTest.Boxes then
		addBoxes(character:GetPivot().Position, count)
	end
end

function Module:Init()
	DevToolsServerService:On(WorldTest.GoCommand, function(player: Player, args: string?)
		local place = findPlace(args or "")
		if place then
			standUpAsync(player)
			bringPlayerAsync(player, place)
		end
	end)
	DevToolsServerService:On(WorldTest.BoxCommand, onBoxes)
end

return Module
