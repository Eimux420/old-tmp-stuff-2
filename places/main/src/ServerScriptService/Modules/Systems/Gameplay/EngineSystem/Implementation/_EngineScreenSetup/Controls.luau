--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Drag = require("./Drag")
const Screen = require("./Screen")
const Theme = require("./Theme")
const Widgets = require("./Widgets")

const create, source, spring = Vide.create, Vide.source, Vide.spring
const corner, outline, words = Widgets.corner, Widgets.outline, Widgets.words
const glass, textSize = Widgets.glass, Widgets.textSize

const EDGE = 16
-- Room above and below the choke's slot, for its number and its name.
const SLOT_END = 40
const KNOB_HEIGHT = 40
-- A thumb can't rest on the very end of a slider, so the last bit snaps to it.
const SNAP = 0.04
-- How far up the gas pedal a thumb gets full throttle, and what a thumb at its
-- very bottom gets.
const FULL_GAS_HEIGHT = 0.75
const LEAST_GAS = 0.1

export type Actions = {
	-- Where the choke slider was dragged to, from 0 to 1.
	DragChoke: (share: number) -> (),
	HoldStart: (isHeld: boolean) -> (),
	-- From 0 to 1, and 0 once the pedal is let go.
	PressGas: (throttle: number) -> (),
	GetOut: () -> (),
	SwitchView: () -> (),
}

type Light = { Shape: string, Word: string, Colour: Color3 }

type LightSpec = {
	Name: string,
	LayoutOrder: number,
	Look: () -> Light,
}

type StartSpec = { Actions: Actions, Pedal: GuiObject }

type SmallButton = {
	Name: string,
	Pc: string,
	Gamepad: string,
	AnchorPoint: Vector2,
	Position: () -> UDim2,
	Width: number,
	Tap: () -> (),
}

--[[
	The controls of the driver's seat: the choke on the left, Start and the gas
	on the right, and the start helper's lights at the top.
]]
local Module = {}

-- What the controls show. The screen's setup writes these every frame.
Module.Choke = source(0)
Module.Throttle = source(0)
Module.IsStartHeld = source(false)
Module.CanStop = source(false)
Module.HasHelper = source(true)
Module.BatteryLight = source("Green" :: ColdStart.BatteryLight)
Module.ChokeArrow = source("OK" :: ColdStart.ChokeArrow)
Module.FuelLight = source("Dry" :: ColdStart.FuelLight)
Module.Caption = source("")

local function batteryLook(light: ColdStart.BatteryLight): Light
	if light == "Green" then
		return { Shape = "●", Word = "Strong", Colour = Theme.Green }
	elseif light == "Yellow" then
		return { Shape = "▲", Word = "Weak", Colour = Theme.Yellow }
	elseif light == "Red" then
		return { Shape = "■", Word = "Too weak", Colour = Theme.Red }
	else
		return exhaustiveMatch(light)
	end
end

local function chokeLook(arrow: ColdStart.ChokeArrow): Light
	if arrow == "OK" then
		return { Shape = "●", Word = "Right", Colour = Theme.Green }
	elseif arrow == "More" then
		return { Shape = "▲", Word = "More", Colour = Theme.Yellow }
	elseif arrow == "Less" then
		return { Shape = "▼", Word = "Less", Colour = Theme.Yellow }
	else
		return exhaustiveMatch(arrow)
	end
end

local function fuelLook(light: ColdStart.FuelLight): Light
	if light == "Dry" then
		return { Shape = "●", Word = "Good", Colour = Theme.Green }
	elseif light == "Wet" then
		return { Shape = "▲", Word = "Wet", Colour = Theme.Yellow }
	elseif light == "Flooded" then
		return { Shape = "■", Word = "Flooded", Colour = Theme.Red }
	else
		return exhaustiveMatch(light)
	end
end

