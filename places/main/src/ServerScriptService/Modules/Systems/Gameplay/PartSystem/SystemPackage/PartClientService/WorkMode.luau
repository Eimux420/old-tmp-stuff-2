--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")
const Workspace = game:GetService("Workspace")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)

const BoltRing = require("./BoltRing")
const Feedback = require("./Feedback")
const FitRules = require("../FitRules")
const Hud = require("./Hud")
const Inputs = require("./Inputs")
const PartConfig = require("../PartConfig")
const PartSharedService = require("../PartSharedService")
const PartWorld = require("./PartWorld")
const RingLayout = require("../RingLayout")
const WorkCamera = require("./WorkCamera")

--[[
	Work mode: the close camera on one spot of the car, with a ring for every
	bolt there. Holding a ring turns its bolt. The turn shows at once, timed by
	the same rules the server uses, and the server's answer wins in the end
	(file 04, section 7.3).
]]

const RENDER_STEP = "PartWorkMode"

-- A ring's width: this part of the screen's shorter side, within limits. The
-- smallest is a little more than the 48 pixels a finger needs.
const RING_SHARE = 0.105
const SMALLEST, LARGEST = 54, 82
-- The gap between two rings' middles, in ring widths.
const RING_GAP = 1.12
-- How much a held ring grows. A finger covers more of it than a mouse.
const TOUCH_GROWTH, OTHER_GROWTH = 1.7, 1.15
-- Pixels between the rings and the edges of the screen, where the buttons are.
const EDGE_TOP, EDGE_BOTTOM, EDGE_SIDE = 70, 86, 16

-- How long the client keeps to its own answer after a turn, in seconds. The
-- server's comes a message there and back later.
const GUESS_TIME = 1
-- Part of a step before the end of a scrolled turn when the client lets go.
-- Later notches still join in until then, and the server hears it in time.
const SCROLL_LEAD = 0.5

-- A drag across the whole screen turns the camera this far, in radians.
const DRAG_TURN = 2.6
-- The keys and the stick turn this far in a second, and zoom this fast.
const KEY_TURN = 1.8
const KEY_ZOOM = 1.6

type Target = {
	Key: string,
	Item: PartWorld.Item,
	SlotId: string,
	Bolt: number,
	Point: Attachment,
	Ring: BoltRing.BoltRing,
	IsTight: boolean,
}

type Held = {
	Target: Target,
	Turn: Bolting.Turn,
	Input: InputObject?, -- nil for a gamepad's trigger
}

-- A turn that runs for as many steps as the wheel was scrolled.
type Scrolled = {
	Target: Target,
	Turn: Bolting.Turn,
	Wanted: number,
	IsStopped: boolean,
}

type Guess = {
	Step: number,
	Until: number,
}

local Module = {}

const localPlayer = Players.LocalPlayer

local camera: WorkCamera.WorkCamera? = nil
local carUid = ""
local slotIds: { string } = {}
local onClose: () -> () = function() end

local gui: ScreenGui? = nil
local ringLayer: Frame? = nil
local lineLayer: Frame? = nil

local targets: { Target } = {}
local targetsKey = ""
local ringWidth = SMALLEST
local queue: Bolting.Queue = {}
const guesses: { [string]: Guess } = {}
local held: Held? = nil
local scrolled: Scrolled? = nil
-- Where each finger on empty space is, and the mouse while it drags.
const fingers: { [InputObject]: Vector3 } = {}
local mouseDrag: Vector3? = nil

-- Used again every frame.
const boltPlaces: { Vector2 } = {}
const ringPlaces: { Vector2 } = {}
const inView: { Target } = {}

function Module.isOpen(): boolean
	return camera ~= nil
end

local function boltKey(uid: string, bolt: number): string
	return `{uid}:{bolt}`
end

local function findTarget(uid: string, bolt: number): Target?
	local key = boltKey(uid, bolt)
	for _, target in targets do
		if target.Key == key then
			return target
		end
	end
	return nil
end

-- The bolts as the server last said.
local function serverBolts(item: PartWorld.Item): string
	local bolts = item.Model:GetAttribute("Bolts")
	return if typeof(bolts) == "string" then bolts else item.Bolts
end

-- How far a bolt shows, from 0 to 8: this player's own turn first, then what
-- it came to, then what the server says.
local function levelOf(target: Target, now: number): number
	for index = #queue, 1, -1 do
		local job = queue[index]
		local isThis = job.Uid == target.Item.Uid and job.Bolt == target.Bolt
		if isThis and (index == 1 or now >= job.Turn.StartsAt) then
			return job.Turn.From + job.Turn.Sign * Bolting.progress(job.Turn, now)
		end
	end
	local bolts = serverBolts(target.Item)
	local step = if target.Bolt <= #bolts then Bolting.stepOf(bolts, target.Bolt) else 0
	local guess = guesses[target.Key]
	if guess == nil then
		return step
	elseif guess.Step == step or now > guess.Until then
		guesses[target.Key] = nil
		return step
	end
	return guess.Step
