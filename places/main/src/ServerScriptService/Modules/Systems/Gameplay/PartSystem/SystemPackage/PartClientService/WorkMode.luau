--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const BoltRing = require("./BoltRing")
const Feedback = require("./Feedback")
const FitRules = require("../FitRules")
const HandTool = require("./HandTool")
const Hud = require("./Hud")
const Inputs = require("./Inputs")
const LookAround = require("./LookAround")
const PartConfig = require("../PartConfig")
const PartSharedService = require("../PartSharedService")
const PartWorld = require("./PartWorld")
const RingLayout = require("../RingLayout")
const Screen = require("./Screen")
const Turning = require("./Turning")
const WorkCamera = require("./WorkCamera")

--[[
	Work mode: the close camera on one spot of the car, with a ring for every
	bolt there. It draws the rings and the tools, and tells Turning what is
	pressed.
]]

const RENDER_STEP = "PartWorkMode"

-- A ring's width: this part of the screen's shorter side, within limits. The
-- smallest is a little more than the 48 pixels a finger needs.
const RING_SHARE = 0.105
const SMALLEST, LARGEST = 54, 82
-- The gap between two rings' middles, in ring widths.
const RING_GAP = 1.12
-- How much a held ring grows.
const GROWTH = 1.15
-- A finger covers the ring it holds. So on touch the ring hops up from under
-- it, this many ring widths, and grows more.
const TOUCH_GROWTH = 1.6
const HOP = 1.5
const HOP_SPEED = 18
-- Pixels between the rings and the edges of the screen, at a scale of 1: the
-- title and the line about blocked bolts are at the top under Roblox's own
-- bar, the help line at the bottom, and a column of buttons at each side
-- (Hud).
const EDGE_TOP, EDGE_BOTTOM, EDGE_SIDE = 146, 40, 146

-- How long the tool stays on a bolt after its last step, in seconds.
const TOOL_STAYS = 0.6
-- How fast another player's tool follows their steps.
const CREW_FOLLOW = 14
-- How long Tighten all is held before it starts (file 01, section 5.2).
const ALL_HOLD = 1
-- A shorter press than this is a tap.
const TAP = 0.35

type Target = {
	Bolt: Turning.Bolt,
	Point: Attachment,
	Size: number, -- in mm
	Ring: BoltRing.BoltRing,
	Turner: Player?, -- another player whose hands are on it
	Tool: HandTool.HandTool?,
	ToolUntil: number,
	ToolLevel: number,
	Hop: number, -- how far the ring is up from under a finger, from 0 to 1
}

-- What holds the ring that is pressed.
type Press = {
	Target: Target,
	Input: InputObject?, -- nil for a gamepad's trigger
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
local pressed: Press? = nil
-- When Tighten all was pressed, while it is held and has not started, and
-- what presses it: nil for a key.
local allSince: number? = nil
local allInput: InputObject? = nil

-- Used again every frame.
const boltPlaces: { Vector2 } = {}
const ringPlaces: { Vector2 } = {}
const inView: { Target } = {}

function Module.isOpen(): boolean
	return camera ~= nil
end

local function explain(refusal: Turning.Refusal?, sign: number)
	if refusal == "Held" then
		Hud.say("Someone else has that bolt")
		Feedback.denied()
	elseif refusal == "AtEnd" then
		Hud.say(if sign > 0 then "That bolt is tight" else "That bolt is loose already")
		Feedback.denied()
	end
end

local function letGo()
	local current = pressed
	pressed = nil
	if current then
		current.Target.Ring:Hold(1)
	end
	Turning.letGo()
end

local function press(target: Target, sign: number, input: InputObject?)
	letGo()
	local refusal: Turning.Refusal? = Turning.press(target.Bolt, sign)
	if refusal then
		explain(refusal, sign)
		return
	end
	pressed = { Target = target, Input = input }
	local isFinger = input ~= nil and input.UserInputType == Enum.UserInputType.Touch
	target.Ring:Hold(if isFinger then TOUCH_GROWTH else GROWTH)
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
		explain(Turning.nudge(target.Bolt, 1), 1)
	end)
	button.MouseWheelBackward:Connect(function()
		explain(Turning.nudge(target.Bolt, -1), -1)
	end)
end

local function onStep(key: string, step: number)
	for _, target in targets do
		if target.Bolt.Key == key then
			target.Ring:Kick()
		end
	end
	if step == Bolting.STEPS then
		Feedback.tight()
	else
		Feedback.click(step)
	end
end

local function clearTargets()
	letGo()
	Turning.clear()
	for _, target in targets do
		target.Ring:Destroy()
		if target.Tool then
			target.Tool:Destroy()
		end
	end
	table.clear(targets)
end

