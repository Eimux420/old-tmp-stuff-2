--!strict

-- After two cars touch, one rises at most so many studs a second and tips at most so
-- many radians a second, for so many seconds.
const RISE = 4
const TIP = 1.2
const SECONDS = 1
-- How far it may lean from the ground in radians, and lift off it in studs. A car
-- on its wheels has its underside about one stud over the ground.
const MOST_LEAN = 0.3
const MOST_LIFT = 2.5
-- It gets slower on the way there, by so much a second for each radian or stud.
const EASE = 8

--[[
	Keeps a car on its wheels in a crash with another car. It bumps, slides and
	turns, but it isn't thrown into the air or onto its roof.
]]
local Module = {}

export type State = {
	SecondsLeft: number,
	-- How fast it may rise and tip now. While no car touches it, how fast it does.
	Rise: number,
	Tip: number,
}

-- How a car moves, in studs and radians a second
export type Body = { Rotation: CFrame, Velocity: Vector3, Spin: Vector3 }

-- The ground under it: which way it looks, and how far the car's underside is over it
export type Ground = { Normal: Vector3, Lift: number }

function Module.newState(): State
	return { SecondsLeft = 0, Rise = 0, Tip = 0 }
end

-- Takes away the part of the spin that leans the car over further than it may.
local function holdUpright(body: Body, spin: Vector3, normal: Vector3): Vector3
	local up = body.Rotation.UpVector
	local axis = normal:Cross(up)
	if axis.Magnitude < 0.01 then
		return spin
	end
	axis = axis.Unit
	local rate = spin:Dot(axis)
	local most = math.max((MOST_LEAN - normal:Angle(up)) * EASE, 0)
	return if rate > most then spin - (rate - most) * axis else spin
end

--[[
	Moves the state on by dt seconds, and answers whether the car is in a crash now.
]]
function Module.step(state: State, isTouching: boolean, body: Body, dt: number): boolean
	if isTouching then
		if state.SecondsLeft <= 0 then
			-- A car that was driving up a hill goes on up it.
			state.Rise = math.max(state.Rise, RISE)
			state.Tip = math.max(state.Tip, TIP)
		end
		state.SecondsLeft = SECONDS
	else
		state.SecondsLeft = math.max(state.SecondsLeft - dt, 0)
	end
	if state.SecondsLeft > 0 then
		return true
	end
	local spin = body.Rotation:VectorToObjectSpace(body.Spin)
	state.Rise = body.Velocity.Y
	state.Tip = math.max(math.abs(spin.X), math.abs(spin.Z))
	return false
end

-- The velocity and the spin that a car in a crash may have. Far over any ground, only
-- its speeds are held down.
function Module.limit(state: State, body: Body, ground: Ground?): (Vector3, Vector3)
	local most = state.Tip
	local own = body.Rotation:VectorToObjectSpace(body.Spin)
	local spin = body.Rotation:VectorToWorldSpace(
		Vector3.new(math.clamp(own.X, -most, most), own.Y, math.clamp(own.Z, -most, most))
	)
	local rise = state.Rise
	if ground then
		spin = holdUpright(body, spin, ground.Normal)
		rise = math.min(rise, math.max((MOST_LIFT - ground.Lift) * EASE, 0))
	end
	local velocity = body.Velocity
	return Vector3.new(velocity.X, math.min(velocity.Y, rise), velocity.Z), spin
end

return Module
