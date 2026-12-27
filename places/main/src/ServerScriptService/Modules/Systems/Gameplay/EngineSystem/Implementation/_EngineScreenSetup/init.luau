--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const BigPrompt = require("@self/BigPrompt")
const Captions = require("@self/Captions")
const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const Controls = require("@self/Controls")
const Drag = require("@self/Drag")
const EngineClientService = require("../SystemPackage/EngineClientService")
const FuelRules = require("../SystemPackage/FuelRules")
const Headlights = require("./Headlights")
const Heater = require("./Heater")
const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const SteerControl = require("./SteerControl")
const Inputs = require("@self/Inputs")
const RearLamps = require("./RearLamps")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const StartingSet = require("./StartingSet")
const Units =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/Units")
const Widgets = require("@self/Widgets")
const VehicleClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleClientService"
)
const addTestButtons = require("@self/addTestButtons")

type Engine = EngineClientService.Engine
type Follower = EngineClientService.Follower
type Moment = EngineClientService.Moment

-- How far one press moves the choke.
const CHOKE_A_KEY_PRESS = 25
const CHOKE_A_PAD_PRESS = 10
const KMH_PER_STUD = Units.MetresPerStud * 3.6
-- Seconds until the server hears again what the lamps at the back show. One
-- message that got lost would leave them wrong for a whole drive.
const REAR_PAUSE = 1
-- What a driver reads whose tank runs dry on the road. From this speed on, in km/h,
-- the starting set isn't there to say it.
const DRY_WARNING = "van-dry"
const DRY = "Out of petrol. Let the van roll to the side"
const ROLLING = 3
-- What they read when the lamp of the tank lights up, once for each time at the wheel
const LOW_WARNING = "van-low"
const LOW = "Petrol is low. Mirja's shop has a pump"
const LOW_SECONDS = 6

--[[
	What a driver needs to start a cold engine: its choke and Start, and the lights
	and the heater of the van, on the driving screen and on keys. The driving asks
	here whether the engine runs.
]]
local Module = {}

local inputs: Inputs.Inputs
-- Whether this player sits at the wheel of a car whose engine can be off
const isSeated = Vide.source(false)
const isStarting = Vide.source(false)
const hasLights = Vide.source(false)
const isHeaterHigh = Vide.source(false)
local set = StartingSet.new(true)
local isStartDown = false
-- What the server heard last about the steering, and of which van
local sentSteer: { Model: Model?, Steer: number } = { Model = nil, Steer = 0 }
-- The same for the lamps at the back, and when that was
local sentRear: { Model: Model?, Doing: number, At: number } = { Model = nil, Doing = 0, At = 0 }
local isChokeDragged = false
local isChokeHeld = false
local lastMoment: Moment? = nil
-- What the choke's light said when the line of words last changed, and whether the
-- tank was empty
local saidArrow: ColdStart.ChokeArrow = "OK"
local saidEmpty = false
local isDryWarned = false
local isLowSaid = false
-- Somebody who runs to the van still holds Shift when they sit down, and doesn't
-- mean the choke with it.
local isShiftFromRunning = false
local buzz: HapticEffect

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
	if engine then
		EngineClientService:SetChoke(math.clamp(engine.State.Choke + by, 0, 100))
	end
end

local function switchLights()
	local engine = EngineClientService:GetDriven()
	if engine then
		local isOn = Headlights.isOn(engine.Model)
		EngineClientService:SendControl(Headlights.Control, if isOn then 0 else 1)
	end
end

local function switchHeater()
	local engine = EngineClientService:GetDriven()
	if engine then
		local isHigh = Heater.isHigh(engine.Model)
		EngineClientService:SendControl(Heater.Control, if isHigh then 0 else 1)
	end
end

-- C pushes the choke in with this.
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
end

-- A gamepad picks buttons on the screen with A and the D-pad, which are Start and
-- the choke here. So the keys rest while it does.
local function refreshKeys()
	local isOn = isSeated() and GuiService.SelectedObject == nil
	if inputs.Context.Enabled and not isOn then
		letGo()
	end
	inputs.Context.Enabled = isOn
end

-- What comes up in another window, behind Roblox's menu or on a gamepad that
-- goes away can go unheard here. The starter would turn until the battery is
-- empty.
local function letGoInSeat()
	if isSeated() then
		letGo()
		refreshKeys()
	end
end

