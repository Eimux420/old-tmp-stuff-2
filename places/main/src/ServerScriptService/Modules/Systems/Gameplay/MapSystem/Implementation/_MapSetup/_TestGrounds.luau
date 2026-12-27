--!strict

const Ground = require("./_Ground")
const Shapes = require("../../SystemPackage/Shapes")
const bringPlayerAsync = require("../../SystemPackage/bringPlayerAsync")

-- Where players start in the village: src/Workspace/SpawnLocation
const VILLAGE = Vector2.new(0, -2876)
-- Beside the old start, among the boards of the tests of Phase 0
const GROUNDS_BOARD = Vector3.new(30, 0, -6)
const SIZE = Vector2.new(18, 6)

--[[
	The board that takes a player from the old test grounds back to the village.
	The way there is on the test panel: "Go to", "Old tests".
]]
local Module = {}

-- Who is on the way. A second press would pull them back later.
local isMoving: { [Player]: boolean } = {}

local function buildBoard(
	parent: Instance,
	text: string,
	place: CFrame,
	action: string,
	getGoal: () -> CFrame
)
	local board = Shapes.sign(parent, text, place, SIZE)
	-- At the height of the eyes: a prompt only shows while its place is on the
	-- screen.
	local eyes = Instance.new("Attachment")
	eyes.Position = Vector3.new(0, -SIZE.Y / 2, 0)
	eyes.Parent = board
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = action
	prompt.ObjectText = "Test grounds"
	prompt.MaxActivationDistance = 16
	prompt.RequiresLineOfSight = false
	prompt.Parent = eyes
	prompt.Triggered:Connect(function(player: Player)
		if isMoving[player] then
			return
		end
		isMoving[player] = true
		-- It fails when the player leaves meanwhile.
		pcall(bringPlayerAsync, player, getGoal())
		isMoving[player] = nil
	end)
end

function Module.build(parent: Instance)
	local boards = Shapes.folder(parent, "TestGroundBoards")
	local start = Ground.toWorld(VILLAGE, 4)
	buildBoard(
		boards,
		"FROSTVIK\nback to the village",
		CFrame.lookAt(GROUNDS_BOARD, Vector3.zero),
		"Go to the village",
		function()
			return CFrame.new(start)
		end
	)
end

return Module
