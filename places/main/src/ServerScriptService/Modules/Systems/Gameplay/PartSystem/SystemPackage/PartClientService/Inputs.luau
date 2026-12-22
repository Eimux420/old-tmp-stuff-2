--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const UserInputService = game:GetService("UserInputService")

--[[
	The keys and gamepad buttons of walking, carrying, fitting and Work mode,
	as Input Action System contexts (file 04, section 10.1). Buttons on the
	screen call the same functions, so nothing here is only for one device.

	Roblox keeps Esc for its own menu, so Q leaves Work mode instead. Q and
	the gamepad's B always mean "put away": drop, or go back.
]]

local Module = {}

local function newContext(name: string, priority: number, isSinking: boolean): InputContext
	local context = Instance.new("InputContext")
	context.Name = name
	context.Priority = priority
	context.Sink = isSinking
	context.Enabled = false
	context.Parent = ReplicatedStorage
	return context
end

local function newButton(context: InputContext, name: string, keys: { Enum.KeyCode }): InputAction
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.Name = key.Name
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	return action
end

-- On whenever the player is not in Work mode, beside one of the next two.
const Walking = newContext("PartsWalking", 400, false)
const OnFoot = newContext("PartsOnFoot", 500, false)
const Carrying = newContext("PartsCarrying", 600, false)
const WorkMode = newContext("PartsWorkMode", 2000, true)

Module.OnFoot = OnFoot
Module.Carrying = Carrying
Module.WorkMode = WorkMode

Module.SwitchView = newButton(Walking, "SwitchView", { Enum.KeyCode.V, Enum.KeyCode.DPadUp })
Module.Use = newButton(OnFoot, "Use", { Enum.KeyCode.E, Enum.KeyCode.ButtonX })
Module.Fit = newButton(Carrying, "Fit", { Enum.KeyCode.E, Enum.KeyCode.ButtonX })
Module.Drop = newButton(Carrying, "Drop", { Enum.KeyCode.Q, Enum.KeyCode.ButtonB })
Module.Leave =
	newButton(WorkMode, "Leave", { Enum.KeyCode.Q, Enum.KeyCode.Backspace, Enum.KeyCode.ButtonB })
Module.LiftOff = newButton(WorkMode, "LiftOff", { Enum.KeyCode.E, Enum.KeyCode.ButtonX })
Module.Undo = newButton(WorkMode, "Undo", { Enum.KeyCode.Z })
Module.Tighten = newButton(WorkMode, "Tighten", { Enum.KeyCode.ButtonR2 })
Module.Loosen = newButton(WorkMode, "Loosen", { Enum.KeyCode.ButtonL2 })
-- A tap of the gamepad's Y is Undo. Held, it is Tighten all.
Module.TightenAll = newButton(WorkMode, "TightenAll", { Enum.KeyCode.F })
Module.UndoOrAll = newButton(WorkMode, "UndoOrAll", { Enum.KeyCode.ButtonY })
-- One key for each tool in PartConfig, in its order.
Module.Tools = {
	newButton(WorkMode, "Tool1", { Enum.KeyCode.One }),
	newButton(WorkMode, "Tool2", { Enum.KeyCode.Two }),
	newButton(WorkMode, "Tool3", { Enum.KeyCode.Three }),
}
Module.NextTool = newButton(WorkMode, "NextTool", { Enum.KeyCode.ButtonR3 })

-- Both read every frame while Work mode is on.
Module.Orbit = Instance.new("InputAction")
Module.Orbit.Name = "Orbit"
Module.Orbit.Type = Enum.InputActionType.Direction2D
do
	local keys = Instance.new("InputBinding")
	keys.Name = "Keys"
	keys.Left = Enum.KeyCode.A
	keys.Right = Enum.KeyCode.D
	keys.Parent = Module.Orbit
	local stick = Instance.new("InputBinding")
	stick.Name = "Stick"
	stick.KeyCode = Enum.KeyCode.Thumbstick2
	stick.Parent = Module.Orbit
	Module.Orbit.Parent = WorkMode
end

Module.Zoom = Instance.new("InputAction")
Module.Zoom.Name = "Zoom"
Module.Zoom.Type = Enum.InputActionType.Direction1D
do
	local keys = Instance.new("InputBinding")
	keys.Name = "Keys"
	keys.Up = Enum.KeyCode.W
	keys.Down = Enum.KeyCode.S
	keys.Parent = Module.Zoom
	local pad = Instance.new("InputBinding")
	pad.Name = "Pad"
	pad.Up = Enum.KeyCode.ButtonR1
	pad.Down = Enum.KeyCode.ButtonL1
	pad.Parent = Module.Zoom
	Module.Zoom.Parent = WorkMode
end

--[[
	Turns on one of the three contexts.
]]
function Module.use(context: InputContext)
	Walking.Enabled = context ~= WorkMode
	OnFoot.Enabled = context == OnFoot
	Carrying.Enabled = context == Carrying
	WorkMode.Enabled = context == WorkMode
end

function Module.isTouch(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

function Module.isGamepad(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
end

return Module