local function chokeSlider(actions: Actions): Instance
	local isHeld = source(false)
	local slot: Frame

	local function height(): number
		return if Screen.isPhone() then 206 else 280
	end
	local function range(): number
		return height() - 2 * SLOT_END - KNOB_HEIGHT
	end

	local function drag(position: Vector2)
		local bottom = slot.AbsolutePosition.Y + slot.AbsoluteSize.Y
		local travel = range() * Screen.scale()
		local share = (bottom - KNOB_HEIGHT / 2 * Screen.scale() - position.Y) / travel
		share = math.clamp(share, 0, 1)
		if share < SNAP then
			share = 0
		elseif share > 1 - SNAP then
			share = 1
		end
		actions.DragChoke(share)
	end

	return create("TextButton")({
		Name = "Choke",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, EDGE, 1, -EDGE),
		Size = function()
			return UDim2.fromOffset(if Screen.isPhone() then 96 else 124, height())
		end,
		AutoButtonColor = false,
		Text = "",
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = glass(0.2),
		InputBegan = function(input: InputObject)
			Drag.follow(input, function(position)
				isHeld(true)
				drag(position)
			end, function()
				isHeld(false)
			end)
		end,
		corner(20),
		outline(),
		words({
			Name = "Share",
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.new(1, 0, 0, 26),
			TextSize = 22,
			Text = function()
				return `{math.round(Module.Choke())}%`
			end,
		}),
		words({
			Name = "Title",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, -8),
			Size = UDim2.new(1, 0, 0, 24),
			-- The narrow box on a phone has less room beside a key's name.
			TextSize = function()
				local isTight = Screen.isPhone() and not Screen.isTouch()
				return if isTight then 13 else textSize(16)()
			end,
			Text = function()
				local key = Screen.keyHint("C", "D-pad")
				return if key == "" then "CHOKE" else `CHOKE [{key}]`
			end,
		}),
		create("Frame")({
			Name = "Slot",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, SLOT_END),
			Size = UDim2.new(0, 12, 1, -2 * SLOT_END),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.4,
			Vide.action(function(instance: Instance)
				slot = instance :: Frame
			end),
			corner(6),
			create("Frame")({
				Name = "Out",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = function()
					return UDim2.new(1, 0, 0, KNOB_HEIGHT / 2 + range() * Module.Choke() / 100)
				end,
				BackgroundColor3 = Theme.Amber,
				corner(6),
			} :: any),
			create("Frame")({
				Name = "Knob",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = function()
					return UDim2.new(0.5, 0, 1, -range() * Module.Choke() / 100)
				end,
				Size = function()
					return UDim2.fromOffset(if isHeld() then 84 else 74, KNOB_HEIGHT)
				end,
				BackgroundColor3 = function()
					return if isHeld() then Theme.Amber else Theme.Words
				end,
				corner(12),
				create("Frame")({
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(34, 4),
					BackgroundColor3 = Theme.Panel,
					BackgroundTransparency = 0.35,
					corner(2),
				} :: any),
			} :: any),
		} :: any),
	} :: any)
end

-- The higher the thumb, the more gas.
local function throttleAt(pedal: GuiObject, position: Vector2): number
	local height = pedal.AbsoluteSize.Y
	local share = (pedal.AbsolutePosition.Y + height - position.Y) / height
	return math.clamp(share / FULL_GAS_HEIGHT, LEAST_GAS, 1)
end

