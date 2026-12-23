--!strict

const CollectionService = game:GetService("CollectionService")

const DoorLeaf = require("./DoorLeaf")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

const FRAMES_A_SECOND = 60

--[[
	Lets the doors swing on this player's device. The server has turned a leaf at
	once. The copy here goes back to where it was, and swings.
]]
local Module = {}

-- Tells that a leaf begins to open (true) or to shut (false) here.
Module.Moved = Signal.new() :: Signal.Signal<BasePart, boolean>

type Swing = {
	-- Where the leaf is, and where it was when it began to swing, in degrees
	Angle: number,
	From: number,
	Seconds: number,
	IsOver: boolean,
	Listener: RBXScriptConnection,
}

const swings: { [BasePart]: Swing } = {}

local function begin(leaf: BasePart, swing: Swing)
	swing.From = swing.Angle
	swing.Seconds = 0
	swing.IsOver = false
	leaf.CanCollide = false
	DoorLeaf.turn(leaf, swing.Angle)
	Module.Moved:Fire(leaf, DoorLeaf.getGoal(leaf) ~= 0)
end

local function step(dt: number)
	for leaf, swing in swings do
		if swing.IsOver then
			continue
		end
		local goal = DoorLeaf.getGoal(leaf)
		swing.Seconds += dt
		swing.Angle = DoorLeaf.angleAfter(swing.From, goal, swing.Seconds)
		DoorLeaf.turn(leaf, swing.Angle)
		-- This device moves its own player, and knows better than the server
		-- whether they are still in the doorway.
		if swing.Seconds >= DoorLeaf.SwingTime and (goal ~= 0 or not DoorLeaf.isBlocked(leaf)) then
			leaf.CanCollide = goal == 0
			swing.IsOver = true
		end
	end
end

local function add(leaf: Instance)
	if not leaf:IsA("BasePart") or swings[leaf] then
		return
	end
	local goal = DoorLeaf.getGoal(leaf)
	local swing: Swing
	swing = {
		Angle = goal,
		From = goal,
		Seconds = 0,
		IsOver = true,
		Listener = leaf:GetAttributeChangedSignal(DoorLeaf.GoalAttribute):Connect(function()
			begin(leaf, swing)
		end),
	}
	swings[leaf] = swing
	-- A leaf that comes back to this device can still stand as it did.
	DoorLeaf.turn(leaf, goal)
	leaf.CanCollide = goal == 0
end

local function remove(leaf: Instance)
	local swing = swings[leaf :: BasePart]
	if swing then
		swing.Listener:Disconnect()
		swings[leaf :: BasePart] = nil
	end
end

function Module:Start()
	CollectionService:GetInstanceAddedSignal(DoorLeaf.Tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(DoorLeaf.Tag):Connect(remove)
	for _, leaf in CollectionService:GetTagged(DoorLeaf.Tag) do
		add(leaf)
	end
	SchedulerSharedService:Every("Doors", FRAMES_A_SECOND, step)
end

return Module
