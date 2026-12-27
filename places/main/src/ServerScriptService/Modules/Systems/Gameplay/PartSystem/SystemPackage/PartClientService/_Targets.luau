--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")

const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const BoltRing = require("./_BoltRing")
const FitRules = require("../FitRules")
const HandTool = require("./_HandTool")
const HudState = require("./_HudState")
const Inputs = require("./_Inputs")
const OwnTool = require("./_OwnTool")
const PartConfig = require("../PartConfig")
const PartSharedService = require("../PartSharedService")
const PartWorld = require("./_PartWorld")
const RingLayout = require("../RingLayout")
const Turning = require("./_Turning")

--[[
	The bolts Work mode shows: a ring on the screen for each one, and on the
	bolt itself the tool of whoever turns it.
]]
local Module = {}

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
-- title and the line about blocked bolts are at the top, under Roblox's own
-- bar, the help line at the bottom, and a column of buttons at each side
-- (Hud).
const EDGE_TOP, EDGE_BOTTOM, EDGE_SIDE = 88, 40, 146

-- How fast another player's tool follows their steps.
const CREW_FOLLOW = 14

-- The way from the hand on a tool to this player's elbow, as they see it: to the right,
-- down and nearer.
const OWN_ARM = Vector3.new(1, -0.8, 0.9)
-- Another player's arm comes from their shoulder, seen from the middle of their body.
const SHOULDER = Vector3.new(1, 0.6, 0)

export type Target = {
	Bolt: Turning.Bolt,
	Point: Attachment,
	Size: number, -- in mm
	Ring: BoltRing.BoltRing,
	Turner: Player?, -- another player whose hands are on it
	Tool: HandTool.HandTool?,
	ToolLevel: number,
	Hop: number, -- how far the ring is up from under a finger, from 0 to 1
}

export type Handlers = {
	Press: (target: Target, input: InputObject) -> (),
	Scroll: (target: Target, sign: number) -> (),
}

type Held = {
	Target: Target,
	Input: InputObject?, -- nil for a gamepad's trigger
}

const localPlayer = Players.LocalPlayer

local ringLayer: Frame? = nil
local lineLayer: Frame? = nil
local handlers: Handlers? = nil

local targets: { Target } = {}
-- The parts whose bolts these are.
local shownKey = ""
local ringWidth = SMALLEST
local held: Held? = nil

-- Used again every frame.
const boltPlaces: { Vector2 } = {}
const ringPlaces: { Vector2 } = {}
const inView: { Target } = {}

local function connectRing(target: Target, heard: Handlers)
	local button = target.Ring.Button
	button.InputBegan:Connect(function(input: InputObject)
		if Inputs.isPress(input) then
			heard.Press(target, input)
		end
	end)
	button.MouseWheelForward:Connect(function()
		heard.Scroll(target, 1)
	end)
	button.MouseWheelBackward:Connect(function()
		heard.Scroll(target, -1)
	end)
end

local function addTargets(carPart: PartWorld.CarPart)
	local rings, lines, heard = ringLayer, lineLayer, handlers
	local carUid, slotId = carPart.CarUid, carPart.SlotId
	if rings == nil or lines == nil or heard == nil or carUid == nil or slotId == nil then
		return
	end
	local sizes = FitRules.boltSizes(carPart.Type)
	for number, point in PartWorld.boltPoints(carPart) do
		local target: Target = {
			Bolt = {
				Key = PartWorld.boltKey(carPart.Uid, number),
				CarPart = carPart,
				CarUid = carUid,
				SlotId = slotId,
				Number = number,
			},
			Point = point,
			Size = sizes[number],
			Ring = BoltRing.new(rings, lines),
			ToolLevel = 0,
			Hop = 0,
		}
		target.Ring:Resize(ringWidth)
		connectRing(target, heard)
		table.insert(targets, target)
	end
end

-- A ring says its bolt's size once the player has fitted such a part before
-- (file 01, section 5.4).
local function showSizes()
	for _, target in targets do
		local fits = PartSharedService:FitsOf(localPlayer, target.Bolt.CarPart.Type)
		target.Ring:ShowSize(if fits >= PartConfig.FitsForSizes then target.Size else nil)
	end
end

-- Whose hands are on the bolts, apart from this player's.
local function showTurners()
	for _, target in targets do
		local userId = PartWorld.turnerOf(target.Bolt.CarPart, target.Bolt.Number)
		local turner = if userId and userId ~= localPlayer.UserId
			then Players:GetPlayerByUserId(userId)
			else nil
		if turner ~= target.Turner then
			target.Turner = turner
			if turner then
				target.ToolLevel = Turning:LevelOf(target.Bolt, os.clock())
				target.Ring:ShowOwner(turner.DisplayName, ItemSharedService:CrewColour(turner))
			else
				target.Ring:ShowOwner(nil, nil)
			end
		end
	end