local function startButton(spec: StartSpec): Instance
	local actions, pedal = spec.Actions, spec.Pedal
	local isOnGas = false
	local springy = spring(function()
		return if Module.IsStartHeld() then 122 else 132
	end, 0.14, 0.7)
	local function size(): number
		return if Screen.IsCalm() then 132 else springy()
	end
	local seeThrough = glass(0.1)

	-- Start and the gas are both under the right thumb, and a flooded engine
	-- needs the two at once. A thumb that slides on to the gas holds both.
	local function hold(position: Vector2)
		actions.HoldStart(true)
		if position.X >= pedal.AbsolutePosition.X then
			isOnGas = true
			actions.PressGas(throttleAt(pedal, position))
		elseif isOnGas then
			isOnGas = false
			actions.PressGas(0)
		end
	end
	local function letGo()
		actions.HoldStart(false)
		if isOnGas then
			isOnGas = false
			actions.PressGas(0)
		end
	end

	return create("TextButton")({
		Name = "Start",
		AnchorPoint = Vector2.new(0.5, 0.5),
		-- Its middle stays put when it shrinks under the thumb.
		Position = UDim2.new(1, -EDGE - 104 - 14 - 66, 1, -EDGE - 66),
		Size = function()
			return UDim2.fromOffset(size(), size())
		end,
		AutoButtonColor = false,
		Text = "",
		BackgroundColor3 = function()
			if Module.CanStop() then
				return Theme.Red
			end
			return if Module.IsStartHeld() then Theme.Amber else Theme.Panel
		end,
		BackgroundTransparency = function()
			return if Module.CanStop() or Module.IsStartHeld() then 0 else seeThrough()
		end,
		InputBegan = function(input: InputObject)
			Drag.follow(input, hold, letGo)
		end,
		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIStroke")({
			Color = Theme.Amber,
			Thickness = 4,
			Transparency = function()
				return if Module.CanStop() then 1 else 0
			end,
		} :: any),
		words({
			Name = "Title",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = function()
				return UDim2.fromScale(0.5, if Screen.keyHint("F", "A") == "" then 0.5 else 0.42)
			end,
			Size = UDim2.new(1, 0, 0, 32),
			TextSize = 27,
			TextColor3 = function()
				local isLit = Module.IsStartHeld() or Module.CanStop()
				return if isLit then Theme.Dark else Theme.Words
			end,
			Text = function()
				return if Module.CanStop() then "STOP" else "START"
			end,
		}),
		words({
			Name = "Hint",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.66),
			Size = UDim2.new(1, 0, 0, 20),
			TextColor3 = function()
				local isLit = Module.IsStartHeld() or Module.CanStop()
				return if isLit then Theme.Dark else Theme.Quiet
			end,
			Text = function()
				local key = Screen.keyHint("F", "A")
				if key == "" then
					return ""
				end
				return if Module.CanStop() then `press {key}` else `hold {key}`
			end,
		}),
	} :: any)
end

local function gasPedal(actions: Actions): GuiObject
	local pedal: GuiObject
	pedal = create("TextButton")({
		Name = "Gas",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -EDGE, 1, -EDGE),
		-- The lowest phone screens leave 154 under the View button.
		Size = function()
			return UDim2.fromOffset(104, if Screen.isPhone() then 150 else 168)
		end,
		AutoButtonColor = false,
		Text = "",
		BackgroundColor3 = function()
			return if Module.Throttle() > 0.05 then Theme.Pressed else Theme.Panel
		end,
		BackgroundTransparency = glass(0.1),
		InputBegan = function(input: InputObject)
			Drag.follow(input, function(position)
				actions.PressGas(throttleAt(pedal, position))
			end, function()
				actions.PressGas(0)
			end)
		end,
		corner(20),
		outline(),
		create("Frame")({
			Name = "Pressed",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = function()
				return UDim2.fromScale(1, Module.Throttle())
			end,
			BackgroundColor3 = Theme.Green,
			BackgroundTransparency = 0.45,
			corner(20),
		} :: any),
		words({
			Name = "Title",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, 30),
			TextSize = 24,
			ZIndex = 2,
			Text = "GAS",
		}),
		words({
			Name = "Hint",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 24),
			Size = UDim2.new(1, 0, 0, 20),
			TextColor3 = Theme.Quiet,
			ZIndex = 2,
			Text = function()
				local key = Screen.keyHint("W", "RT")
				return if key == "" then "" else `hold {key}`
			end,
		}),
	} :: any) :: GuiObject
	return pedal
end

