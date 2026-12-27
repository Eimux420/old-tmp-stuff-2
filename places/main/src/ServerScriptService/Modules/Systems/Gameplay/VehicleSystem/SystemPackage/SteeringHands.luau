--!strict

const GlovedHand = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/GlovedHand"
)
const HandPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/HandPlaces"
)

const SteeringRim = require("./SteeringRim")

--[[
	The driver's two gloved hands on the steering wheel, as they see them from their
	seat. Each stays on its own half of the wheel. It goes along with the rim, and
	further round the rim slides through it, so the arms never cross and the dials stay
	in view. The right one lets go of the wheel for a thing beside it, such as the key.
]]
local Module = {}
Module.__index = Module

const SIDES: { HandPlaces.Side } = { "Left", "Right" }
-- Radians from the top of the wheel, to each side. With the wheels straight a hand is
-- right under the dials for eyes that look at the road.
const AT = math.rad(45)
-- A hand that is square to the rim bends its wrist too far. So it turns up to this many
-- radians towards its elbow.
const TILT = math.rad(22)
-- Where the sleeve of the right arm goes to, from the driver's eyes, and how many studs
-- of it are there before it fades out
const ELBOW = Vector3.new(0.55, -1.75, 0.35)
const SLEEVE = 0.9
-- Seconds from the wheel to a thing beside it, from there to the next one, or back
const REACH_SECONDS = 0.16
-- The fingers point between straight into the dashboard and straight away from the elbow,
-- and this many times more the second. With less the wrist bends too far.
const ALONG_ARM = 2

-- A hand, and its elbow from the car's block
type Holding = { Hand: GlovedHand.GlovedHand, Side: HandPlaces.Side, Elbow: Vector3 }

--[[
	Something beside the wheel that the right hand can hold.
]]
export type Thing = {
	-- What moves it, on the car's block. Its +Z is the way to the driver.
	Motor: Motor6D,
	-- How many studs that way the fingers are
	Out: number,
	-- How far the hand is rolled to the left from its thumb up, in radians
	Roll: number,
}

export type SteeringHands = typeof(setmetatable(
	{} :: {
		_Rim: SteeringRim.SteeringRim,
		_Holding: { Holding },
		_IsShown: boolean,
		-- The right hand in place of the one on the rim, while it is off the wheel
		_Free: GlovedHand.GlovedHand,
		-- What it holds or goes to, or nil for the wheel
		_Thing: Thing?,
		-- Where the right wrist is and where it left, from the car's block, and how many
		-- seconds ago that was
		_Wrist: CFrame,
		_From: CFrame,
		_Since: number,
	},
	Module
))

--[[
	The hands of whoever drives this car, not yet in view. eyes is where they look from,
	from the car's pivot. Gives nil for a car whose steering wheel stands still.
]]
function Module.new(model: Model, eyes: Vector3, colour: Color3): SteeringHands?
	local rim = SteeringRim.find(model)
	if rim == nil then
		return nil
	end
	local head = rim.Block.CFrame:PointToObjectSpace(model:GetPivot() * eyes)
	local holding: { Holding } = {}
	for _, side: HandPlaces.Side in SIDES do
		local isLeft = side == "Left"
		table.insert(holding, {
			Hand = GlovedHand.new({
				Colour = colour,
				Sleeve = SLEEVE,
				Pose = "Round",
				IsLeft = isLeft,
			}),
			Side = side,
			Elbow = head + ELBOW * Vector3.new(if isLeft then -1 else 1, 1, 1),
		})
	end
	return setmetatable({
		_Rim = rim,
		_Holding = holding,
		_IsShown = false,
		_Free = GlovedHand.new({ Colour = colour, Sleeve = SLEEVE, Pose = "Pinch" }),
		_Thing = nil,
		_Wrist = CFrame.identity,
		_From = CFrame.identity,
		_Since = REACH_SECONDS,
	}, Module)
end

-- A hand that holds the rim here, from the car's block
local function holdAt(point: Vector3, toTop: Vector3, elbow: Vector3): CFrame
	local arm = elbow - point
	local square = GlovedHand.turnOf(toTop, arm)
	local seen = square:VectorToObjectSpace(arm)
	local tilt = math.clamp(math.atan2(-seen.Y, seen.Z), -TILT, TILT)
	return CFrame.new(point) * square * CFrame.Angles(tilt, 0, 0)
end

-- A hand with this thing between its fingers, from the car's block. It rolls with a thing
-- that turns.
local function pinchAt(thing: Thing, elbow: Vector3): CFrame
	local moved = thing.Motor.Transform
	local at = thing.Motor.C0 * CFrame.new(moved.Position + thing.Out * Vector3.zAxis)
	local back = Vector3.zAxis + ALONG_ARM * at:PointToObjectSpace(elbow).Unit
	return at
		* CFrame.lookAlong(Vector3.zero, -back)
		* moved.Rotation
		* CFrame.Angles(0, 0, thing.Roll)
end

--[[
	Puts the hands where the wheel is now, and the right one a bit further on its way to a
	thing beside it. For every picture, right after the camera, with the seconds since the
	last one.
]]
function Module.Follow(self: SteeringHands, dt: number)
	local block = self._Rim.Block.CFrame
	self._Since += dt
	local ahead = math.max(1 - self._Since / REACH_SECONDS, 0)
	for _, held in self._Holding do
		local point, toTop = self._Rim:Hold(held.Side, AT)
		local hand, thing = held.Hand, self._Thing
		local wrist = holdAt(point, toTop, held.Elbow) * CFrame.new(hand.Wrist)
		if held.Side == "Right" then
			local isOff = thing ~= nil or ahead > 0
			hand:Show(self._IsShown and not isOff)
			self._Free:Show(self._IsShown and isOff)
			if thing then
				wrist = pinchAt(thing, held.Elbow) * CFrame.new(self._Free.Wrist)
			end
			-- Quick at first, and slower at the end
			wrist = wrist:Lerp(self._From, ahead ^ 2)
			self._Wrist = wrist
			hand = if isOff then self._Free else hand
		end
		hand:Place(block * wrist * CFrame.new(-hand.Wrist), block * held.Elbow)
	end
end

--[[
	Takes the right hand to this thing, or back to the wheel with nil.
]]
function Module.Reach(self: SteeringHands, thing: Thing?)
	if self._Thing ~= thing then
		self._Thing = thing
		self._From, self._Since = self._Wrist, 0
	end
end

function Module.Show(self: SteeringHands, isShown: boolean)
	self._IsShown = isShown
	for _, held in self._Holding do
		held.Hand:Show(isShown)
	end
	self:Follow(0)
end

function Module.Destroy(self: SteeringHands)
	for _, held in self._Holding do
		held.Hand:Destroy()
	end
	self._Free:Destroy()
	table.clear(self._Holding)
end

return Module
