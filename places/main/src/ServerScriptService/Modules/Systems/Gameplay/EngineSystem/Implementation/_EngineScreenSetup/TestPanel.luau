--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ColdStartTest = require("../ColdStartTest")
const Controls = require("./Controls")
const Drag = require("./Drag")
const EngineClientService = require("../../SystemPackage/EngineClientService")
const Screen = require("./Screen")
const Theme = require("./Theme")
const Widgets = require("./Widgets")

const create, source = Vide.create, Vide.source
const corner, outline, words = Widgets.corner, Widgets.outline, Widgets.words
const glass, textSize = Widgets.glass, Widgets.textSize

type Engine = EngineClientService.Engine
type Morning = ColdStartTest.Morning

type Option = { Text: string, IsOn: () -> boolean, Pick: () -> () }

type ChoiceSpec = { Title: string, Options: { Option } }

type SwitchSpec = { Title: string, IsOn: () -> boolean, Set: (isOn: boolean) -> () }

type SliderSpec = {
	Title: string,
	Left: number,
	Right: number,
	Unit: string,
	Read: () -> number,
	Set: (value: number) -> (),
}

const PHONE_WIDTH = 344
const MONITOR_WIDTH = 400
const SCROLL_BAR = 6
const EDGE = 16
const INSET = 12
const GAP = 6
-- The top row of buttons, and Start and the gas below the panel.
const ABOVE = 58
const BELOW = 200
-- How far a finger goes sideways before it moves a slider.
const SIDEWAYS = 8
-- The longest a slider waits for the server to take over its new value.
const LONGEST_ANSWER = 1.5

--[[
	The developer's panel: how cold and how weak the next start is, and the
	choices that need a player's opinion. It is not part of the game.
]]
local Module = {}

Module.IsOpen = source(false)
-- Whether one tap on Start cranks until the engine catches or the next tap.
Module.IsTapStart = source(false)

-- What the panel shows of the engine, written by show.
local air = source(0)
local charge = source(0)
local isSummerOil = source(false)
local isFirstColdStart = source(false)
local hasChokeHelper = source(true)
local soonestCatch = source(0)
local numbers = source("")
local chosenMorning = source("")
local isSliding = source(false)

local function send(control: string, value: number)
	chosenMorning("")
	EngineClientService:SendControl(control, value)
end

-- On a small screen the panel lies over Start, so a pick closes it.
local function closeOnPhone()
	if Screen.isPhone() then
		Module.IsOpen(false)
	end
end

local function pickMorning(morning: Morning)
	send(ColdStartTest.AirControl, morning.Air)
	send(ColdStartTest.ChargeControl, morning.Charge)
	send(ColdStartTest.SummerOilControl, if morning.Oil == "Summer" then 1 else 0)
	EngineClientService:SetChoke(morning.Choke)
	chosenMorning(morning.Name)
	closeOnPhone()
end

local function width(): number
	return if Screen.isPhone() then PHONE_WIDTH else MONITOR_WIDTH
end

local function rowTitle(text: string): Instance
	return words({
		Name = "Title",
		Size = UDim2.new(0.5, 0, 0, Theme.Finger),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		FontFace = Theme.Plain,
		Text = text,
	})
end

local function choice(spec: ChoiceSpec): Instance
	local buttons = {}
	for i, option in spec.Options do
		buttons[i] = create("TextButton")({
			Name = option.Text,
			LayoutOrder = i,
			Size = UDim2.new(1 / #spec.Options, -GAP, 1, 0),
			BackgroundColor3 = function()
				return if option.IsOn() then Theme.Amber else Theme.Raised
			end,
			FontFace = Theme.Bold,
			TextColor3 = function()
				return if option.IsOn() then Theme.Dark else Theme.Words
			end,
			TextSize = textSize(16),
			Text = option.Text,
			Activated = option.Pick,
			corner(10),
		} :: any)
	end
	return create("Frame")({
		Name = spec.Title,
		Size = UDim2.new(1, 0, 0, Theme.Finger),
		BackgroundTransparency = 1,
		rowTitle(spec.Title),
		create("Frame")({
			Name = "Options",
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.new(0.5, GAP, 1, 0),
			BackgroundTransparency = 1,
			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, GAP),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			buttons,
		} :: any),
	} :: any)