-- The parts in this spot that nothing sits on: their bolts are free. It also
-- says which part is under another one.
local function findOpenItems(): { PartWorld.Item }
	local items = PartWorld.items()
	local open, blocked = {}, ""
	for _, car in PartWorld.cars(items) do
		for _, item in items do
			local slotId = item.SlotId
			local isHere = car.Uid == carUid and item.CarUid == carUid
			if not isHere or slotId == nil or not table.find(slotIds, slotId) then
				continue
			end
			local onTop = FitRules.sitsOn(slotId, car.IsFilled)[1]
			if onTop then
				local name = PartSharedService:ShortSlotName(slotId)
				local first = string.lower(PartSharedService:ShortSlotName(onTop))
				blocked = `{name}: the {first} comes off first`
			else
				table.insert(open, item)
			end
		end
	end
	Hud.Blocked(blocked)
	return open
end

local function resizeRings()
	local view = workspace.CurrentCamera.ViewportSize
	local width = math.min(view.X, view.Y) * RING_SHARE
	ringWidth = math.round(math.clamp(width, SMALLEST, LARGEST * Screen.scale()))
	for _, target in targets do
		target.Ring:Resize(ringWidth)
	end
end

local function addTargets(item: PartWorld.Item, rings: Frame, lines: Frame)
	local sizes = FitRules.boltSizes(item.Type)
	for number, point in PartWorld.boltPoints(item) do
		local target: Target = {
			Bolt = {
				Key = Turning.key(item.Uid, number),
				Item = item,
				CarUid = carUid,
				SlotId = item.SlotId or "",
				Number = number,
			},
			Point = point,
			Size = sizes[number],
			Ring = BoltRing.new(rings, lines),
			ToolUntil = 0,
			ToolLevel = 0,
			Hop = 0,
		}
		connectRing(target)
		table.insert(targets, target)
	end
end

-- A ring says its bolt's size once the player has fitted such a part before
-- (file 01, section 5.4).
local function showSizes()
	for _, target in targets do
		local fits = PartSharedService:FitsOf(localPlayer, target.Bolt.Item.Type)
		target.Ring:ShowSize(if fits >= PartConfig.FITS_FOR_SIZES then target.Size else nil)
	end
end

-- Whose hands are on the bolts, apart from this player's.
local function findTurners()
	for _, target in targets do
		local userId = PartWorld.turnerOf(target.Bolt.Item, target.Bolt.Number)
		local turner = if userId and userId ~= localPlayer.UserId
			then Players:GetPlayerByUserId(userId)
			else nil
		if turner ~= target.Turner then
			target.Turner = turner
			if turner then
				target.ToolLevel = Turning.levelOf(target.Bolt, os.clock())
				target.Ring:ShowOwner(turner.DisplayName, PartSharedService:CrewColor(turner))
			else
				target.Ring:ShowOwner(nil, nil)
			end
		end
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
	if key ~= targetsKey and rings and lines then
		targetsKey = key
		clearTargets()
		for _, item in open do
			addTargets(item, rings, lines)
		end
		resizeRings()
	end
	showSizes()
	findTurners()
	if Inputs.isGamepad() and GuiService.SelectedObject == nil and targets[1] then
		GuiService.SelectedObject = targets[1].Ring.Button
	end
	return open
end

-- How far a bolt's head looks turned. It pulls against the step, then gives
-- way with the click.
local function headLevel(level: number): number
	local done = math.floor(level + 1e-6)
	return done + math.max(0, level - done) ^ 3
end

-- How far a held ring is up from under its finger.
local function updateHop(target: Target, dt: number): number
	local isUnderFinger = pressed ~= nil
		and pressed.Target == target
		and pressed.Input ~= nil
		and pressed.Input.UserInputType == Enum.UserInputType.Touch
	local wanted = if isUnderFinger then 1 else 0
	local follow = if Screen.isCalm() then 1 else 1 - math.exp(-HOP_SPEED * dt)
	target.Hop += (wanted - target.Hop) * follow
	return target.Hop
end

local function placeRings(now: number, dt: number)
	local view = workspace.CurrentCamera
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
	local scale = Screen.scale()
	local top = EDGE_TOP * scale + half
	local left = EDGE_SIDE * scale + half
	local right = size.X - left
	RingLayout.spread(
		boltPlaces,
		ringWidth * RING_GAP,
		Vector2.new(left, top),
		Vector2.new(right, size.Y - EDGE_BOTTOM * scale - half),
		ringPlaces
	)
	for index, target in inView do
		local ring = target.Ring
		local place = ringPlaces[index]
		local hop = updateHop(target, dt) * HOP * ringWidth
		if hop > 1 then
			-- There is not much room above a ring near the top, so it goes
			-- aside too: outwards, where no other ring is.
			local up = math.min(hop, place.Y - top)
			local aside = if place.X < size.X / 2 then up - hop else hop - up
			if place.X + aside < left or place.X + aside > right then
				aside = -aside
			end
			place += Vector2.new(aside, -up)
		end
		ring:Place(place, boltPlaces[index], ringWidth)
		local level = Turning.levelOf(target.Bolt, now)
		ring:Show(level, headLevel(level))
	end
end