local function light(spec: LightSpec): Instance
	local look = spec.Look
	return create("Frame")({
		Name = spec.Name,
		LayoutOrder = spec.LayoutOrder,
		Size = function()
			return if Screen.isPhone() then UDim2.fromOffset(98, 48) else UDim2.fromOffset(142, 56)
		end,
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = glass(0.15),
		corner(12),
		create("UIStroke")({
			Thickness = 2,
			Color = function()
				return look().Colour
			end,
		} :: any),
		words({
			Name = "Shape",
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(0, 22, 1, 0),
			TextSize = 20,
			TextColor3 = function()
				return look().Colour
			end,
			Text = function()
				return look().Shape
			end,
		}),
		words({
			Name = "Title",
			Position = UDim2.new(0, 32, 0.1, 0),
			Size = UDim2.new(1, -34, 0.4, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Theme.Quiet,
			TextSize = textSize(14),
			Text = spec.Name,
		}),
		words({
			Name = "Word",
			Position = UDim2.new(0, 32, 0.5, 0),
			Size = UDim2.new(1, -34, 0.4, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = textSize(14),
			Text = function()
				return look().Word
			end,
		}),
	} :: any)
end

local function helper(): Instance
	return create("Frame")({
		Name = "Start helper",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		create("UIListLayout")({
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		create("Frame")({
			Name = "Lights",
			LayoutOrder = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			-- The caption stays without them, for players who can't hear.
			Visible = Module.HasHelper,
			create("UIListLayout")({
				Padding = UDim.new(0, 6),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			light({
				Name = "Battery",
				LayoutOrder = 1,
				Look = function()
					return batteryLook(Module.BatteryLight())
				end,
			}),
			light({
				Name = "Choke",
				LayoutOrder = 2,
				Look = function()
					return chokeLook(Module.ChokeArrow())
				end,
			}),
			light({
				Name = "Fuel",
				LayoutOrder = 3,
				Look = function()
					return fuelLook(Module.FuelLight())
				end,
			}),
		} :: any),
		create("TextLabel")({
			Name = "Caption",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 30),
			BackgroundColor3 = Theme.Panel,
			BackgroundTransparency = glass(0.25),
			FontFace = Theme.Bold,
			TextColor3 = Theme.Words,
			TextSize = textSize(17),
			Text = Module.Caption,
			Visible = function()
				return Module.Caption() ~= ""
			end,
			corner(10),
			create("UIPadding")({
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
		} :: any),
	} :: any)
end

local function smallButton(spec: SmallButton): Instance
	return create("TextButton")({
		Name = spec.Name,
		AnchorPoint = spec.AnchorPoint,
		Position = spec.Position,
		Size = UDim2.fromOffset(spec.Width, Theme.Finger),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = glass(0.15),
		FontFace = Theme.Bold,
		TextColor3 = Theme.Words,
		TextSize = textSize(17),
		Text = function()
			local key = Screen.keyHint(spec.Pc, spec.Gamepad)
			return if key == "" then spec.Name else `{spec.Name} [{key}]`
		end,
		Activated = spec.Tap,
		-- In first person the mouse is locked, and a visible Modal button frees
		-- it for the controls.
		Modal = true,
		corner(12),
		outline(),
	} :: any)
end

--[[
	All the controls, for a ScreenGui.
]]
function Module.new(actions: Actions): { Instance }
	local pedal = gasPedal(actions)
	return {
		chokeSlider(actions),
		startButton({ Actions = actions, Pedal = pedal }),
		pedal,
		helper(),
		smallButton({
			Name = "Get out",
			Pc = "X",
			Gamepad = "Y",
			AnchorPoint = Vector2.new(0, 0),
			Position = function()
				return UDim2.fromOffset(EDGE, 6)
			end,
			Width = 108,
			Tap = actions.GetOut,
		}),
		smallButton({
			Name = "View",
			Pc = "V",
			Gamepad = "R3",
			AnchorPoint = Vector2.new(1, 0),
			-- Beside the test panel's button, or under it on a narrow phone.
			Position = function()
				return if Screen.isPhone()
					then UDim2.new(1, -EDGE, 0, 6 + Theme.Finger + 8)
					else UDim2.new(1, -EDGE - 104 - 8, 0, 6)
			end,
			Width = 92,
			Tap = actions.SwitchView,
		}),
	}
end

return Module