end

local function send(target: Target, mode: string)
	NetClientService:Fire("Bolt", carUid, target.SlotId, target.Bolt, mode)
end

local function say(text: string)
	Hud.Message(text)
	task.delay(1.6, function()
		if Hud.Message() == text then
			Hud.Message("")
		end
	end)
end

-- Starts turning a bolt, when it can turn that way.
local function startTurn(target: Target, sign: number): Bolting.Turn?
	local turner = PartWorld.turnerOf(target.Item, target.Bolt)
	if turner ~= nil and turner ~= localPlayer.UserId then
		say("Someone else has that bolt")
		Feedback.denied()
		return nil
	end
	local tool = PartConfig.ToolById[Hud.Tool()]
	if tool == nil then
		return nil
	end
	local seconds = tool.BoltSeconds * (if sign < 0 then PartConfig.LOOSEN_FACTOR else 1)
	local now = os.clock()
	local step = math.round(levelOf(target, now))
	local turn = Bolting.push(queue, target.Item.Uid, target.Bolt, step, sign, seconds, now)
	if turn then
		send(target, if sign > 0 then PartSharedService.TIGHTEN else PartSharedService.LOOSEN)
	end
	return turn
end

-- Ends a turn after this many steps, unless it ends by then anyway.
local function stopTurn(target: Target, turn: Bolting.Turn, steps: number, now: number)
	if now < Bolting.endsAt(turn) and steps < turn.Steps then
		Bolting.stopAfter(turn, steps, now)
		send(target, PartSharedService:StopMode(steps))
	end
end

local function letGo()
	local current = held
	if current == nil then
		return
	end
	held = nil
	current.Target.Ring:Hold(1)
	local now = os.clock()
	stopTurn(current.Target, current.Turn, Bolting.letGo(current.Turn, now), now)
end

local function press(target: Target, sign: number, input: InputObject?)
	letGo()
	local turn = startTurn(target, sign)
	if turn == nil then
		return
	end
	held = { Target = target, Turn = turn, Input = input }
	local isFinger = input ~= nil and input.UserInputType == Enum.UserInputType.Touch
	target.Ring:Hold(if isFinger then TOUCH_GROWTH else OTHER_GROWTH)
end

-- One notch of the scroll wheel is one step. Quick notches add up, and the
-- bolt follows at the tool's speed.
local function scroll(target: Target, sign: number)
	local current = scrolled
	if
		current
		and not current.IsStopped
		and current.Target == target
		and current.Turn.Sign == sign
		and os.clock() < Bolting.endsAt(current.Turn)
	then
		current.Wanted += 1
		return
	end
	local turn = startTurn(target, sign)
	if turn then
		scrolled = { Target = target, Turn = turn, Wanted = 1, IsStopped = false }
	end
end

local function finishScroll(now: number)
	local current = scrolled
	if current == nil or current.IsStopped then
		return
	end
	if Bolting.progress(current.Turn, now) >= current.Wanted - SCROLL_LEAD then
		current.IsStopped = true
		stopTurn(current.Target, current.Turn, current.Wanted, now)
	end
end

local function onMoved(job: Bolting.Job, step: number)
	local target = findTarget(job.Uid, job.Bolt)
	if target then
		target.Ring:Kick()
	end
	if step == Bolting.STEPS then
		Feedback.tight()
	else
		Feedback.click(step)
	end
end

local function onEnded(job: Bolting.Job)
	guesses[boltKey(job.Uid, job.Bolt)] = {
		Step = job.Turn.From + job.Turn.Sign * job.Turn.Steps,
		Until = os.clock() + GUESS_TIME,
	}
end

local function connectRing(target: Target)
	local button = target.Ring.Button
	button.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch then
			press(target, if Hud.IsLoosening() then -1 else 1, input)
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			press(target, 1, input)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			press(target, -1, input)
		end
	end)
	button.MouseWheelForward:Connect(function()
		scroll(target, 1)
	end)
	button.MouseWheelBackward:Connect(function()
		scroll(target, -1)
	end)
end

local function clearTargets()
	letGo()
	scrolled = nil
	for _, target in targets do
		target.Ring:Destroy()
	end
	table.clear(targets)
end

-- The parts in this spot that nothing sits on: their bolts are free.
local function findOpenItems(): { PartWorld.Item }
	local items = PartWorld.items()
	local open = {}
	for _, car in PartWorld.cars(items) do
		if car.Uid == carUid then
			for _, item in items do
				if
					item.CarUid == carUid
					and item.SlotId
					and table.find(slotIds, item.SlotId)
					and #FitRules.sitsOn(item.SlotId, car.IsFilled) == 0
				then
					table.insert(open, item)
				end
			end
		end
	end
	return open
