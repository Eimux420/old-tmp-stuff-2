--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Captions = require("@self/Captions")
const ColdStartTest = require("./ColdStartTest")
const Controls = require("@self/Controls")
const Drag = require("@self/Drag")
const EngineClientService = require("../SystemPackage/EngineClientService")
const Inputs = require("@self/Inputs")
const Screen = require("@self/Screen")
const Seating = require("@self/Seating")
const TestPanel = require("@self/TestPanel")

type Engine = EngineClientService.Engine
type Follower = EngineClientService.Follower
type Moment = EngineClientService.Moment

-- How far one press moves the choke.
const CHOKE_A_KEY_PRESS = 25
const CHOKE_A_PAD_PRESS = 10

--[[
	The driver's screen: while this player sits in a van's seat they get its
	choke, Start and gas, on the screen and on keys.
]]
local Module = {}

local inputs: Inputs.Inputs
local isSeated = Vide.source(false)
local isStartDown = false
local isChokeDragged = false
local lastMoment: Moment? = nil

local function setStart(isDown: boolean)
	if isDown then
		isStartDown = EngineClientService:PressStart()
	else
		isStartDown = false
		EngineClientService:ReleaseStart()
	end
end

local function moveChoke(by: number)
	local engine = EngineClientService:GetDriven()
	if engine ~= nil then
		EngineClientService:SetChoke(math.clamp(engine.State.Choke + by, 0, 100))
	end
end

local function isShiftDown(): boolean
	return UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
		or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
end

-- Lets go of all the driver holds, and leaves the keys off. Turning them off
-- does not let go of the buttons on the screen, so Drag does that.
local function letGo()
	Drag.letGo()
	inputs.Context.Enabled = false
	setStart(false)
	EngineClientService:SetThrottle(0)
end

-- What comes up in another window, behind Roblox's menu or on a gamepad that
-- goes away can go unheard here. The starter would turn until the battery is
-- empty.
local function letGoInSeat()
	if inputs.Context.Enabled then
		letGo()
		inputs.Context.Enabled = true
	end
end

local function connectInputs()
	inputs.Crank.Pressed:Connect(function()
		setStart(not (TestPanel.IsTapStart() and isStartDown))
	end)
	inputs.Crank.Released:Connect(function()
		if not TestPanel.IsTapStart() then
			setStart(false)
		end
	end)
	inputs.ChokeKey.Pressed:Connect(function()
		moveChoke(if isShiftDown() then -CHOKE_A_KEY_PRESS else CHOKE_A_KEY_PRESS)
	end)
	inputs.ChokePad.StateChanged:Connect(function(direction: number)
		if direction ~= 0 then
			moveChoke(CHOKE_A_PAD_PRESS * math.sign(direction))
		end
	end)
	inputs.Throttle.StateChanged:Connect(function(throttle: number)
		EngineClientService:SetThrottle(throttle)
	end)
	inputs.GetOut.Pressed:Connect(Seating.getOut)
	inputs.View.Pressed:Connect(Seating.switchView)

	UserInputService.WindowFocusReleased:Connect(letGoInSeat)
	UserInputService.GamepadDisconnected:Connect(letGoInSeat)
	GuiService.MenuOpened:Connect(letGoInSeat)
end

local function sitDown(engine: Engine)
	isStartDown = false
	isChokeDragged = false
	lastMoment = nil
	Controls.Caption(Captions.onSitting(engine, Screen.isTouch()))
	Seating.sit(engine.Seat)
	inputs.Context.Enabled = true
	isSeated(true)
end

local function getUp()
	isSeated(false)
	TestPanel.IsOpen(false)
	letGo()
	Seating.leave()
end

local function show(engine: Engine)
	local state, readings = engine.State, engine.Readings
	if isChokeDragged then
		-- Dragging to where the slider was last let go changes no state, so the
		-- value is read here and not from an event.
		isChokeDragged = false
		EngineClientService:SetChoke(math.round(100 * inputs.ChokeSlider:GetState()))
	end
	if isStartDown and state.Phase == "Running" and TestPanel.IsTapStart() then
		setStart(false)
	end

	Controls.Choke(state.Choke)
	Controls.Throttle(engine.Throttle)
	Controls.CanStop(EngineClientService:CanStop())
	-- Start springs back once the engine catches.
	Controls.IsStartHeld(isStartDown and state.Phase ~= "Running")
	Controls.BatteryLight(readings.BatteryLight)
	Controls.ChokeArrow(readings.ChokeArrow)
	Controls.FuelLight(readings.FuelLight)
	if TestPanel.IsOpen() then
		TestPanel.show(engine)
	end
end

local function followEngine(engine: Engine): Follower
	local wasDriven = false
	return {
		Step = function()
			if engine.IsDriven ~= wasDriven then
				wasDriven = engine.IsDriven
				if wasDriven then
					sitDown(engine)
				else
					getUp()
				end
			end
			if wasDriven then
				show(engine)
			end
		end,
		Happen = function(moment: Moment)
			if not wasDriven then
				return
			end
			if moment == "Renew" then
				isStartDown = false
			end
			local caption = Captions.of(moment, lastMoment, engine, Screen.isTouch())
			lastMoment = moment
			if caption ~= nil then
				Controls.Caption(caption)
			end
		end,
		Destroy = function()
			if wasDriven then
				getUp()
			end
		end,
	}
end

local function app(): Instance
	return Vide.create("ScreenGui")({
		Name = "ColdStart",
		Enabled = isSeated,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Vide.create("UIScale")({ Scale = Screen.scale }),
		Controls.new({
			DragChoke = function(share: number)
				inputs.Screen.Choke:Fire(share)
				isChokeDragged = true
			end,
			HoldStart = function(isHeld: boolean)
				inputs.Screen.Crank:Fire(isHeld)
			end,
			PressGas = function(throttle: number)
				inputs.Screen.Throttle:Fire(throttle)
			end,
			GetOut = Seating.getOut,
			SwitchView = Seating.switchView,
		}),
		if ColdStartTest.isTester(Players.LocalPlayer) then TestPanel.new() else {},
	} :: any)
end

function Module:Init()
	Vide.strict = RunService:IsStudio()
	inputs = Inputs.new()
	connectInputs()
	EngineClientService:Follow(followEngine)
end

function Module:Start()
	task.spawn(function()
		Vide.mount(app, Players.LocalPlayer:WaitForChild("PlayerGui"))
	end)
end

return Module