end

local function switch(spec: SwitchSpec): Instance
	return choice({
		Title = spec.Title,
		Options = {
			{
				Text = "Off",
				IsOn = function()
					return not spec.IsOn()
				end,
				Pick = function()
					spec.Set(false)
				end,
			},
			{
				Text = "On",
				IsOn = spec.IsOn,
				Pick = function()
					spec.Set(true)
				end,
			},
		},
	})
end

local function slider(spec: SliderSpec): Instance
	-- Where a finger holds the slider, or has left it until the server answers.
	-- Without that wait the knob jumps back for a moment.
	local dragged = source(nil :: number?)
	local moveCount = 0
	local track: Frame

	local function value(): number
		return math.round(dragged() or spec.Read())
	end
	local function share(): number
		return math.clamp((value() - spec.Left) / (spec.Right - spec.Left), 0, 1)
	end
	local function drag(position: Vector2)
		local along = (position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
		dragged(math.round(spec.Left + (spec.Right - spec.Left) * math.clamp(along, 0, 1)))
	end

	local function letGoAsync(final: number)
		local movesBefore = moveCount
		local since = os.clock()
		spec.Set(final)
		while spec.Read() ~= final and os.clock() - since < LONGEST_ANSWER do
			task.wait()
		end
		if moveCount == movesBefore then
			dragged(nil)
		end
	end

	-- A finger that goes up or down scrolls the list, and leaves the slider it
	-- came down on alone. A mouse has its wheel for that.
	local function press(input: InputObject)
		local from = Vector2.new(input.Position.X, input.Position.Y)
		local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local hasSlid = false
		Drag.follow(input, function(position)
			local moved = position - from
			if isMouse or math.abs(moved.X) > math.max(SIDEWAYS, math.abs(moved.Y)) then
				isSliding(true)
				hasSlid = true
			end
			if hasSlid then
				moveCount += 1
				drag(position)
			end
		end, function()
			isSliding(false)
			local final = dragged()
			if hasSlid and final ~= nil then
				task.spawn(letGoAsync, final)
			end
		end)
	end

	return create("TextButton")({
		Name = spec.Title,
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		InputBegan = press,
		words({
			Name = "Title",
			Size = UDim2.new(0.6, 0, 0, 24),
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = Theme.Plain,
			Text = spec.Title,
		}),
		words({
			Name = "Value",
			Position = UDim2.fromScale(0.6, 0),
			Size = UDim2.new(0.4, 0, 0, 24),
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = function()
				return `{value()} {spec.Unit}`
			end,
		}),
		create("Frame")({
			Name = "Track",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 36),
			Size = UDim2.new(1, -24, 0, 8),
			BackgroundColor3 = Theme.Raised,
			Vide.action(function(instance: Instance)
				track = instance :: Frame
			end),
			corner(4),
			create("Frame")({
				Name = "Knob",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = function()
					return UDim2.fromScale(share(), 0.5)
				end,
				Size = UDim2.fromOffset(24, 24),
				BackgroundColor3 = Theme.Amber,
				corner(12),
			} :: any),
		} :: any),
	} :: any)
end

