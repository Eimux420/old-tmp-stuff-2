--!strict

const TweenService = game:GetService("TweenService")

const BodyArms =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/BodyArms")
const HandPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/HandPlaces"
)
const HandWay = require("./HandWay")
const SteeringRim = require("./SteeringRim")
const VehicleSharedService = require("./VehicleSharedService")

--[[
	The body of somebody who drives, as it looks from outside: with both hands on the
	steering wheel, or the right one on a thing beside it. A Roblox body sits with its hands
	in its lap, and its arms are too short for the wheel. So it leans forwards, and it sits as
	far at the front of the seat as its arms need. All of that happens on this device only.
]]
local Module = {}
Module.__index = Module

-- The weld that Roblox makes for whoever sits down
const WELD = "SeatWeld"
-- Radians from the top of the wheel, to each side. The driver's own view has the hands
-- higher up, where most arms don't reach.
const AT = math.rad(80)
const LEAN = math.rad(12)
-- How many studs a body goes forwards at most. Further on, the wheel is in its belly,
-- so the hands of a very small body end before the rim.
const MOST = 1
-- Studs to the middle of the car, or a wide body has a whole arm in the door
const INWARDS = 0.35
-- What both elbows point at, from the middle of the wheel. It is over the middle of the car.
-- Left alone, the elbow at the door goes out through it. One that points down jumps between
-- two ways to bend, and with the right one towards the door that arm is twisted at the key.
const ELBOWS = Vector3.new(4, 2.3, 0.6)
-- From the fingers, which hold a thing beside the wheel, to the middle of the hand
const FINGERS = 0.2

type Holding = { Side: HandPlaces.Side, Point: Attachment }

export type DriverArms = typeof(setmetatable(
	{} :: {
		-- Where the body goes in the seat, as the C0 of its weld
		Sits: CFrame,
		_Rim: SteeringRim.SteeringRim,
		_Weld: Weld,
		_Held: CFrame, -- the C0 that it had
		_Holding: { Holding },
		-- The way of the right hand
		_Way: HandWay.HandWay,
		_Made: { Instance },
	},
	Module
))

-- The weld that holds the driver in the seat, or nil while nobody drives
local function findWeld(model: Model): (Weld?, BasePart?)
	local seat = model:FindFirstChild(VehicleSharedService.DriverSeat)
	local weld = if seat then seat:FindFirstChild(WELD) else nil
	if not (seat and seat:IsA("BasePart") and weld and weld:IsA("Weld")) then
		return nil, nil
	end
	return weld, seat
end

local function newPoint(name: string, at: Vector3, block: BasePart): Attachment
	local point = Instance.new("Attachment")
	point.Name = name
	point.Position = at
	point.Parent = block
	return point
end

--[[
	Puts the hands of whoever drives this car on the rim. Gives nil while nobody does or a
	piece of their arms isn't there yet, for a body without elbows, and for a car whose
	steering wheel stands still.
]]
function Module.new(model: Model): DriverArms?
	local weld, seat = findWeld(model)
	local root = if weld then weld.Part1 else nil
	local character = if root then root:FindFirstAncestorOfClass("Model") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local arms = if character then BodyArms.find(character) else nil
	if not (weld and seat and root and character and humanoid and arms) then
		return nil
	end
	local rim = SteeringRim.find(model)
	if rim == nil then
		return nil
	end

	local isLeft = rim.Block.CFrame:PointToObjectSpace(seat.Position).X < 0
	local inwards = if isLeft then 1 else -1
	local leans = CFrame.new(INWARDS * inwards, 0, 0) * CFrame.Angles(-LEAN, 0, 0) * weld.C0
	-- The root of the body from the seat, and how far it goes forwards from there
	local sits = leans * weld.C1:Inverse()
	local way = 0
	local holding: { Holding } = {}
	local overThere = rim.Middle + ELBOWS * Vector3.new(inwards, 1, 1)
	local elbows = newPoint("ElbowsPointAt", overThere, rim.Block)
	local made: { Instance } = { elbows }
	for _, arm in arms do
		local place = rim:Hold(arm.Side, AT)
		local shoulder, length = BodyArms.measure(character, root, arm)
		if shoulder then
			local reach = {
				Hand = seat.CFrame:PointToObjectSpace(rim.Block.CFrame * place),
				Shoulder = sits * shoulder,
				Length = length,
			}
			way = math.max(way, HandPlaces.comeCloser(reach, MOST).Z)
		end
		local point = newPoint(`{arm.Side}HandOnWheel`, place, rim.Block)
		table.insert(holding, { Side = arm.Side, Point = point })
		table.insert(made, point)
		-- The hand stays as straight as the arm. Turned like the rim, the wrist of a body
		-- made of blocks looks broken.
		local kind = Enum.IKControlType.Position
		table.insert(made, BodyArms.bend(humanoid, arm, point, kind, elbows))
	end

	local self: DriverArms = setmetatable({
		Sits = CFrame.new(0, 0, -math.min(way, MOST)) * leans,
		_Rim = rim,
		_Weld = weld,
		_Held = weld.C0,
		_Holding = holding,
		_Way = HandWay.new(),
		_Made = made,
	}, Module)
	TweenService:Create(weld, BodyArms.Reaching, { C0 = self.Sits }):Play()
	-- So that the right hand knows its place, if it has to go to a thing at once
	self:Follow(0)
	return self
end

--[[
	Whether the same body still sits there. A body that came back has new arms, and
	whoever sits down next has a new weld.
]]
function Module.IsThere(self: DriverArms): boolean
	for _, piece in self._Made do
		if not piece:IsDescendantOf(workspace) then
			return false
		end
	end
	return self._Weld:IsDescendantOf(workspace)
end

--[[
	Takes the hands along with the wheel, and the right one a bit further on its way to a
	thing beside it. dt is the seconds since the last time.
]]
function Module.Follow(self: DriverArms, dt: number)
	for _, held in self._Holding do
		local place = self._Rim:Hold(held.Side, AT)
		if held.Side == "Right" then
			local thing = self._Way.Thing
			local to = if thing then HandWay.placeOf(thing, FINGERS) else place
			place = self._Way:Go(CFrame.new(to), dt).Position
		end
		held.Point.Position = place
	end
end

--[[
	Takes the right hand to this thing, or back to the wheel with nil.
]]
function Module.Reach(self: DriverArms, thing: HandWay.Thing?)
	self._Way:Reach(thing)
end

function Module.Destroy(self: DriverArms)
	for _, piece in self._Made do
		piece:Destroy()
	end
	table.clear(self._Holding)
	self._Weld.C0 = self._Held
end

return Module