local function connectInputs()
	inputs.Crank.Pressed:Connect(function()
		setStart(not (Controls.IsTapStart() and isStartDown))
	end)
	inputs.Crank.Released:Connect(function()
		if not Controls.IsTapStart() then
			setStart(false)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			isShiftFromRunning = false
		end
	end)
	inputs.ChokeKey.Pressed:Connect(function()
		local isIn = isShiftDown() and not isShiftFromRunning
		moveChoke(if isIn then -CHOKE_A_KEY_PRESS else CHOKE_A_KEY_PRESS)
	end)
	inputs.ChokePad.StateChanged:Connect(function(direction: number)
		if direction ~= 0 then
			moveChoke(CHOKE_A_PAD_PRESS * math.sign(direction))
		end
	end)
	inputs.Lights.Pressed:Connect(switchLights)
	inputs.Heater.Pressed:Connect(switchHeater)

	UserInputService.WindowFocusReleased:Connect(letGoInSeat)
	UserInputService.GamepadDisconnected:Connect(letGoInSeat)
	GuiService.MenuOpened:Connect(letGoInSeat)
	GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(refreshKeys)
end

local function warnDry(isDry: boolean)
	if isDry == isDryWarned then
		return
	end
	isDryWarned = isDry
	if isDry then
		HudClientService:EndWarning(LOW_WARNING)
		HudClientService:Warn(DRY_WARNING, "PullOver", DRY)
	else
		HudClientService:EndWarning(DRY_WARNING)
	end
end

local function sayLow(engine: Engine)
	local isLow = engine.Fuel > 0 and engine.Fuel <= FuelRules.Low
	if isLow and not isLowSaid and engine.State.Phase == "Running" then
		isLowSaid = true
		HudClientService:Warn(LOW_WARNING, "News", LOW, LOW_SECONDS)
	elseif engine.Fuel > FuelRules.Low then
		isLowSaid = false
	end
end

local function sitDown(engine: Engine)
	isStartDown = false
	isLowSaid = false
	isChokeDragged = false
	isChokeHeld = false
	lastMoment = nil
	set = StartingSet.new(engine.State.Phase == "Running")
	isShiftFromRunning = isShiftDown()
	saidArrow, saidEmpty = engine.Readings.ChokeArrow, engine.Fuel <= 0
	Controls.Caption(Captions.onSitting(engine, Screen.isTouch()))
	isSeated(true)
	refreshKeys()
end

local function getUp()
	isSeated(false)
	isStarting(false)
	warnDry(false)
	letGo()
end

local function getSpeed(model: Model): number
	local block = model.PrimaryPart
	return if block then block.AssemblyLinearVelocity.Magnitude * KMH_PER_STUD else 0
end

local function sendSteer(engine: Engine)
	local steer = SteerControl.round(VehicleClientService:GetSteer())
	if sentSteer.Model ~= engine.Model or sentSteer.Steer ~= steer then
		sentSteer = { Model = engine.Model, Steer = steer }
		EngineClientService:SendControl(SteerControl.Control, steer)
	end
end

local function sendRear(engine: Engine)
	local doing = RearLamps.read(VehicleClientService:GetBrake(), VehicleClientService:GetGear())
	local isNew = sentRear.Model ~= engine.Model or sentRear.Doing ~= doing
	if isNew or os.clock() - sentRear.At >= REAR_PAUSE then
		sentRear = { Model = engine.Model, Doing = doing, At = os.clock() }
		EngineClientService:SendControl(RearLamps.Control, doing)
	end
end

local function show(engine: Engine, dt: number)
	local state, readings = engine.State, engine.Readings
	local speed, isEmpty = getSpeed(engine.Model), engine.Fuel <= 0
	if isChokeDragged then
		-- Dragging to where the slider was last let go changes no state, so the
		-- value is read here and not from an event.
		isChokeDragged = false
		EngineClientService:SetChoke(math.round(100 * inputs.ChokeSlider:GetState()))
	end
	if isStartDown and state.Phase == "Running" and Controls.IsTapStart() then
		setStart(false)
	end
	EngineClientService:SetThrottle(VehicleClientService:GetThrottle())
	sendSteer(engine)
	sendRear(engine)

	set = StartingSet.step(set, {
		IsRunning = state.Phase == "Running",
		Speed = speed,
		IsTouched = isStartDown or isChokeHeld,
	}, dt)
	isStarting(set.IsStarting)
	warnDry(isEmpty and speed >= ROLLING)
	sayLow(engine)
	hasLights(Headlights.isOn(engine.Model))
	isHeaterHigh(Heater.isHigh(engine.Model))

	Controls.Choke(state.Choke)
	Controls.CanStop(EngineClientService:CanStop())
	-- Start springs back once the engine catches.
	Controls.IsStartHeld(isStartDown and state.Phase ~= "Running")
	Controls.BatteryLight(readings.BatteryLight)
	Controls.ChokeArrow(readings.ChokeArrow)
	if readings.ChokeArrow ~= saidArrow or isEmpty ~= saidEmpty then
		saidArrow, saidEmpty = readings.ChokeArrow, isEmpty
		local line = Captions.onChange(engine, Screen.isTouch())
		if line then
			Controls.Caption(line)
		end
	end
	Controls.FuelLight(readings.FuelLight)
	Controls.IsTankEmpty(isEmpty)
	Controls.BigPrompt(BigPrompt.write(engine, {
		Choke = Widgets.keyHint("C", "D-pad"),
		Start = Widgets.keyHint("F", "A", "Cross"),
	}))