-- Which tool is on a bolt, if one is.
local function toolOn(target: Target, now: number): string?
	if Turning.isTurning(target.Bolt) then
		target.ToolUntil = now + TOOL_STAYS
	end
	if target.Turner then
		local toolId = target.Turner:GetAttribute("Tool")
		return if typeof(toolId) == "string" then toolId else nil
	end
	return if now < target.ToolUntil then Hud.Tool() else nil
end

local function placeTools(now: number, dt: number)
	for _, target in targets do
		local toolId = toolOn(target, now)
		local tool = target.Tool
		if tool and tool.ToolId ~= toolId then
			tool:Destroy()
			tool = nil
		end
		if toolId then
			local level = Turning.levelOf(target.Bolt, now)
			if target.Turner then
				-- Their steps come one at a time, so the tool glides.
				local follow = 1 - math.exp(-CREW_FOLLOW * dt)
				level = math.lerp(target.ToolLevel, level, follow)
			end
			target.ToolLevel = level
			local shown: HandTool.HandTool = tool or HandTool.new(toolId)
			shown:Place(target.Point, headLevel(level))
			tool = shown
		end
		target.Tool = tool
	end
end

local function startAll()
	if Hud.Score() >= 1 then
		Hud.say("All bolts are tight")
		return
	end
	local bolts = {}
	for _, target in targets do
		table.insert(bolts, target.Bolt)
	end
	letGo()
	Turning.tightenAll(bolts)
end

--[[
	Tighten all: held for a second it starts, and a press while it runs stops
	it.
]]
function Module.pressAll(input: InputObject?)
	if Turning.isTighteningAll() then
		letGo()
	else
		allSince = os.clock()
		allInput = input
	end
end

--[[
	Gives whether the press was only a tap.
]]
function Module.letGoAll(): boolean
	local since = allSince
	allSince = nil
	allInput = nil
	Hud.AllHeld(0)
	return since ~= nil and os.clock() - since < TAP
end

--[[
	Says why a press on Tighten all does nothing.
]]
function Module.explainAll()
	if Hud.canTightenAll() then
		Hud.say("Hold it for 1 second")
	else
		Hud.say(`Comes after {PartConfig.FITS_FOR_ALL} fits of this part`)
		Feedback.denied()
	end
end

local function runAll(now: number)
	if allSince then
		local held = now - allSince
		if not Hud.canTightenAll() then
			if held >= TAP then
				Module.letGoAll()
				Module.explainAll()
			end
		elseif held >= ALL_HOLD then
			Module.letGoAll()
			startAll()
		else
			Hud.AllHeld(held / ALL_HOLD)
		end
	end
	Hud.IsTighteningAll(Turning.isTighteningAll())
end

local function step(dt: number)
	local current = camera
	if current == nil then
		return
	end
	debug.profilebegin("PartWorkMode")
	local now = os.clock()
	LookAround.step(dt)
	current:Step(dt)
	runAll(now)
	Turning.run(now)
	placeRings(now, dt)
	placeTools(now, dt)
	debug.profileend()
end

-- Each finger has its own input for as long as it is down. The mouse has one
-- for each button.
local function isSamePress(one: InputObject, two: InputObject): boolean
	return one == two
		or (
			one.UserInputType ~= Enum.UserInputType.Touch
			and one.UserInputType == two.UserInputType
		)
end

local function onInputEnded(input: InputObject)
	local current = pressed
	if current and current.Input and isSamePress(input, current.Input) then
		letGo()
	end
	if allInput and isSamePress(input, allInput) and Module.letGoAll() then
		Module.explainAll()
	end
end

local function layer(name: string, order: number): Frame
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
	local lines, rings = layer("Lines", 2), layer("Rings", 3)
	local layers: { Instance } = { empty, lines, rings }
	LookAround.setUp(empty)
	lineLayer = lines
	ringLayer = rings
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

local function pullTrigger(sign: number)
	for _, target in targets do
		if target.Ring.Button == GuiService.SelectedObject then
			press(target, sign, nil)
			return
		end
	end
end

--[[
	Builds what Work mode shows, once, in this PlayerGui.
]]
function Module.setUp(playerGui: Instance)
	buildGui(playerGui)
	Turning.listen(onStep)
	UserInputService.InputEnded:Connect(onInputEnded)
	UserInputService.WindowFocusReleased:Connect(function()
		letGo()
		Module.letGoAll()
	end)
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
	-- The middle of the space for the rings is under the middle of the screen.
	local lower = (EDGE_TOP - EDGE_BOTTOM) / 2
	camera = WorkCamera.open(middle, out, 2.6 + widest * 4, lower)
	LookAround.use(camera)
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
	camera = nil
	LookAround.use(nil)
	clearTargets()
	Module.letGoAll()
	Hud.IsTighteningAll(false)
	targetsKey = ""
	RunService:UnbindFromRenderStep(RENDER_STEP)
	current:Close()
	if gui then
		gui.Enabled = false
	end
	GuiService.SelectedObject = nil
	onClose()
end

return Module
