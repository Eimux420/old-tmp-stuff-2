--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const HudState = require("./_HudState")

--[[
	The keys and gamepad buttons of walking, carrying, fitting and Work mode,
	as Input Action System contexts (file 04, section 10.1). Buttons on the
	screen call the same functions, so nothing here is only for one device.

	Roblox keeps Esc for its own menu, so Q leaves Work mode instead. Q and
	the gamepad's B always mean "put away": drop, or go back.
]]
local Module = {}

export type Actions = {
	SwitchView: InputAction,
	Use: InputAction,
	UndoOnFoot: InputAction,
	Fit: InputAction,
	Drop: InputAction,

	Leave: InputAction,
	LiftOff: InputAction,
	Undo: InputAction,
	Tighten: InputAction,
	Loosen: InputAction,
	TightenAll: InputAction,
	-- A tap of the gamepad's Y is Undo. Held, it is Tighten all.
	UndoOrAll: InputAction,
	-- One key for each tool in PartConfig, in its order.
	Tools: { InputAction },
	NextTool: InputAction,
	-- Both are read every frame while Work mode is on.
	Orbit: InputAction,
	Zoom: InputAction,
}

local actions: Actions? = nil
-- On while the player walks, beside one of the others.
local walking: InputContext? = nil
const byMode: { [string]: InputContext? } = {}

local function newContext(name: string, priority: number): InputContext
	local context = Instance.new("InputContext")
	context.Name = name
	context.Priority = priority
	context.Enabled = false
	context.Parent = ReplicatedStorage
	return context
end

local function newAction(
	context: InputContext,
	name: string,
	actionType: Enum.InputActionType
): InputAction
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = actionType
	action.Parent = context
	return action
end

local function newButton(context: InputContext, name: string, keys: { Enum.KeyCode }): InputAction
	local action = newAction(context, name, Enum.InputActionType.Bool)
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.Name = key.Name
		binding.KeyCode = key
		binding.Parent = action
	end
	return action
end

local function newOrbit(context: InputContext): InputAction
	local action = newAction(context, "Orbit", Enum.InputActionType.Direction2D)
	local keys = Instance.new("InputBinding")
	keys.Name = "Keys"
	keys.Left = Enum.KeyCode.A
	keys.Right = Enum.KeyCode.D
	keys.Parent = action
	local stick = Instance.new("InputBinding")
	stick.Name = "Stick"
	stick.KeyCode = Enum.KeyCode.Thumbstick2
	stick.Parent = action
	return action
end

local function newZoom(context: InputContext): InputAction
	local action = newAction(context, "Zoom", Enum.InputActionType.Direction1D)
	local keys = Instance.new("InputBinding")
	keys.Name = "Keys"
	keys.Up = Enum.KeyCode.W
	keys.Down = Enum.KeyCode.S
	keys.Parent = action
	local pad = Instance.new("InputBinding")
	pad.Name = "Pad"
	pad.Up = Enum.KeyCode.ButtonR1
	pad.Down = Enum.KeyCode.ButtonL1
	pad.Parent = action
	return action
end

local function build(): Actions
	local Key = Enum.KeyCode
	local always = newContext("PartsWalking", 400)
	local onFoot = newContext("PartsOnFoot", 500)
	local carrying = newContext("PartsCarrying", 600)
	local working = newContext("PartsWorkMode", 2000)
	-- Nothing else hears a key that Work mode uses.
	working.Sink = true
	walking = always
	byMode.OnFoot = onFoot
	byMode.Carrying = carrying
	byMode.Working = working
	return {
		SwitchView = newButton(always, "SwitchView", { Key.V, Key.DPadUp }),
		Use = newButton(onFoot, "Use", { Key.E, Key.ButtonX }),
		UndoOnFoot = newButton(onFoot, "Undo", { Key.Z, Key.ButtonY }),
		Fit = newButton(carrying, "Fit", { Key.E, Key.ButtonX }),
		Drop = newButton(carrying, "Drop", { Key.Q, Key.ButtonB }),

		Leave = newButton(working, "Leave", { Key.Q, Key.Backspace, Key.ButtonB }),
		LiftOff = newButton(working, "LiftOff", { Key.E, Key.ButtonX }),
		Undo = newButton(working, "Undo", { Key.Z }),
		Tighten = newButton(working, "Tighten", { Key.ButtonR2 }),
		Loosen = newButton(working, "Loosen", { Key.ButtonL2 }),
		TightenAll = newButton(working, "TightenAll", { Key.F }),
		UndoOrAll = newButton(working, "UndoOrAll", { Key.ButtonY }),
		Tools = {
			newButton(working, "Tool1", { Key.One }),
			newButton(working, "Tool2", { Key.Two }),
			newButton(working, "Tool3", { Key.Three }),
		},
		-- Roblox keeps the right stick's press while a ring is chosen.
		NextTool = newButton(working, "NextTool", { Key.ButtonL3 }),
		Orbit = newOrbit(working),
		Zoom = newZoom(working),
	}
end

--[[
	The actions, made when they are first asked for.
]]
function Module:Actions(): Actions
	local current = actions
	if current then
		return current
	end
	local new = build()
	actions = new
	return new
end

--[[
	Turns on the keys for what the player is doing.
]]
function Module:SetMode(mode: HudState.Mode)
	for name, context in byMode do
		if context then
			context.Enabled = name == mode
		end
	end
	if walking then
		walking.Enabled = mode == "OnFoot" or mode == "Carrying"
	end
end

--[[
	Whether InputBegan heard a press. It also fires when a finger that is
	already down slides onto a button.
]]
function Module.isPress(input: InputObject): boolean
	return input.UserInputState == Enum.UserInputState.Begin
end

--[[
	Whether an input that ended is the one that began a press. Each finger has
	its own for as long as it is down, and the mouse has one for each button.
]]
function Module.isSamePress(one: InputObject, two: InputObject): boolean
	return one == two
		or (
			one.UserInputType ~= Enum.UserInputType.Touch
			and one.UserInputType == two.UserInputType
		)
end

return Module