end

local function followEngine(engine: Engine): Follower
	local wasDriven = false
	return {
		Step = function(dt: number)
			if engine.IsDriven ~= wasDriven then
				wasDriven = engine.IsDriven
				if wasDriven then
					sitDown(engine)
				else
					getUp()
				end
			end
			if wasDriven then
				show(engine, dt)
			end
		end,
		Happen = function(moment: Moment)
			if not wasDriven then
				return
			end
			if moment == "Renew" then
				isStartDown = false
			elseif moment == "Catch" then
				buzz:Play()
			end
			local caption = Captions.of(moment, lastMoment, engine, Screen.isTouch())
			lastMoment = moment
			saidArrow, saidEmpty = engine.Readings.ChokeArrow, engine.Fuel <= 0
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

local function holdStart(isHeld: boolean)
	if inputs.Context.Enabled then
		inputs.Screen.Crank:Fire(isHeld)
	else
		-- A gamepad that picks buttons on the screen
		setStart(isHeld)
	end
end

local function isDriving(): boolean
	return isSeated() and not isStarting()
end

local function buttons(): { VehicleClientService.StarterButton }
	local list: { VehicleClientService.StarterButton } = {
		{
			-- Start is a big button until the van drives.
			Name = "Ignition",
			Icon = function()
				return if Controls.CanStop() then "Stop" else "Tighten"
			end,
			Text = function()
				return if Controls.CanStop() then "Stop" else "Start"
			end,
			Keys = { Key = Enum.KeyCode.F, PadKey = Enum.KeyCode.ButtonA },
			LayoutOrder = -2,
			IsShown = isDriving,
			Press = function(input: InputObject)
				Drag.hold(input, function()
					holdStart(true)
				end, function()
					holdStart(false)
				end)
			end,
		},
		{
			Name = "Lights",
			Icon = "Lights",
			Text = function()
				return "Lights"
			end,
			Keys = { Key = Enum.KeyCode.L, PadKey = Enum.KeyCode.DPadLeft },
			IsOn = hasLights,
			LayoutOrder = -1,
			IsShown = isSeated,
			Press = function(input: InputObject)
				Drag.hold(input, function() end, switchLights)
			end,
		},
		{
			-- The heater can do nothing before the engine runs.
			Name = "Heater",
			Icon = "Warm",
			Text = function()
				return "Heater"
			end,
			Keys = { Key = Enum.KeyCode.H },
			IsOn = isHeaterHigh,
			LayoutOrder = 0,
			IsShown = isDriving,
			Press = function(input: InputObject)
				Drag.hold(input, function() end, switchHeater)
			end,
		},
	}
	return list
end

local function build(gas: VehicleClientService.Gas): any
	return Vide.create("Frame")({
		Name = "ColdStart",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = isStarting,
		-- Above the pedals of the driving. Their pad is wider than the gas, and
		-- would take a thumb that comes down on Start.
		ZIndex = 2,
		Controls.new({
			DragChoke = function(share: number)
				inputs.Screen.Choke:Fire(share)
				isChokeDragged = true
			end,
			HoldChoke = function(isHeld: boolean)
				isChokeHeld = isHeld
			end,
			HoldStart = holdStart,
			PressGas = function(throttle: number)
				VehicleClientService:PressGas(throttle)
			end,
		}, gas),
	} :: any)
end

function Module:Init()
	Vide.strict = RunService:IsStudio()
	addTestButtons()
	inputs = Inputs.new()
	connectInputs()
	buzz = Instance.new("HapticEffect")
	buzz.Name = "EngineCatches"
	buzz.Type = Enum.HapticEffectType.GameplayCollision
	buzz.Parent = workspace
	VehicleClientService:SetEngineReader(function(model: Model): boolean?
		return EngineClientService:IsPulling(model)
	end)
	EngineClientService:SetWheelReader(function(model: Model, throttle: number): number?
		return VehicleClientService:GetEngineRpm(model, throttle)
	end)
	VehicleClientService:SetStarter({
		IsStarting = isStarting,
		-- Each of these cars has the dials of _EngineViewSetup.
		HasSpeedDial = isSeated,
		Buttons = buttons(),
		Build = build,
	})
	-- Only the driver has the screen, and their camera can be anywhere.
	EngineClientService:Follow(math.huge, followEngine)
end

return Module
