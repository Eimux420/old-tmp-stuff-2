--!strict

const CollectionService = game:GetService("CollectionService")
const TweenService = game:GetService("TweenService")

const CarDoors = require("./CarDoors")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

-- As the door of the Kettu swings
const SWING = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

--[[
	Lets the doors of the cars swing on this player's device. The server says which
	of them are open (CarDoors).
]]
local Module = {}

-- Tells that a door begins to open or to shut here.
Module.Moved = Signal.new() :: Signal.Signal<Motor6D>

const listeners: { [Instance]: RBXScriptConnection? } = {}

local function add(door: Instance)
	if not door:IsA("Motor6D") or listeners[door] then
		return
	end
	-- A car that comes to this device has its doors as they are by now.
	door.Transform = CarDoors.getSwing(door)
	listeners[door] = door:GetAttributeChangedSignal(CarDoors.OpenAttribute):Connect(function()
		TweenService:Create(door, SWING, { Transform = CarDoors.getSwing(door) }):Play()
		Module.Moved:Fire(door)
	end)
end

local function remove(door: Instance)
	local listener = listeners[door]
	if listener then
		listener:Disconnect()
		listeners[door] = nil
	end
end

function Module:Start()
	CollectionService:GetInstanceAddedSignal(CarDoors.Tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(CarDoors.Tag):Connect(remove)
	for _, door in CollectionService:GetTagged(CarDoors.Tag) do
		add(door)
	end
end

return Module
