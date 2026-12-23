--!strict

const Ground = require("./_Ground")
const Shapes = require("../../SystemPackage/Shapes")
const bringPlayerAsync = require("../../SystemPackage/bringPlayerAsync")

-- Where players start in the village: src/Workspace/SpawnLocation
const VILLAGE = Vector2.new(0, -2876)
const VILLAGE_BOARD = Vector2.new(24, -2874)
-- The old start, among the boards of the tests of Phase 0
const GROUNDS = CFrame.new(0, 4, 0)
const GROUNDS_BOARD = Vector3.new(30, 0, -6)
const SIZE = Vector2.new(18, 6)

--[[
	The two boards that take a player to the old test grounds and back to the
	village.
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
		"TEST GROUNDS\nthe tests of Phase 0",
		CFrame.lookAt(
			Ground.toWorld(VILLAGE_BOARD),
			start * Vector3.new(1, 0, 1) + Vector3.new(0, Ground.getHeight(VILLAGE_BOARD), 0)
		),
		"Go to the tests",
		function()
			return GROUNDS
		end
	)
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
