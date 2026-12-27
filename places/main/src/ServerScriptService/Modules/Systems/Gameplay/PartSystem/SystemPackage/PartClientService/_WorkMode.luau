--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const RightTrigger = require("@game/ServerScriptService/Modules/Utilities/RightTrigger")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Feedback = require("./_Feedback")
const FitRules = require("../FitRules")
const HudState = require("./_HudState")
const Inputs = require("./_Inputs")
const LookAround = require("./_LookAround")
const PartSharedService = require("../PartSharedService")
const PartWorld = require("./_PartWorld")
const Targets = require("./_Targets")
const TightenAll = require("./_TightenAll")
const Turning = require("./_Turning")
const WorkCamera = require("./_WorkCamera")

const create = Vide.create

--[[
	Work mode: the close camera on one spot of the car, and what the player
	presses there. Targets shows the bolts, and Turning turns them.
]]
local Module = {}

const RENDER_STEP = "PartWorkMode"
const TRIGGER_TAKER = "WorkMode"

-- Slots of one car that are worked on together.
export type Spot = {
	CarUid: string,
	SlotIds: { string },
}

local spot: Spot = { CarUid = "", SlotIds = {} }
-- Whether everything in this spot was tight when the player came, so they are
-- here to take it apart and want to know what comes off first
local wasTight = false
local camera: WorkCamera.WorkCamera? = nil
local onClose: () -> () = function() end
local gui: ScreenGui? = nil
-- Which trigger pressed last: 1 tightens, -1 loosens.
local trigger = 0

local function explain(refusal: Turning.Refusal, sign: number)
	if refusal == "Held" then
		Feedback:Refuse("Someone else has that bolt")
	elseif refusal == "AtEnd" then
		Feedback:Refuse(if sign > 0 then "That bolt is tight" else "That bolt is loose already")
	elseif refusal == "Busy" then
		Feedback:Refuse("One bolt at a time")
	else
		exhaustiveMatch(refusal)
	end
end

local function letGo()
	Targets:LetGo()
	Turning:LetGo()
end

local function press(target: Targets.Target, sign: number, input: InputObject?)
	letGo()
	local refusal: Turning.Refusal? = Turning:Press(target.Bolt, sign)
	if refusal then
		explain(refusal, sign)
	else
		Targets:Hold(target, input)
	end
end

-- A finger has one kind of press, so a switch on the screen says which way it
-- turns. The mouse has a button for each.
local function onPress(target: Targets.Target, input: InputObject)
	if input.UserInputType == Enum.UserInputType.Touch then
		press(target, if HudState.Way() == "Loosen" then -1 else 1, input)
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		press(target, 1, input)
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		press(target, -1, input)
	end
end

local function onScroll(target: Targets.Target, sign: number)
	Targets:LetGo()
	local refusal: Turning.Refusal? = Turning:Scroll(target.Bolt, sign)
	if refusal then
		explain(refusal, sign)
	end
end

local function pullTrigger(sign: number)
	local target = Targets:Selected()
	if target then
		trigger = sign
		press(target, sign, nil)
	end
end

-- The other trigger may have taken over by now.
local function releaseTrigger(sign: number)
	if trigger == sign then
		letGo()
	end
end

local function onInputEnded(input: InputObject)
	if Targets:IsHeldBy(input) then
		letGo()
	end
	if TightenAll:IsHeldBy(input) and TightenAll:LetGo() then
		TightenAll:Explain()
	end
end

local function onStep(key: string, step: number)
	Targets:Kick(key)
	Feedback:Click(step)
	if step == Bolting.StepsPerBolt then
		Feedback:Tight()
	end
end

local function isAllTight(carParts: { PartWorld.CarPart }): boolean
	for _, carPart in carParts do
		local isHere = carPart.CarUid == spot.CarUid
			and carPart.SlotId ~= nil
			and table.find(spot.SlotIds, carPart.SlotId) ~= nil
		if isHere and Bolting.score(carPart.Bolts) < 1 then
			return false
		end
	end
	return true
end

-- The parts in this spot that nothing sits on, whose bolts are free. The
-- second value says which part here is under another one, or "".
local function findOpen(
	carParts: { PartWorld.CarPart },
	cars: { PartWorld.Car }
): ({ PartWorld.CarPart }, string)
	local open, blocked = {}, ""
	for _, car in cars do
		for _, carPart in carParts do
			local slotId = carPart.SlotId
			local isHere = car.Uid == spot.CarUid and carPart.CarUid == spot.CarUid
			if not isHere or slotId == nil or not table.find(spot.SlotIds, slotId) then
				continue
			end
			local onTop = FitRules.sitsOn(slotId, car.IsFilled)[1]
			local name = PartSharedService:ShortSlotName(slotId)
			if car.IsHeld(slotId) then
				blocked = `{name}: the car stands on it`
			elseif onTop then
				local first = string.lower(PartSharedService:ShortSlotName(onTop))
				if wasTight then
					blocked = `{name}: the {first} comes off first`
				end
			else
				table.insert(open, carPart)
			end
		end
	end
	return open, blocked