end

local function resizeRings()
	local view = Workspace.CurrentCamera.ViewportSize
	ringWidth = math.round(math.clamp(math.min(view.X, view.Y) * RING_SHARE, SMALLEST, LARGEST))
	for _, target in targets do
		target.Ring:Resize(ringWidth)
	end
end

--[[
	Looks at the parts in this spot again, and makes new rings when they are
	not the same ones. Gives the open parts.
]]
function Module.refresh(): { PartWorld.Item }
	local open = findOpenItems()
	local uids = {}
	for _, item in open do
		table.insert(uids, item.Uid)
	end
	table.sort(uids)
	local key = table.concat(uids, ",")
	local rings, lines = ringLayer, lineLayer
	if key == targetsKey or rings == nil or lines == nil then
		return open
	end
	targetsKey = key
	clearTargets()
	for _, item in open do
		local sizes = FitRules.boltSizes(item.Type)
		for bolt, point in PartWorld.boltPoints(item) do
			local target: Target = {
				Key = boltKey(item.Uid, bolt),
				Item = item,
				SlotId = item.SlotId or "",
				Bolt = bolt,
				Point = point,
				Ring = BoltRing.new(rings, lines, sizes[bolt]),
				IsTight = false,
			}
			connectRing(target)
			table.insert(targets, target)
		end
	end
	resizeRings()
	if Inputs.isGamepad() and targets[1] then
		GuiService.SelectedObject = targets[1].Ring.Button
	end
	return open
end

local function placeRings(now: number)
	local view = Workspace.CurrentCamera
	table.clear(boltPlaces)
	table.clear(inView)
	for _, target in targets do
		local at = target.Point.WorldPosition
		local place, isOnScreen = view:WorldToViewportPoint(at)
		local toCamera = view.CFrame.Position - at
		-- A bolt that looks away from the camera is behind its part.
		local isFacing = target.Point.WorldCFrame.LookVector:Dot(toCamera) > 0
		local isShown = isOnScreen and isFacing
		target.Ring.Button.Visible = isShown
		if isShown then
			table.insert(inView, target)
			table.insert(boltPlaces, Vector2.new(place.X, place.Y))
		else
			target.Ring.Line.Visible = false
			target.Ring.Dot.Visible = false
		end
	end
	local size = view.ViewportSize
	local half = ringWidth / 2
	RingLayout.spread(
		boltPlaces,
		ringWidth * RING_GAP,
		Vector2.new(EDGE_SIDE + half, EDGE_TOP + half),
		Vector2.new(size.X - EDGE_SIDE - half, size.Y - EDGE_BOTTOM - half),
		ringPlaces
	)
	for index, target in inView do
		local ring = target.Ring
		ring:Place(ringPlaces[index], boltPlaces[index], ringWidth)
		ring:Show(levelOf(target, now))
	end
end

-- The camera's keys and stick.
local function readKeys(current: WorkCamera.WorkCamera, dt: number)
	local orbit = Inputs.Orbit:GetState()
	if typeof(orbit) == "Vector2" and orbit.Magnitude > 0.05 then
		current:Turn(orbit.X * KEY_TURN * dt, orbit.Y * KEY_TURN * dt)
	end
	local zoom = Inputs.Zoom:GetState()
	if typeof(zoom) == "number" and zoom ~= 0 then
		current:Zoom(KEY_ZOOM ^ (-zoom * dt))
	end
end

local function step(dt: number)
	local current = camera
	if current == nil then
		return
	end
	debug.profilebegin("PartWorkMode")
	local now = os.clock()
	readKeys(current, dt)
	current:Step(dt)
	finishScroll(now)
	Bolting.run(queue, now, onMoved, onEnded)
	placeRings(now)
	debug.profileend()
end

local function countFingers(): (number, InputObject?)
	local count, other = 0, nil
	for finger in fingers do
		count += 1
		other = finger
	end
	return count, other
end

-- One finger on empty space turns the camera; two zoom it.
local function moveFinger(current: WorkCamera.WorkCamera, input: InputObject)
	local last = fingers[input]
	local count = countFingers()
	local turn = DRAG_TURN / Workspace.CurrentCamera.ViewportSize.X
	if count == 1 then
		local moved = input.Position - last
		current:Turn(-moved.X * turn, moved.Y * turn)
	else
		for other, place in fingers do
			if other ~= input then
				local before, after = (last - place).Magnitude, (input.Position - place).Magnitude
				if before > 1 and after > 1 then
					current:Zoom(before / after)
				end
				break
			end
		end
	end
	fingers[input] = input.Position