end

local function resizeRings()
	local view = Screen.view()
	local share = math.min(view.X, view.Y) * RING_SHARE
	local width = math.round(math.clamp(share, SMALLEST, LARGEST * Screen.scale()))
	if width ~= ringWidth then
		ringWidth = width
		for _, target in targets do
			target.Ring:Resize(width)
		end
	end
end

-- Where the middle of a ring may be, from the top left to the bottom right.
local function ringSpace(): (Vector2, Vector2)
	local scale, half = Screen.scale(), ringWidth / 2
	local side = EDGE_SIDE * scale + half
	return Vector2.new(side, Screen.topBar() + EDGE_TOP * scale + half),
		Screen.view() - Vector2.new(side, EDGE_BOTTOM * scale + half)
end

-- Finds the bolts that show, and where they are on the screen.
local function findInView()
	local camera = workspace.CurrentCamera
	table.clear(boltPlaces)
	table.clear(inView)
	for _, target in targets do
		local at = target.Point.WorldPosition
		local place, isOnScreen = camera:WorldToViewportPoint(at)
		-- A bolt that looks away from the camera is behind its part.
		local toCamera = camera.CFrame.Position - at
		local isShown = isOnScreen and target.Point.WorldCFrame.LookVector:Dot(toCamera) > 0
		target.Ring.Button.Visible = isShown
		if isShown then
			table.insert(inView, target)
			table.insert(boltPlaces, Vector2.new(place.X, place.Y))
		else
			target.Ring.Line.Visible = false
			target.Ring.Dot.Visible = false
		end
	end
end

-- How far the target's ring is up from under its finger, from 0 to 1.
local function updateHop(target: Target, dt: number): number
	local input = if held and held.Target == target then held.Input else nil
	local isUnderFinger = input ~= nil and input.UserInputType == Enum.UserInputType.Touch
	local wanted = if isUnderFinger then 1 else 0
	local follow = if Screen.isCalm() then 1 else 1 - math.exp(-HOP_SPEED * dt)
	target.Hop += (wanted - target.Hop) * follow
	return target.Hop
end

-- There is not much room above a ring near the top, so it hops aside too:
-- outwards, where no other ring is.
local function hopped(place: Vector2, hop: number, low: Vector2, high: Vector2): Vector2
	local up = math.min(hop, place.Y - low.Y)
	local aside = if place.X < (low.X + high.X) / 2 then up - hop else hop - up
	if place.X + aside < low.X or place.X + aside > high.X then
		aside = -aside
	end
	return place + Vector2.new(aside, -up)
end

-- How far a bolt's head looks turned. It pulls against the step, then gives
-- way with the click.
local function headLevel(level: number): number
	local done = math.floor(level + 1e-6)
	return done + math.max(0, level - done) ^ 3
end

local function placeRings(now: number, dt: number)
	findInView()
	local low, high = ringSpace()
	RingLayout.spread(boltPlaces, ringWidth * RING_GAP, low, high, ringPlaces)
	for index, target in inView do
		local place = ringPlaces[index]
		local hop = updateHop(target, dt) * HOP * ringWidth
		if hop > 1 then
			place = hopped(place, hop, low, high)
		end
		target.Ring:Place(place, boltPlaces[index], ringWidth)
		local level = Turning:LevelOf(target.Bolt, now)
		target.Ring:Show(level, headLevel(level))
	end
end

-- The bolt this player's own tool is on, by its key. It is settled before any
-- tool is placed, so the last bolt loses the tool in the frame the next one
-- gets it.
local function findOwnTool(now: number): string?
	for _, target in targets do
		if Turning:IsTurning(target.Bolt) then
			return OwnTool:Follow(target.Bolt.Key, now)
		end
	end
	return OwnTool:Follow(nil, now)
end

-- Which tool is on a bolt, if one is. Another player on it has their own.
local function toolOn(target: Target, ownKey: string?): string?
	if target.Turner then
		local toolId = target.Turner:GetAttribute("Tool")
		return if typeof(toolId) == "string" then toolId else nil
	end
	return if target.Bolt.Key == ownKey then HudState.Tool() else nil
end

local function armOf(target: Target): Vector3
	local character = if target.Turner then target.Turner.Character else nil
	local body = if character then character.PrimaryPart else nil
	return if body
		then body.CFrame * SHOULDER - target.Point.WorldPosition
		else workspace.CurrentCamera.CFrame:VectorToWorldSpace(OWN_ARM)
end