end

-- The way from this spot to the camera's first place, if the game set one.
local function viewOf(cars: { PartWorld.Car }): Vector3?
	for _, car in cars do
		for _, point in car.Slots do
			if car.Uid == spot.CarUid and table.find(spot.SlotIds, point.Name) then
				local view = PartSharedService:ViewOf(point)
				if view then
					return view
				end
			end
		end
	end
	return nil
end

local function step(dt: number)
	local current = camera
	if current == nil then
		return
	end
	debug.profilebegin("PartWorkMode")
	local now = os.clock()
	LookAround:Step(dt)
	current:Step(dt, Targets:Lower())
	if TightenAll:Step(now) then
		letGo()
		Turning:TightenAll(Targets:Bolts())
	end
	local refusal: Turning.Refusal? = Turning:Step(now)
	if refusal then
		Targets:LetGo()
		explain(refusal, 1)
	end
	Targets:Step(now, dt)
	if Screen.isGamepad() then
		Targets:SelectOne()
	end
	debug.profileend()
end

local function newLayer(name: string, order: number): Frame
	return create("Frame")({
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = order,
	}) :: Frame
end

local function buildGui(playerGui: Instance)
	local empty = create("TextButton")({
		Name = "EmptySpace",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Selectable = false,
		Text = "",
	}) :: TextButton
	local lines, rings = newLayer("Lines", 2), newLayer("Rings", 3)
	local layers: { Instance } = { empty, lines, rings }
	LookAround:SetUp(empty)
	Targets:SetUp(rings, lines, { Press = onPress, Scroll = onScroll })
	gui = create("ScreenGui")({
		Name = "BoltRings",
		ResetOnSpawn = false,
		DisplayOrder = 4,
		-- The space WorldToViewportPoint answers in, so a bolt's place on the
		-- screen is its ring's place. On a phone with a notch, None would not
		-- be.
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
		Parent = playerGui,
		layers,
	}) :: ScreenGui
end

--[[
	Builds what Work mode shows, once, in this PlayerGui.
]]
function Module:SetUp(playerGui: Instance)
	buildGui(playerGui)
	Turning:Listen(onStep)
	UserInputService.InputEnded:Connect(onInputEnded)
	UserInputService.WindowFocusReleased:Connect(function()
		letGo()
		TightenAll:LetGo()
	end)
	local actions = Inputs:Actions()
	actions.Tighten.Pressed:Connect(function()
		pullTrigger(1)
	end)
	actions.Loosen.Pressed:Connect(function()
		pullTrigger(-1)
	end)
	actions.Tighten.Released:Connect(function()
		releaseTrigger(1)
	end)
	actions.Loosen.Released:Connect(function()
		releaseTrigger(-1)
	end)
end

function Module:IsOpen(): boolean
	return camera ~= nil
end

--[[
	Shows the bolts that are free now, from the parts and cars near the player.
	Gives the parts they hold.
]]
function Module:Refresh(
	carParts: { PartWorld.CarPart },
	cars: { PartWorld.Car }
): { PartWorld.CarPart }
	local open, blocked = findOpen(carParts, cars)
	HudState.Blocked(blocked)
	Targets:Show(open)
	return open
end

--[[
	Opens Work mode on a spot of a car. closed is called when it ends, whoever
	ended it. Gives false when there is no bolt to work on.
]]
function Module:Open(
	newSpot: Spot,
	carParts: { PartWorld.CarPart },
	cars: { PartWorld.Car },
	closed: () -> ()
): boolean
	self:Close()
	spot = newSpot
	wasTight = isAllTight(carParts)
	self:Refresh(carParts, cars)
	local middle, out, widest = Targets:Measure()
	if middle == nil then
		Targets:Clear()
		return false
	end
	onClose = closed
	camera = WorkCamera.new(middle, out, 2.6 + widest * 4, viewOf(cars))
	LookAround:Use(camera)
	RightTrigger:Take(TRIGGER_TAKER)
	if gui then
		gui.Enabled = true
	end
	-- Not one of the scheduler's loops: the camera and the rings have to be in
	-- place before the frame is drawn, and the scheduler runs after that.
	RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, step)
	return true
end

function Module:Close()
	local current = camera
	if current == nil then
		return
	end
	camera = nil
	RunService:UnbindFromRenderStep(RENDER_STEP)
	LookAround:Use(nil)
	RightTrigger:GiveBack(TRIGGER_TAKER)
	Targets:Clear()
	TightenAll:LetGo()
	HudState.IsTighteningAll(false)
	current:Close()
	if gui then
		gui.Enabled = false
	end
	GuiService.SelectedObject = nil
	onClose()
end

return Module
