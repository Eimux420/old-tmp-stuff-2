--!strict

const HandPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/HandPlaces"
)
const WheelRig = require("./WheelRig")

--[[
	The rim of a car's steering wheel, for the hands that hold it. A hand goes along with
	the rim on its own half of the wheel, and further round the rim slides through it.
]]
local Module = {}
Module.__index = Module

-- Radians from the top of the wheel. Further up a hand would lie over the lamps under
-- the dials, and further down nobody holds a wheel.
const HIGHEST, LOWEST = math.rad(33), math.rad(90)
-- How thick the rim is, in studs
const THICK = 0.11

export type SteeringRim = typeof(setmetatable(
	{} :: {
		-- What the wheel hangs on. Every place on the rim is from here.
		Block: BasePart,
		-- The middle of the wheel
		Middle: Vector3,
		_Motor: Motor6D,
		-- The middle of the wheel, with the top of the rim at +Y and the driver at +Z
		_Face: CFrame,
		_Radius: number,
	},
	Module
))

--[[
	Where a hand is on the rim once the wheel is turned this far to the right. at is how
	far from the top it holds a wheel that is straight. All of them are in radians, and
	the hand's own go clockwise from the top.
]]
function Module.angleOf(side: HandPlaces.Side, turned: number, at: number): number
	local out = if side == "Right" then 1 else -1
	return out * math.clamp(at + out * turned, HIGHEST, LOWEST)
end

-- Gives nil for a car whose steering wheel stands still.
function Module.find(model: Model): SteeringRim?
	local block = model.PrimaryPart
	local motor = if block then block:FindFirstChild(WheelRig.SteeringWheel) else nil
	local wheel = if motor and motor:IsA("Motor6D") then motor.Part1 else nil
	if not (block and motor and motor:IsA("Motor6D") and wheel) then
		return nil
	end
	local out, right = motor.C0.ZVector, Vector3.xAxis
	-- How wide the wheel is across the car
	local across = (motor.C0 * motor.C1:Inverse()):VectorToObjectSpace(right)
	return setmetatable({
		Block = block,
		Middle = motor.C0.Position,
		_Motor = motor,
		_Face = CFrame.fromMatrix(motor.C0.Position, right, out:Cross(right), out),
		_Radius = (across:Abs():Dot(wheel.Size) - THICK) / 2,
	}, Module)
end

--[[
	Where the hand of this side holds the rim now, and the way along the rim to its top.
	at is the same as in angleOf.
]]
function Module.Hold(self: SteeringRim, side: HandPlaces.Side, at: number): (Vector3, Vector3)
	-- The motor turns the wheel around its +Z, which is to the left for the driver.
	local _, _, left = self._Motor.Transform:ToEulerAnglesXYZ()
	local angle = Module.angleOf(side, -left, at)
	local up, over = math.cos(angle), math.sin(angle)
	local toTop = Vector3.new(-up, over, 0) * (if side == "Right" then 1 else -1)
	return self._Face * (Vector3.new(over, up, 0) * self._Radius),
		self._Face:VectorToWorldSpace(toTop)
end

return Module
