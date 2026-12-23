--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Drag = require("./Drag")
const VehicleClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleClientService"
)
const Widgets = require("./Widgets")

const create, source, spring = Vide.create, Vide.source, Vide.spring
const corner, outline, words = Widgets.corner, Widgets.outline, Widgets.words
const glass, textSize = Widgets.glass, Widgets.textSize

const EDGE = 16
const PHONE_CHOKE_WIDTH = 96
const PHONE_CAPTION = 215
-- Room above and below the choke's slot, for its number and its name.
const SLOT_END = 40
const KNOB_HEIGHT = 40
-- A thumb can't rest on the very end of a slider, so the last bit snaps to it.
const SNAP = 0.04
const START_SIZE = 132
-- A bigger one lies over the temperature dial there.
const PHONE_START_SIZE = 108
-- Between Start and the gas
const GAP = 14

export type Actions = {
	-- Where the choke slider was dragged to, from 0 to 1.
	DragChoke: (share: number) -> (),
	HoldChoke: (isHeld: boolean) -> (),
	HoldStart: (isHeld: boolean) -> (),
	-- From 0 to 1, and 0 once the pedal is let go.
	PressGas: (throttle: number) -> (),
}

type Light = { Shape: string, Word: string, Colour: Color3 }

type LightSpec = {
	Name: string,
	LayoutOrder: number,
	Look: () -> Light,
}

type Gas = VehicleClientService.Gas

type StartSpec = { Actions: Actions, Gas: Gas }

--[[
	The controls that start an engine: the choke on the left, Start beside the gas
	on the right, and the start helper's lights at the top. The gas itself belongs
	to the driving.
]]
local Module = {}

-- What the controls show. The screen's setup writes these every frame.
Module.Choke = source(0)
Module.IsStartHeld = source(false)
Module.CanStop = source(false)
Module.HasHelper = source(true)
-- A tester's other way to start: one press turns the engine until it catches.
Module.IsTapStart = source(false)
Module.BatteryLight = source("Green" :: ColdStart.BatteryLight)
Module.ChokeArrow = source("OK" :: ColdStart.ChokeArrow)
Module.FuelLight = source("Dry" :: ColdStart.FuelLight)
Module.Caption = source("")
-- For a first start, or nil
Module.BigPrompt = source(nil :: string?)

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
			return UDim2.fromOffset(if Screen.isPhone() then PHONE_CHOKE_WIDTH else 124, height())
		end,
		AutoButtonColor = false,
		Text = "",
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = glass(0.2),
		InputBegan = function(input: InputObject)
			Drag.follow(input, function(position)
				isHeld(true)
				actions.HoldChoke(true)
				drag(position)
			end, function()
				isHeld(false)
				actions.HoldChoke(false)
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
				local key = Widgets.keyHint("C", "D-pad")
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

local function startButton(spec: StartSpec): Instance
	local actions, gas = spec.Actions, spec.Gas
	local isOnGas = false
	local function fullSize(): number
		return if Screen.isPhone() then PHONE_START_SIZE else START_SIZE
	end
	local springy = spring(function()
		return if Module.IsStartHeld() then fullSize() - 10 else fullSize()
	end, 0.14, 0.7)
	local function size(): number
		return if Screen.isCalm() then fullSize() else springy()
	end
	local seeThrough = glass(0.1)

	-- Start and the gas are both under the right thumb, and a flooded engine
	-- needs the two at once. A thumb that slides on to the gas holds both.
	local function hold(position: Vector2)
		actions.HoldStart(true)
		local throttle = gas.Read(position)
		if throttle then
			isOnGas = true
			actions.PressGas(throttle)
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
		Position = function()
			local left = if Screen.isTouch() then gas.GetRoom() + GAP else EDGE
			local half = fullSize() / 2
			return UDim2.new(1, -left - half, 1, -EDGE - half)
		end,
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
			Drag.hold(input, hold, letGo)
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
				return UDim2.fromScale(
					0.5,
					if Widgets.keyHint("F", "A", "Cross") == "" then 0.5 else 0.42
				)
			end,
			Size = UDim2.new(1, 0, 0, 32),
			TextSize = 27,
			TextColor3 = function()
				local isLit = Module.IsStartHeld() or Module.CanStop()
				return if isLit then Theme.DarkWords else Theme.Words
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
				return if isLit then Theme.DarkWords else Theme.Quiet
			end,
			Text = function()
				local key = Widgets.keyHint("F", "A", "Cross")
				if key == "" then
					return ""
				end
				return if Module.CanStop() then `press {key}` else `hold {key}`
			end,
		}),
	} :: any)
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

-- On a phone and a tablet the row of buttons needs the right half of the top.
local function isHelperAtLeft(): boolean
	return Screen.isPhone() or Screen.isTouch()
end

local function helper(): Instance
	return create("Frame")({
		Name = "Start helper",
		AnchorPoint = function()
			return Vector2.new(if isHelperAtLeft() then 0 else 0.5, 0)
		end,
		Position = function()
			return if isHelperAtLeft() then UDim2.fromOffset(EDGE, 8) else UDim2.new(0.5, 0, 0, 8)
		end,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		create("UIListLayout")({
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = function()
				return if isHelperAtLeft()
					then Enum.HorizontalAlignment.Left
					else Enum.HorizontalAlignment.Center
			end,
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
		create("Frame")({
			Name = "Below",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			-- On a phone the choke reaches up to the lights, so the line stands
			-- beside it, in the room that the row of buttons leaves.
			create("UIPadding")({
				PaddingLeft = function()
					return UDim.new(0, if Screen.isPhone() then PHONE_CHOKE_WIDTH + 8 else 0)
				end,
			}),
			create("TextLabel")({
				Name = "Caption",
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundColor3 = Theme.Panel,
				BackgroundTransparency = glass(0.25),
				Font = Theme.Bold,
				TextColor3 = Theme.Words,
				TextSize = textSize(15),
				TextWrapped = true,
				Text = Module.Caption,
				Visible = function()
					return Module.Caption() ~= "" and Module.BigPrompt() == nil
				end,
				create("UISizeConstraint")({
					MaxSize = function()
						return Vector2.new(if Screen.isPhone() then PHONE_CAPTION else 620, 200)
					end,
				}),
				corner(10),
				create("UIPadding")({
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
					PaddingTop = UDim.new(0, 6),
					PaddingBottom = UDim.new(0, 6),
				}),
			} :: any),
		} :: any),
	} :: any)
end

local function bigPrompt(): Instance
	return create("TextLabel")({
		Name = "Big prompt",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = glass(0.25),
		Font = Theme.Bold,
		TextColor3 = Theme.Amber,
		TextSize = function()
			return if Screen.isPhone() then 30 else 44
		end,
		Text = function()
			return Module.BigPrompt() or ""
		end,
		Visible = function()
			return Module.BigPrompt() ~= nil
		end,
		corner(14),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, 20),
			PaddingRight = UDim.new(0, 20),
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
		}),
	} :: any)
end

--[[
	All the controls, for the driving screen.
]]
function Module.new(actions: Actions, gas: Gas): { Instance }
	return {
		chokeSlider(actions),
		startButton({ Actions = actions, Gas = gas }),
		helper(),
		bigPrompt(),
	}
end

return Module