local function mornings(): Instance
	local buttons = {}
	for i, morning in ColdStartTest.Mornings do
		local function isChosen(): boolean
			return chosenMorning() == morning.Name
		end
		buttons[i] = create("TextButton")({
			Name = morning.Name,
			LayoutOrder = i,
			BackgroundColor3 = function()
				return if isChosen() then Theme.Amber else Theme.Raised
			end,
			Text = "",
			Activated = function()
				pickMorning(morning)
			end,
			corner(10),
			words({
				Name = "Title",
				Position = UDim2.fromScale(0, 0.08),
				Size = UDim2.fromScale(1, 0.44),
				TextColor3 = function()
					return if isChosen() then Theme.Dark else Theme.Words
				end,
				Text = morning.Name,
			}),
			words({
				Name = "Hint",
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(1, 0.4),
				FontFace = Theme.Plain,
				TextSize = textSize(14),
				TextColor3 = function()
					return if isChosen() then Theme.Dark else Theme.Quiet
				end,
				Text = `{morning.Air} °C, battery {morning.Charge}%`,
			}),
		} :: any)
	end
	return create("Frame")({
		Name = "Mornings",
		Size = UDim2.new(1, 0, 0, 3 * 50 + 2 * GAP),
		BackgroundTransparency = 1,
		create("UIGridLayout")({
			CellSize = UDim2.new(0.5, -GAP / 2, 0, 50),
			CellPadding = UDim2.fromOffset(GAP, GAP),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		buttons,
	} :: any)
end

local function soonestOptions(): { Option }
	local options: { Option } = {}
	for i, seconds in ColdStartTest.SoonestCatches do
		options[i] = {
			Text = tostring(seconds),
			IsOn = function()
				return soonestCatch() == seconds
			end,
			Pick = function()
				send(ColdStartTest.SoonestCatchControl, seconds)
			end,
		}
	end
	return options
end

local function rows(): { Instance }
	return {
		mornings(),
		slider({
			Title = "Air",
			Left = ColdStartTest.ColdestAir,
			Right = ColdStartTest.WarmestAir,
			Unit = "°C",
			Read = air,
			Set = function(value)
				send(ColdStartTest.AirControl, value)
			end,
		}),
		slider({
			Title = "Battery",
			Left = 0,
			Right = 100,
			Unit = "%",
			Read = charge,
			Set = function(value)
				send(ColdStartTest.ChargeControl, value)
			end,
		}),
		choice({
			Title = "Oil",
			Options = {
				{
					Text = "Winter",
					IsOn = function()
						return not isSummerOil()
					end,
					Pick = function()
						send(ColdStartTest.SummerOilControl, 0)
					end,
				},
				{
					Text = "Summer",
					IsOn = isSummerOil,
					Pick = function()
						send(ColdStartTest.SummerOilControl, 1)
					end,
				},
			},
		}),
		create("TextButton")({
			Name = "Make it cold again",
			Size = UDim2.new(1, 0, 0, Theme.Finger),
			BackgroundColor3 = Theme.Raised,
			FontFace = Theme.Bold,
			TextColor3 = Theme.Words,
			TextSize = textSize(16),
			Text = "Make it cold again",
			Activated = function()
				EngineClientService:SendControl(ColdStartTest.MakeColdControl, 1)
				closeOnPhone()
			end,
			corner(10),
		} :: any),
		switch({
			Title = "First cold start",
			IsOn = isFirstColdStart,
			Set = function(isOn)
				send(ColdStartTest.FirstColdStartControl, if isOn then 1 else 0)
			end,
		}),
		switch({
			Title = "Helper lights",
			IsOn = Controls.HasHelper,
			Set = function(isOn)
				Controls.HasHelper(isOn)
			end,
		}),
		switch({
			Title = "Choke goes in by itself",
			IsOn = hasChokeHelper,
			Set = function(isOn)
				send(ColdStartTest.ChokeHelperControl, if isOn then 1 else 0)
			end,
		}),
		choice({
			Title = "Start button",
			Options = {
				{
					Text = "Hold",
					IsOn = function()
						return not Module.IsTapStart()
					end,
					Pick = function()
						Module.IsTapStart(false)
					end,
				},
				{
					Text = "Tap",
					IsOn = Module.IsTapStart,
					Pick = function()
						Module.IsTapStart(true)
					end,
				},
			},
		}),
		choice({ Title = "Seconds before it can start", Options = soonestOptions() }),
		words({
			Name = "Numbers",
			Size = UDim2.new(1, 0, 0, 70),
			FontFace = Theme.Plain,
			TextColor3 = Theme.Quiet,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = numbers,
		}),
	}
end

--[[
	Shows an engine's numbers. The screen's setup calls it while the panel is
	open.
]]
function Module.show(engine: Engine)
	local state, setup, readings = engine.State, engine.Setup, engine.Readings
	air(setup.Air)
	charge(math.round(state.Charge))
	isSummerOil(setup.Oil == "Summer")
	isFirstColdStart(engine.Model:GetAttribute(ColdStartTest.FirstColdStartControl) == true)
	hasChokeHelper(setup.HasChokeHelper)
	soonestCatch(setup.SoonestCatch)
	numbers(
		`Engine {math.round(state.Temperature)} °C, {math.round(engine.Rpm / 50) * 50} rpm\n`
			.. `Crank speed {string.format("%.2f", readings.CrankSpeed)} (fires from 0.40)\n`
			.. `Chance {math.round(100 * readings.CatchChance)}% a second, `
			.. `petrol on plugs {math.round(state.Wetness)}%`
	)
end

--[[
	The panel and the button that opens it, for a ScreenGui.
]]
function Module.new(): { Instance }
	return {
		create("TextButton")({
			Name = "Test panel button",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -EDGE, 0, 6),
			Size = UDim2.fromOffset(104, Theme.Finger),
			BackgroundColor3 = Theme.Panel,
			BackgroundTransparency = glass(0.15),
			FontFace = Theme.Bold,
			TextColor3 = Theme.Amber,
			TextSize = textSize(17),
			Text = "Test panel",
			Activated = function()
				Module.IsOpen(not Module.IsOpen())
			end,
			corner(12),
			outline(),
		} :: any),
		create("Frame")({
			Name = "Test panel",
			AnchorPoint = Vector2.new(1, 0),
			Position = function()
				return UDim2.new(1, -EDGE, 0, if Screen.isPhone() then 6 else ABOVE)
			end,
			-- On a phone it covers Start and the gas, and closes to try them.
			Size = function()
				local left = if Screen.isPhone() then EDGE else ABOVE + BELOW
				return UDim2.new(0, width(), 1, -left)
			end,
			-- Without this a touch on a row's name reaches Start or the gas.
			Active = true,
			BackgroundColor3 = Theme.Panel,
			Visible = Module.IsOpen,
			ZIndex = 5,
			create("UISizeConstraint")({ MaxSize = Vector2.new(MONITOR_WIDTH, 880) }),
			corner(16),
			outline(),
			words({
				Name = "Title",
				Position = UDim2.fromOffset(INSET, 4),
				Size = UDim2.new(1, -2 * INSET - Theme.Finger, 0, Theme.Finger),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = 19,
				Text = "Test panel",
			}),
			create("TextButton")({
				Name = "Close",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -4, 0, 4),
				Size = UDim2.fromOffset(Theme.Finger, Theme.Finger),
				BackgroundTransparency = 1,
				FontFace = Theme.Bold,
				TextColor3 = Theme.Words,
				TextSize = 22,
				Text = "X",
				Activated = function()
					Module.IsOpen(false)
				end,
			} :: any),
			create("ScrollingFrame")({
				Name = "Rows",
				Position = UDim2.fromOffset(INSET, 4 + Theme.Finger),
				Size = UDim2.new(1, -2 * INSET, 1, -Theme.Finger - 4 - INSET),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollingEnabled = function()
					return not isSliding()
				end,
				ScrollBarThickness = SCROLL_BAR,
				VerticalScrollBarInset = Enum.ScrollBarInset.None,
				create("UIPadding")({ PaddingRight = UDim.new(0, SCROLL_BAR + GAP) }),
				create("UIListLayout")({
					Padding = UDim.new(0, GAP),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				rows(),
			} :: any),
		} :: any),
	}
end

return Module
