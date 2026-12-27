--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const Arms = require("./_Arms")
const GlovedHand = require("../GlovedHand")
const HandPlaces = require("../HandPlaces")
const HandSway = require("../HandSway")
const ItemSharedService = require("../ItemSharedService")

--[[
	What a player sees of the thing they carry and of their own hands. Roblox hides the
	whole body in first person, so two gloved hands hold the thing there. It stays at the
	lower edge of the picture, however far up or down they look, and swings by its
	weight. All that is only on this player's screen.
]]
local Module = {}

const SIDES: { HandPlaces.Side } = { "Left", "Right" }
const STEP = "OwnHands"
-- How quickly the thing follows the eyes: the higher, the quicker
const QUICKNESS = 14
-- With the eyes nearer than this to what they turn around, it is first person.
const IN_THE_HEAD = 1
-- Where the sleeve of the right arm goes to, from the middle of the body, and how many
-- studs of it are there before it fades out
const ELBOW = Vector3.new(1.35, -1.3, 0.5)
const SLEEVE = 0.9

-- A hand, and where it is on the thing, seen from the body
type Holding = { Hand: GlovedHand.GlovedHand, Place: CFrame, Elbow: Vector3 }

local arms: Arms.Arms? = nil
local middle, half = Vector3.zero, Vector3.zero
-- How much nearer it can come before it is at the belly
local room = 0
local holding: { Holding } = {}
local isShown = false
-- Where the thing is now, from where the server holds it
local way = Vector3.zero
local sway = HandSway.new(0)
-- How the body was turned in the last picture, in radians
local facing = 0
local gone: RBXScriptConnection? = nil
-- The hands are made once and used again for the next thing.
const made: { [string]: GlovedHand.GlovedHand? } = {}

local function handFor(side: HandPlaces.Side, pose: GlovedHand.Pose): GlovedHand.GlovedHand
	local colour = ItemSharedService:CrewColour(Players.LocalPlayer)
	local name = `{side} {pose} {colour:ToHex()}`
	local hand = made[name]
		or GlovedHand.new({
			Colour = colour,
			Sleeve = SLEEVE,
			Pose = pose,
			IsLeft = side == "Left",
		})
	made[name] = hand
	return hand
end

local function holdOn(place: HandPlaces.Place, side: HandPlaces.Side): Holding
	local out = if side == "Right" then 1 else -1
	local elbow = ELBOW * Vector3.new(out, 1, 1)
	local arm = elbow - place.Point
	if place.On == "Bar" then
		local turned = GlovedHand.turnOf(Vector3.new(-out, 0, 0), arm)
		return {
			Hand = handFor(side, "Round"),
			Place = CFrame.new(place.Point) * turned,
			Elbow = elbow,
		}
	end
	return {
		Hand = handFor(side, "Flat"),
		Place = HandPlaces.lay(place, side, -arm),
		Elbow = elbow,
	}
end

local function show(isNowShown: boolean)
	if isNowShown ~= isShown then
		isShown = isNowShown
		for _, held in holding do
			held.Hand:Show(isNowShown)
		end
	end
end

-- How far a body is turned to the left, in radians
local function facingOf(body: CFrame): number
	local ahead = body.LookVector
	return math.atan2(-ahead.X, -ahead.Z)
end

local function stop()
	if arms == nil then
		return
	end
	arms = nil
	RunService:UnbindFromRenderStep(STEP)
	if gone then
		gone:Disconnect()
		gone = nil
	end
	show(false)
	table.clear(holding)
end

local function follow(dt: number)
	local own, camera = arms, workspace.CurrentCamera
	local part = if own then own.Weld.Part0 else nil
	if own == nil or part == nil or camera == nil then
		return
	end
	local body, eyes = part.CFrame, camera.CFrame
	local isInTheHead = (camera.Focus.Position - eyes.Position).Magnitude < IN_THE_HEAD
	local goal = own.Near
	if isInTheHead then
		-- As near as the arms need it, but never into the belly, and as high as the
		-- eyes do
		local nearer = math.min(goal.Z, room)
		local seen = middle + Vector3.new(0, 0, nearer)
		local height = body:PointToObjectSpace(eyes.Position).Y
		local raised = HandPlaces.lift(seen, half, height, math.asin(eyes.LookVector.Y))
		goal = Vector3.new(0, raised, nearer)
	end
	way += (goal - way) * (1 - math.exp(-QUICKNESS * dt))

	local now = facingOf(body)
	-- The short way round
	local turned = math.atan2(math.sin(now - facing), math.cos(now - facing))
	facing = now
	local at, behind = way, 0
	if not Screen.isCalm() then
		local velocity = part.AssemblyLinearVelocity
		sway:Update(dt, turned, Vector3.new(velocity.X, 0, velocity.Z).Magnitude)
		local below, late = sway:At()
		at, behind = way - Vector3.new(0, below, 0), late
	end
	own:Move(at, behind)

	show(isInTheHead)
	if isInTheHead then
		-- The hands swing with the thing, and the elbows stay at the body.
		local thing = body * CFrame.Angles(0, behind, 0) * CFrame.new(at)
		for _, held in holding do
			held.Hand:Place(thing * held.Place, body * held.Elbow)
		end
	end
end

--[[
	Shows these arms to the player whose they are, or stops it with nil. It stops by
	itself once the thing has left the hands.
]]
function Module:Watch(own: Arms.Arms?)
	if own == arms then
		return
	end
	stop()
	local part = if own then own.Weld.Part0 else nil
	if own and part then
		arms = own
		way = Vector3.zero
		sway = HandSway.new(own.Mass)
		facing = facingOf(part.CFrame)
		local body = own:BodyFrom()
		middle, half = HandPlaces.boxOf(own.Thing, body)
		room = HandPlaces.roomBefore(own.Thing, body)
		for _, side: HandPlaces.Side in SIDES do
			local place = HandPlaces.find(own.Thing, body, side, true)
			if place then
				table.insert(holding, holdOn(place, side))
			end
		end
		-- At once, or the hands hang in the air for a moment
		gone = own.Weld.AncestryChanged:Connect(stop)
		-- Right after the camera
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, follow)
	end
end

return Module
