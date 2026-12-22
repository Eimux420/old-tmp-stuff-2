--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Above walking and driving. It takes its keys away from them, or A on a
-- gamepad would crank and jump out of the seat at once.
const PRIORITY = 1500

export type Inputs = {
	Context: InputContext,
	Crank: InputAction,
	-- Out by a quarter, or in by a quarter with Shift.
	ChokeKey: InputAction,
	-- 1 for out and -1 for in, by a tenth.
	ChokePad: InputAction,
	-- Where the slider is, from 0 to 1.
	ChokeSlider: InputAction,
	Throttle: InputAction,
	GetOut: InputAction,
	View: InputAction,
	-- What the controls on the screen fire.
	Screen: {
		Crank: InputBinding,
		Choke: InputBinding,
		Throttle: InputBinding,
	},
}

--[[
	The keys, gamepad buttons and screen controls of the driver's seat, as an
	Input Action System context that is on while somebody sits there.
]]
local Module = {}

local function newAction(
	context: InputContext,
	name: string,
	kind: Enum.InputActionType,
	keys: { Enum.KeyCode }
): InputAction
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = kind
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.Name = key.Name
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	return action
end

local function bindScreen(action: InputAction): InputBinding
	local binding = Instance.new("InputBinding")
	binding.Name = "Screen"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = action
	return binding
end

function Module.new(): Inputs
	local context = Instance.new("InputContext")
	context.Name = "ColdStart"
	context.Priority = PRIORITY
	context.Sink = true
	context.Enabled = false

	local button, axis = Enum.InputActionType.Bool, Enum.InputActionType.Direction1D
	local crank = newAction(context, "Crank", button, { Enum.KeyCode.F, Enum.KeyCode.ButtonA })
	local slider = newAction(context, "ChokeSlider", axis, {})
	local throttle = newAction(context, "Throttle", axis, { Enum.KeyCode.ButtonR2 })
	local throttleKey = Instance.new("InputBinding")
	throttleKey.Name = "W"
	throttleKey.Up = Enum.KeyCode.W
	throttleKey.Parent = throttle
	local pad = newAction(context, "ChokePad", axis, {})
	local padKeys = Instance.new("InputBinding")
	padKeys.Name = "DPad"
	padKeys.Up = Enum.KeyCode.DPadUp
	padKeys.Down = Enum.KeyCode.DPadDown
	padKeys.Parent = pad

	-- Shift goes with C. This context keeps it from Roblox's shift lock, which
	-- listens to it from a lower one.
	newAction(context, "Shift", button, { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift })

	local inputs: Inputs = {
		Context = context,
		Crank = crank,
		ChokeKey = newAction(context, "ChokeKey", button, { Enum.KeyCode.C }),
		ChokePad = pad,
		ChokeSlider = slider,
		Throttle = throttle,
		GetOut = newAction(context, "GetOut", button, { Enum.KeyCode.X, Enum.KeyCode.ButtonY }),
		View = newAction(context, "View", button, { Enum.KeyCode.V, Enum.KeyCode.ButtonR3 }),
		Screen = {
			Crank = bindScreen(crank),
			Choke = bindScreen(slider),
			Throttle = bindScreen(throttle),
		},
	}
	context.Parent = ReplicatedStorage
	return inputs
end

return Module
