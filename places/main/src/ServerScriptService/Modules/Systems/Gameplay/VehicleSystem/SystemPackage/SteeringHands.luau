--!strict

const GlovedHand = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/GlovedHand"
)
const HandPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/HandPlaces"
)

const WheelRig = require("./WheelRig")

--[[
	The driver's two gloved hands on the steering wheel, as they see them from their
	seat. Each stays on its own half of the wheel. It goes along with the rim, and
	further round the rim slides through it, so the arms never cross and the dials stay
	in view.
]]
local Module = {}
Module.__index = Module

const SIDES: { HandPlaces.Side } = { "Left", "Right" }
-- Radians from the top of the wheel, to each side. With the wheels straight a hand is
-- right under the dials for eyes that look at the road.
const AT = math.rad(45)
const HIGHEST, LOWEST = math.rad(33), math.rad(90)
-- A hand that is square to the rim bends its wrist too far. So it turns up to this many
-- radians towards its elbow.
const TILT = math.rad(22)
-- How thick the rim is, in studs
const RIM = 0.11
-- Where the sleeve of the right arm goes to, from the driver's eyes, and how many studs
-- of it are there before it fades out
const ELBOW = Vector3.new(0.55, -1.75, 0.35)
const SLEEVE = 0.9

-- A hand, and its elbow from the car's block
type Holding = { Hand: GlovedHand.GlovedHand, Side: HandPlaces.Side, Elbow: Vector3 }

export type SteeringHands = typeof(setmetatable(
	{} :: {
		_Motor: Motor6D,
		-- The middle of the wheel from the car's block, with the top of the rim at +Y and
		-- the driver at +Z
		_Face: CFrame,
		_Radius: number,
		_Holding: { Holding },
	},
	Module
))

--[[
	Where a hand is on the rim once the wheel is turned this far to the right. Both are
	in radians, and the hand's go clockwise from the top of the wheel.
]]
function Module.angleOf(side: HandPlaces.Side, turned: number): number
	local out = if side == "Right" then 1 else -1
	return out * math.clamp(AT + out * turned, HIGHEST, LOWEST)
end

--[[
	The hands of whoever drives this car, not yet in view. eyes is where they look from,
	from the car's pivot. Gives nil for a car whose steering wheel stands still.
]]
function Module.new(model: Model, eyes: Vector3, colour: Color3): SteeringHands?
	local block = model.PrimaryPart
	local motor = if block then block:FindFirstChild(WheelRig.SteeringWheel) else nil
	local wheel = if motor and motor:IsA("Motor6D") then motor.Part1 else nil
	if not (block and motor and motor:IsA("Motor6D") and wheel) then
		return nil
	end
	local out, right = motor.C0.ZVector, Vector3.xAxis
	-- How wide the wheel is across the car
	local across = (motor.C0 * motor.C1:Inverse()):VectorToObjectSpace(right)
	local head = block.CFrame:PointToObjectSpace(model:GetPivot() * eyes)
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
		_Motor = motor,
		_Face = CFrame.fromMatrix(motor.C0.Position, right, out:Cross(right), out),
		_Radius = (across:Abs():Dot(wheel.Size) - RIM) / 2,
		_Holding = holding,
	}, Module)
end

-- A hand at this angle of the rim, from the car's block
local function holdAt(self: SteeringHands, held: Holding, angle: number): CFrame
	local up, over = math.cos(angle), math.sin(angle)
	local point = self._Face * (Vector3.new(over, up, 0) * self._Radius)
	-- Along the rim to its top
	local thumb = Vector3.new(-up, over, 0) * (if held.Side == "Right" then 1 else -1)
	local arm = held.Elbow - point
	local square = GlovedHand.turnOf(self._Face:VectorToWorldSpace(thumb), arm)
	local seen = square:VectorToObjectSpace(arm)
	local tilt = math.clamp(math.atan2(-seen.Y, seen.Z), -TILT, TILT)
	return CFrame.new(point) * square * CFrame.Angles(tilt, 0, 0)
end

--[[
	Puts the hands where the wheel is now. For every picture, right after the camera.
]]
function Module.Follow(self: SteeringHands)
	local block = self._Motor.Part0
	if block == nil then
		return
	end
	-- The motor turns the wheel around its +Z, which is to the left for the driver.
	local _, _, left = self._Motor.Transform:ToEulerAnglesXYZ()
	for _, held in self._Holding do
		local at = holdAt(self, held, Module.angleOf(held.Side, -left))
		held.Hand:Place(block.CFrame * at, block.CFrame * held.Elbow)
	end
end

function Module.Show(self: SteeringHands, isShown: boolean)
	if isShown then
		self:Follow()
	end
	for _, held in self._Holding do
		held.Hand:Show(isShown)
	end
end

function Module.Destroy(self: SteeringHands)
	for _, held in self._Holding do
		held.Hand:Destroy()
	end
	table.clear(self._Holding)
end

return Module