local function placeTools(now: number, dt: number)
	local ownKey = findOwnTool(now)
	for _, target in targets do
		local toolId = toolOn(target, ownKey)
		local colour = ItemSharedService:CrewColour(target.Turner or localPlayer)
		local tool = target.Tool
		if tool and (tool.ToolId ~= toolId or tool.Colour ~= colour) then
			tool:Destroy()
			tool = nil
		end
		if toolId then
			local level = Turning:LevelOf(target.Bolt, now)
			if target.Turner then
				-- Their steps come one at a time, so the tool glides.
				level = math.lerp(target.ToolLevel, level, 1 - math.exp(-CREW_FOLLOW * dt))
			end
			target.ToolLevel = level
			local shown: HandTool.HandTool = tool or HandTool.new(toolId, colour)
			shown:Place(target.Point, headLevel(level), armOf(target))
			tool = shown
		end
		target.Tool = tool
	end
end

--[[
	Sets where the rings and their lines go, and who hears them.
]]
function Module:SetUp(rings: Frame, lines: Frame, newHandlers: Handlers)
	ringLayer = rings
	lineLayer = lines
	handlers = newHandlers
	task.spawn(HandTool.load)
end

--[[
	Shows the bolts of these parts. They get new rings when they are not the
	parts it showed before.
]]
function Module:Show(carParts: { PartWorld.CarPart })
	local uids = {}
	for _, carPart in carParts do
		table.insert(uids, carPart.Uid)
	end
	table.sort(uids)
	local key = table.concat(uids, ",")
	if key ~= shownKey then
		self:Clear()
		shownKey = key
		for _, carPart in carParts do
			addTargets(carPart)
		end
	end
	showSizes()
	showTurners()
end

--[[
	Takes the hands off every bolt, and every ring off the screen.
]]
function Module:Clear()
	held = nil
	shownKey = ""
	Turning:Clear()
	OwnTool:Clear()
	for _, target in targets do
		target.Ring:Destroy()
		if target.Tool then
			target.Tool:Destroy()
		end
	end
	table.clear(targets)
end

function Module:Bolts(): { Turning.Bolt }
	local bolts = {}
	for _, target in targets do
		table.insert(bolts, target.Bolt)
	end
	return bolts
end

--[[
	The middle of the bolts, the way they look, and how far the farthest one is
	from the middle. The middle is nil when there are no bolts.
]]
function Module:Measure(): (Vector3?, Vector3, number)
	local sum, out = Vector3.zero, Vector3.zero
	for _, target in targets do
		sum += target.Point.WorldPosition
		out += target.Point.WorldCFrame.LookVector
	end
	if #targets == 0 then
		return nil, out, 0
	end
	local middle = sum / #targets
	local widest = 0
	for _, target in targets do
		widest = math.max(widest, (target.Point.WorldPosition - middle).Magnitude)
	end
	return middle, out, widest
end

--[[
	How far the middle of the rings' space is under the middle of the screen,
	in pixels.
]]
function Module:Lower(): number
	return (Screen.topBar() + (EDGE_TOP - EDGE_BOTTOM) * Screen.scale()) / 2
end

--[[
	Shows that the player holds this ring, with a finger or the mouse, or with
	a gamepad's trigger when input is nil.
]]
function Module:Hold(target: Target, input: InputObject?)
	held = { Target = target, Input = input }
	local isFinger = input ~= nil and input.UserInputType == Enum.UserInputType.Touch
	target.Ring:Hold(if isFinger then TOUCH_GROWTH else GROWTH)
end

function Module:LetGo()
	local current = held
	if current then
		held = nil
		current.Target.Ring:Hold(1)
	end
end

function Module:IsHeldBy(input: InputObject): boolean
	return held ~= nil and held.Input ~= nil and Inputs.isSamePress(input, held.Input)
end

--[[
	Makes the ring of a bolt jump, on a click of its tool.
]]
function Module:Kick(key: string)
	for _, target in targets do
		if target.Bolt.Key == key then
			target.Ring:Kick()
		end
	end
end

--[[
	The ring a gamepad is on.
]]
function Module:Selected(): Target?
	for _, target in targets do
		if target.Ring.Button == GuiService.SelectedObject then
			return target
		end
	end
	return nil
end

--[[
	Gives a gamepad a ring to start from, when it has none. Roblox only takes
	one that shows, so this comes after Step.
]]
function Module:SelectOne()
	local first = inView[1]
	if GuiService.SelectedObject == nil and first then
		GuiService.SelectedObject = first.Ring.Button
	end
end

--[[
	Puts every ring and tool in its place. It runs every frame, once the camera
	has moved.
]]
function Module:Step(now: number, dt: number)
	resizeRings()
	placeRings(now, dt)
	placeTools(now, dt)
end

return Module