end

local function onInputChanged(input: InputObject)
	local current = camera
	if current == nil then
		return
	end
	if input.UserInputType == Enum.UserInputType.Touch and fingers[input] then
		moveFinger(current, input)
	elseif input.UserInputType == Enum.UserInputType.MouseMovement and mouseDrag then
		local turn = DRAG_TURN / Workspace.CurrentCamera.ViewportSize.X
		local moved = input.Position - mouseDrag
		mouseDrag = input.Position
		current:Turn(-moved.X * turn, moved.Y * turn)
	end
end

local function onInputEnded(input: InputObject)
	fingers[input] = nil
	local kind = input.UserInputType
	if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2 then
		mouseDrag = nil
	end
	local current = held
	if current and current.Input then
		-- Each finger has its own input for as long as it is down. The mouse
		-- has one for each button.
		if
			input == current.Input
			or (kind ~= Enum.UserInputType.Touch and kind == current.Input.UserInputType)
		then
			letGo()
		end
	end
end

local function onBackdropPressed(input: InputObject)
	local kind = input.UserInputType
	if kind == Enum.UserInputType.Touch then
		fingers[input] = input.Position
	elseif kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2 then
		mouseDrag = input.Position
	end
end

local function layer(name: string, parent: Instance, order: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.ZIndex = order
	frame.Parent = parent
	return frame
end

local function buildGui(): ScreenGui
	local new = Instance.new("ScreenGui")
	new.Name = "BoltRings"
	new.ResetOnSpawn = false
	new.DisplayOrder = 4
	-- The space WorldToViewportPoint answers in, so a bolt's place on the
	-- screen is its ring's place. On a phone with a notch, None would not be.
	new.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	new.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	new.Enabled = false
	local empty = Instance.new("TextButton")
	empty.Name = "Backdrop"
	empty.Size = UDim2.fromScale(1, 1)
	empty.BackgroundTransparency = 1
	empty.AutoButtonColor = false
	empty.Selectable = false
	empty.Text = ""
	empty.InputBegan:Connect(onBackdropPressed)
	empty.Parent = new
	lineLayer = layer("Lines", new, 2)
	ringLayer = layer("Rings", new, 3)
	new.Parent = localPlayer:WaitForChild("PlayerGui")
	return new
end

-- The ring the gamepad's stick is on.
local function selectedTarget(): Target?
	for _, target in targets do
		if target.Ring.Button == GuiService.SelectedObject then
			return target
		end
	end
	return targets[1]
end

local function pullTrigger(sign: number)
	local target = selectedTarget()
	if target then
		press(target, sign, nil)
	end
end

function Module.setUp()
	gui = buildGui()
	UserInputService.InputChanged:Connect(onInputChanged)
	UserInputService.InputEnded:Connect(onInputEnded)
	UserInputService.WindowFocusReleased:Connect(letGo)
	Inputs.Tighten.Pressed:Connect(function()
		pullTrigger(1)
	end)
	Inputs.Loosen.Pressed:Connect(function()
		pullTrigger(-1)
	end)
	Inputs.Tighten.Released:Connect(letGo)
	Inputs.Loosen.Released:Connect(letGo)
end

-- The middle of the open bolts, the way they look, and how wide apart they
-- are.
local function measure(): (Vector3?, Vector3, number)
	local middle, out = Vector3.zero, Vector3.zero
	for _, target in targets do
		middle += target.Point.WorldPosition
		out += target.Point.WorldCFrame.LookVector
	end
	if #targets == 0 then
		return nil, out, 0
	end
	middle /= #targets
	local widest = 0
	for _, target in targets do
		widest = math.max(widest, (target.Point.WorldPosition - middle).Magnitude)
	end
	return middle, out, widest
end

--[[
	Opens Work mode on some slots of a car. closed is called when it ends,
	whoever ended it. Gives false when there is no bolt to work on.
]]
function Module.open(newCarUid: string, newSlotIds: { string }, closed: () -> ()): boolean
	Module.close()
	carUid = newCarUid
	slotIds = newSlotIds
	targetsKey = ""
	Module.refresh()
	local middle, out, widest = measure()
	if middle == nil then
		clearTargets()
		return false
	end
	onClose = closed
	camera = WorkCamera.open(middle, out, 2.6 + widest * 4)
	if gui then
		gui.Enabled = true
	end
	RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, step)
	return true
end

function Module.close()
	local current = camera
	if current == nil then
		return
	end
	clearTargets()
	camera = nil
	targetsKey = ""
	table.clear(fingers)
	mouseDrag = nil
	RunService:UnbindFromRenderStep(RENDER_STEP)
	current:Close()
	if gui then
		gui.Enabled = false
	end
	GuiService.SelectedObject = nil
	onClose()
end

return Module
