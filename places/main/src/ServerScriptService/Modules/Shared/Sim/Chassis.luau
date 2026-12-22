--!strict

-- m/s². The car's numbers are real ones, so its springs, weight and grip are
-- worked out at this gravity and not at the much stronger one of the world.
const REAL_GRAVITY = 9.81

-- Seconds. A shorter or a longer frame is worked out as if it took this long.
const SHORTEST_STEP = 1 / 1000
const LONGEST_STEP = 1 / 4

-- Each step halves the range the answer is in.
const SLIP_STEPS = 12
const AXLE_STEPS = 4
-- N·m. The axle's torque is found once it is this close.
const AXLE_TOLERANCE = 0.5

-- m/s. Slip is a part of the car's speed, which means nothing at a
-- standstill, so slip counts against at least this speed. A held car uses the
-- lower one, which leaves its tyres no room to creep.
const SLOWEST_SPEED = 0.3
const SLOWEST_HELD_SPEED = 0.02
-- m/s, 0.5 studs per second. A braked car slower than this is held still.
const HOLD_SPEED = 0.14

-- The bump stop, in springs. It gives back less than it takes, so a hard
-- landing does not throw the car up again.
const BUMP_STIFFNESS = 10
const BUMP_REBOUND = 0.3
-- In loads at rest, so a deep hit never launches the car.
const MOST_LOAD = 10
-- Times each spring is worked out against the other three. More change nothing.
const LOAD_STEPS = 3
-- In weights of the car. Wheels that carry this much hold the car up fully.
const FULL_LIFT_LOAD = 0.5

-- The front wheels brake this much harder than their part of the load, so
-- they lock first and the car slides straight instead of spinning round.
const FRONT_BRAKE_LEAD = 0.03

export type WheelIndex = number

--[[
	What makes one vehicle differ from another. Lengths are in metres, masses
	in kilograms and angles in radians.
]]
export type Definition = {
	Mass: number,
	-- kg·m², about the car's right, up and look axes
	Inertia: Vector3,
	-- From the ground to the centre of mass, with the car at rest
	CentreHeight: number,
	-- The part of the weight on the front wheels at rest
	FrontWeight: number,
	WheelBase: number,
	Track: number,
	WheelRadius: number,
	-- kg·m²
	WheelInertia: number,
	-- How often a second the car bounces on them
	FrontSpringHertz: number,
	RearSpringHertz: number,
	DampingRatio: number,
	-- How far a wheel moves up from rest before it meets the bump stop
	BumpTravel: number,
	-- N for each metre one wheel sits higher than the other
	FrontAntiRoll: number,
	RearAntiRoll: number,
	SteerAngle: number,
	-- N for each m/s, air and rolling together
	Drag: number,
	-- The part of the weight that holds a slow car back
	RollingDrag: number,
	-- In g, with the pedal all the way down
	Braking: number,
	-- The least part of the braking that the front wheels do
	FrontBraking: number,
	-- In g, on the rear wheels only
	HandbrakeBraking: number,
}

--[[
	What moves the car. Steer runs from -1 (left) to 1 (right), and the brakes
	from 0 to 1. BrakeRelease lets go of one wheel's brake, from 0 (it brakes
	fully) to 1. The drive is what the engine does to the rear axle: a torque in
	N·m, and the inertia in kg·m² that turns with the axle.
]]
export type Input = {
	Steer: number,
	Brake: number,
	Handbrake: number,
	BrakeRelease: { number },
	DriveTorque: number,
	DriveInertia: number,
}

--[[
	How the car moves. Velocity is that of the centre of mass in m/s, and
	Gravity is the world's in m/s².
]]
export type Body = {
	Rotation: CFrame,
	Velocity: Vector3,
	AngularVelocity: Vector3,
	Gravity: number,
}

--[[
	What one wheel stands on. Grip is the wheel's largest force divided by its
	load.
]]
export type Contact = {
	IsTouching: boolean,
	-- Metres the wheel sits higher in the car than at rest
	Compression: number,
	-- From the centre of mass to the road under the wheel, in metres along
	-- the world's axes
	Point: Vector3,
	Normal: Vector3,
	Grip: number,
	-- The slip at which the tyre pulls hardest, as a part of the car's speed
	PeakSlip: number,
	-- The part of the grip that is left once the tyre slides
	SlideGrip: number,
	-- The part of the load that holds the wheel back, as deep snow does
	Drag: number,
}

--[[
	What the chassis remembers from one step to the next. Wheels are in the
	order front left, front right, rear left, rear right.
]]
export type State = {
	-- Rad/s, above 0 when the wheel rolls forwards
	Spins: { number },
}

export type WheelReading = {
	-- N, at real gravity
	Load: number,
	-- How much faster the tyre turns than the road passes: in m/s, and as a
	-- part of the car's speed. A locked wheel has a slip of -1.
	SpinSpeed: number,
	Slip: number,
	-- m/s the wheel slides to the right
	SideSpeed: number,
	-- Radians, above 0 to the right
	Steer: number,
}

--[[
	What to do to the car: a force in N through the centre of mass and a
	torque in N·m, both along the world's axes, for the length of the step.
]]
export type Output = {
	Force: Vector3,
	Torque: Vector3,
	Wheels: { WheelReading },
}

-- One wheel's numbers while a step is worked out. A push is the speed that
-- gravity and turning add in this step, and a give is the speed that one N of
-- the tyre takes away.
type Wheel = {
	Load: number,
	Forward: Vector3,
	Side: Vector3,
	ForwardSpeed: number,
	SideSpeed: number,
	ForwardPush: number,
	SidePush: number,
	ForwardGive: number,
	SideGive: number,
	LargestForce: number,
	-- m/s of slip at which the tyre pulls hardest
	PeakSpeed: number,
	SlideGrip: number,
	BrakeTorque: number,
}

--[[
	The driving physics of every vehicle, as numbers in and numbers out. It
	knows nothing about parts, players or studs: the caller casts the wheel
	rays, calls step and applies the force and torque it returns. A caller that
	splits a long frame into several steps calls move between them.

	While its wheels carry it, a car lives in real gravity: the chassis holds
	up the rest of the world's stronger pull. Springs, hills, cornering and
	braking then work with real numbers, and a car in the air still falls as
	fast as everything else in the world.
]]
local Module = {}

Module.RealGravity = REAL_GRAVITY

local function isFront(index: WheelIndex): boolean
	return index <= 2
end

local function getRestMass(definition: Definition, index: WheelIndex): number
	local share = if isFront(index) then definition.FrontWeight else 1 - definition.FrontWeight
	return definition.Mass * share / 2
end

local function getSpringRate(definition: Definition, index: WheelIndex): number
	local hertz = if isFront(index) then definition.FrontSpringHertz else definition.RearSpringHertz
	return 2 * math.pi * hertz
end

--[[
	How far a wheel hangs down from rest before its spring carries nothing, in
	metres.
]]
function Module.getDroop(definition: Definition, index: WheelIndex): number
	return REAL_GRAVITY / getSpringRate(definition, index) ^ 2
end

--[[
	Where a wheel's middle is with the car at rest, in metres from the centre
	of mass along the car's axes.
]]
function Module.getWheelOffset(definition: Definition, index: WheelIndex): Vector3
	local side = if index % 2 == 1 then -1 else 1
	local ahead = if isFront(index)
		then definition.WheelBase * (1 - definition.FrontWeight)
		else -definition.WheelBase * definition.FrontWeight
	return Vector3.new(
		side * definition.Track / 2,
		definition.WheelRadius - definition.CentreHeight,
		-ahead
	)
end

function Module.newState(): State
	return {
		Spins = { 0, 0, 0, 0 },
	}
end

--[[
	How hard a wheel's spring pushes where it is now, in N at real gravity, and
	how much harder for each m/s it closes in during the step.
]]
local function getSpring(
	definition: Definition,
	index: WheelIndex,
	contacts: { Contact },
	closingSpeed: number,
	dt: number
): (number, number)
	local droop = Module.getDroop(definition, index)
	local compression = contacts[index].Compression
	local restMass = getRestMass(definition, index)
	local rate = getSpringRate(definition, index)
	local stiffness = restMass * rate ^ 2
	local damping = 2 * definition.DampingRatio * rate * restMass
	local force = stiffness * (compression + droop)

	local other = contacts[if index % 2 == 1 then index + 1 else index - 1]
	local otherCompression = if other.IsTouching
		then math.max(other.Compression, -droop)
		else -droop
	local antiRoll = if isFront(index) then definition.FrontAntiRoll else definition.RearAntiRoll
	force += antiRoll * (compression - otherCompression)

	local overrun = compression - definition.BumpTravel
	if overrun > 0 then
		local stop = BUMP_STIFFNESS * stiffness * (if closingSpeed > 0 then 1 else BUMP_REBOUND)
		force += stop * overrun
		stiffness += stop
	end
	return force, damping + stiffness * dt
end

--[[
	How hard the ground pushes each wheel up, in N at real gravity. The springs
	are worked out for where they end up after the step, all four together and
	against the tyres' force and torque on the car. So the car leans the same at
	every frame rate, and a long frame in a bend does not tip it over.
]]
local function getLoads(
	definition: Definition,
	body: Body,
	contacts: { Contact },
	tyreForce: Vector3,
	tyreTorque: Vector3,
	dt: number
): { number }
	local rotation, inertia = body.Rotation, definition.Inertia
	local drift = Vector3.new(0, -REAL_GRAVITY, 0) + tyreForce / definition.Mass
	local turn = rotation:VectorToObjectSpace(tyreTorque) / inertia

	local loads = table.create(4, 0)
	local mostLoads = table.create(4, 0)
	local springs, drags = table.create(4, 0), table.create(4, 0)
	local closings = table.create(4, 0)
	local levers = table.create(4, Vector3.zero)
	for index, contact in contacts do
		if not contact.IsTouching then
			continue
		end
		local lever = rotation:VectorToObjectSpace(contact.Point:Cross(contact.Normal))
		local velocity = body.Velocity + body.AngularVelocity:Cross(contact.Point)
		local closing = -velocity:Dot(contact.Normal)
		springs[index], drags[index] = getSpring(definition, index, contacts, closing, dt)
		closings[index] = closing - dt * (drift:Dot(contact.Normal) + lever:Dot(turn))
		levers[index] = lever
		mostLoads[index] = MOST_LOAD * getRestMass(definition, index) * REAL_GRAVITY
		loads[index] = math.clamp(springs[index], 0, mostLoads[index])
	end

	-- What one wheel's spring does moves the car, and so the other wheels too.
	for _ = 1, LOAD_STEPS do
		for index, contact in contacts do
			if not contact.IsTouching then
				continue
			end
			local closing = closings[index]
			local lever = levers[index] / inertia
			local ownGive = 0
			for other, load in loads do
				local give = dt
					* (
						contact.Normal:Dot(contacts[other].Normal) / definition.Mass
						+ lever:Dot(levers[other])
					)
				if other == index then
					ownGive = give
				else
					closing -= give * load
				end
			end
			local load = (springs[index] + drags[index] * closing) / (1 + drags[index] * ownGive)
			loads[index] = math.clamp(load, 0, mostLoads[index])
		end
	end
	return loads
end

--[[
	How hard a tyre pulls for each m/s it still slips at the end of the step.
	The slips are what it would slip if it did not pull at all, and forwardGive
	is how much of that one N forwards takes away.

	Working backwards from the end of the step keeps a stiff tyre calm: it can
	stop its own slip within a step, and never throw the car the other way.
]]
local function getPull(
	wheel: Wheel,
	forwardSlip: number,
	sideSlip: number,
	forwardGive: number
): number
	local give = math.max(forwardGive, wheel.SideGive)
	local low, high = 0, 1
	local pull = 0
	for _ = 1, SLIP_STEPS do
		-- The part of the slip that is left at the end of the step.
		local left = (low + high) / 2
		pull = (1 - left) / (left * give)
		local endForward = forwardSlip / (1 + forwardGive * pull)
		local endSide = sideSlip / (1 + wheel.SideGive * pull)
		local slip = math.sqrt(endForward * endForward + endSide * endSide)

		-- Rises to 1 at the peak, then falls to the sliding grip.
		local reach = slip / wheel.PeakSpeed
		local part = 2 * reach / (1 + reach * reach)
		if reach > 1 then
			part = wheel.SlideGrip + (1 - wheel.SlideGrip) * part
		end

		if pull * slip < wheel.LargestForce * part then
			high = left
		else
			low = left
		end
	end
	return pull
end

--[[
	Turns one wheel for a step under a torque from the engine. Returns the
	tyre's force forwards and to the right, and the wheel's new spin.
]]
local function turnWheel(
	definition: Definition,
	wheel: Wheel,
	spin: number,
	torque: number,
	dt: number
): (number, number, number)
	local radius = definition.WheelRadius
	local inertia = definition.WheelInertia
	local isLoaded = wheel.Load > 0
	local heldSlip = -(wheel.ForwardSpeed + wheel.ForwardPush)
	local sideSlip = -(wheel.SideSpeed + wheel.SidePush)

	if wheel.BrakeTorque > 0 then
		local forwardForce, sideForce = 0, 0
		if isLoaded then
			local pull = getPull(wheel, heldSlip, sideSlip, wheel.ForwardGive)
			forwardForce = pull * heldSlip / (1 + wheel.ForwardGive * pull)
			sideForce = pull * sideSlip / (1 + wheel.SideGive * pull)
		end
		local neededToLock = torque - radius * forwardForce + inertia * spin / dt
		if math.abs(neededToLock) <= wheel.BrakeTorque then
			return forwardForce, sideForce, 0
		end
		torque -= math.sign(neededToLock) * wheel.BrakeTorque
	end

	local freeSpin = spin + torque * dt / inertia
	if not isLoaded then
		return 0, 0, freeSpin
	end

	local forwardSlip = freeSpin * radius + heldSlip
	local forwardGive = wheel.ForwardGive + radius * radius * dt / inertia
	local pull = getPull(wheel, forwardSlip, sideSlip, forwardGive)
	local forwardForce = pull * forwardSlip / (1 + forwardGive * pull)
	local sideForce = pull * sideSlip / (1 + wheel.SideGive * pull)
	return forwardForce, sideForce, freeSpin - radius * forwardForce * dt / inertia
end

--[[
	The angle of a front wheel, in radians. The inner wheel turns more than the
	outer one, so both follow their own circle.
]]
local function getWheelSteer(definition: Definition, index: WheelIndex, steer: number): number
	if not isFront(index) or steer == 0 then
		return 0
	end
	local side = if index % 2 == 1 then -1 else 1
	local slope = math.tan(steer * definition.SteerAngle)
	return math.atan(
		definition.WheelBase * slope / (definition.WheelBase - side * definition.Track / 2 * slope)
	)
end

--[[
	How much more easily the car moves at a point than at its centre of mass,
	because a push there also turns it.
]]
local function getEase(
	definition: Definition,
	rotation: CFrame,
	point: Vector3,
	direction: Vector3
): number
	local turn = rotation:VectorToObjectSpace(point:Cross(direction))
	local inertia = definition.Inertia
	return 1
		+ definition.Mass
			* (turn.X ^ 2 / inertia.X + turn.Y ^ 2 / inertia.Y + turn.Z ^ 2 / inertia.Z)
end

local function getBrakeTorque(
	definition: Definition,
	input: Input,
	index: WheelIndex,
	frontLoadShare: number
): number
	local weight = definition.Mass * REAL_GRAVITY
	local frontShare = math.max(definition.FrontBraking, frontLoadShare + FRONT_BRAKE_LEAD)
	local share = if isFront(index) then frontShare else 1 - frontShare
	local force = input.Brake
		* definition.Braking
		* weight
		* math.max(share, 0)
		/ 2
		* (1 - input.BrakeRelease[index])
	if not isFront(index) then
		force = math.max(force, input.Handbrake * definition.HandbrakeBraking * weight / 2)
	end
	return force * definition.WheelRadius
end

--[[
	Works out one step of dt seconds. Contacts holds the four wheels in the
	order of State.Spins. The state that comes back is a new one, and nothing
	that goes in is changed.
]]
function Module.step(
	state: State,
	input: Input,
	definition: Definition,
	body: Body,
	contacts: { Contact },
	dt: number
): (State, Output)
	dt = math.clamp(dt, SHORTEST_STEP, LONGEST_STEP)
	local rotation = body.Rotation
	local mass = definition.Mass
	local weight = mass * REAL_GRAVITY
	local speed = body.Velocity.Magnitude

	local loads = getLoads(definition, body, contacts, Vector3.zero, Vector3.zero, dt)
	local frontLoad = loads[1] + loads[2]
	local totalLoad = frontLoad + loads[3] + loads[4]
	local frontLoadShare = if totalLoad > 0 then frontLoad / totalLoad else 0

	local brakeTorques = table.create(4, 0)
	local brakedLoad = 0
	for index in contacts do
		brakeTorques[index] = getBrakeTorque(definition, input, index, frontLoadShare)
		if brakeTorques[index] > 0 then
			brakedLoad += loads[index]
		end
	end

	-- Seen from the turning car, gravity and the turn itself push it along
	-- the road. The tyres have to hold against both.
	local push = Vector3.new(0, -REAL_GRAVITY, 0) - body.AngularVelocity:Cross(body.Velocity)
	local isHeld = brakedLoad > 0 and speed < HOLD_SPEED
	local slowestSpeed = if isHeld then SLOWEST_HELD_SPEED else SLOWEST_SPEED

	local wheels: { Wheel } = table.create(4)
	local readings: { WheelReading } = table.create(4)
	for index, contact in contacts do
		local steer = getWheelSteer(definition, index, input.Steer)
		local heading = rotation.LookVector * math.cos(steer)
			+ rotation.RightVector * math.sin(steer)
		local normal = if contact.IsTouching then contact.Normal else rotation.UpVector
		local forward = (heading - normal * normal:Dot(heading)).Unit
		local side = forward:Cross(normal)
		local velocity = body.Velocity + body.AngularVelocity:Cross(contact.Point)
		local forwardSpeed = velocity:Dot(forward)
		local load = loads[index]

		-- Only braked and driven wheels hold the car along the road, so they
		-- share its mass between them.
		local pullingLoad = if brakeTorques[index] > 0 then brakedLoad else totalLoad - frontLoad
		local forwardEase = getEase(definition, rotation, contact.Point, forward)
		local sideEase = getEase(definition, rotation, contact.Point, side)
		wheels[index] = {
			Load = load,
			Forward = forward,
			Side = side,
			ForwardSpeed = forwardSpeed,
			SideSpeed = velocity:Dot(side),
			ForwardPush = push:Dot(forward) * dt * forwardEase,
			SidePush = push:Dot(side) * dt * sideEase,
			ForwardGive = if load > 0 then dt * forwardEase * pullingLoad / (load * mass) else 0,
			SideGive = if load > 0 then dt * sideEase * totalLoad / (load * mass) else 0,
			LargestForce = load * contact.Grip,
			PeakSpeed = contact.PeakSlip * math.sqrt(forwardSpeed ^ 2 + slowestSpeed ^ 2),
			SlideGrip = contact.SlideGrip,
			BrakeTorque = brakeTorques[index],
		}
		readings[index] = {
			Load = load,
			SpinSpeed = 0,
			Slip = 0,
			SideSpeed = wheels[index].SideSpeed,
			Steer = steer,
		}
	end

	local spins = table.create(4, 0)
	local forwardForces = table.create(4, 0)
	local sideForces = table.create(4, 0)
	for index = 1, 2 do
		forwardForces[index], sideForces[index], spins[index] =
			turnWheel(definition, wheels[index], state.Spins[index], 0, dt)
	end

	-- An open differential gives both rear wheels the same torque. Some of it
	-- goes into spinning the engine up, so it depends on how fast the wheels
	-- end up turning.
	local axleSpin = (state.Spins[3] + state.Spins[4]) / 2
	local axleTorque = input.DriveTorque
	local steepest = 1 + input.DriveInertia / (2 * definition.WheelInertia)
	local lastTorque, lastMiss = 0, 0
	for attempt = 1, AXLE_STEPS do
		for index = 3, 4 do
			forwardForces[index], sideForces[index], spins[index] =
				turnWheel(definition, wheels[index], state.Spins[index], axleTorque / 2, dt)
		end
		local spinUp = ((spins[3] + spins[4]) / 2 - axleSpin) / dt
		local miss = axleTorque - input.DriveTorque + input.DriveInertia * spinUp
		if math.abs(miss) < AXLE_TOLERANCE then
			break
		end
		local slope = steepest
		if attempt > 1 then
			slope = math.clamp((miss - lastMiss) / (axleTorque - lastTorque), 1, steepest)
		end
		lastTorque, lastMiss = axleTorque, miss
		axleTorque -= miss / slope
	end

	local force, torque = Vector3.zero, Vector3.zero
	local snowDrag = 0
	for index, wheel in wheels do
		local tyreForce = wheel.Forward * forwardForces[index] + wheel.Side * sideForces[index]
		force += tyreForce
		torque += contacts[index].Point:Cross(tyreForce)
		snowDrag += wheel.Load * contacts[index].Drag
	end

	-- The tyres lean the car over, and that moves its weight between them.
	loads = getLoads(definition, body, contacts, force, torque, dt)
	totalLoad = 0
	for index, wheel in wheels do
		local contact = contacts[index]
		local lift = contact.Normal * loads[index]
		force += lift
		torque += contact.Point:Cross(lift)
		totalLoad += loads[index]
		readings[index].Load = loads[index]
		local spinSpeed = spins[index] * definition.WheelRadius - wheel.ForwardSpeed
		readings[index].SpinSpeed = spinSpeed
		readings[index].Slip = spinSpeed / math.max(math.abs(wheel.ForwardSpeed), SLOWEST_SPEED)
	end

	local lift = math.min(totalLoad / (weight * FULL_LIFT_LOAD), 1)
	force += Vector3.new(0, mass * (body.Gravity - REAL_GRAVITY) * lift, 0)

	if speed > 0 then
		local rolling = math.max(definition.Drag * speed, definition.RollingDrag * totalLoad)
		-- Drag can stop the car within a step, but never push it back.
		local drag = math.min(rolling + snowDrag, mass * speed / (2 * dt))
		force -= body.Velocity * (drag / speed)
	end

	return {
		Spins = spins,
	}, {
		Force = force,
		Torque = torque,
		Wheels = readings,
	}
end

--[[
	Where the car and its contacts are after a step of dt seconds, with each
	wheel still on the same piece of road.
]]
function Module.move(
	definition: Definition,
	body: Body,
	contacts: { Contact },
	output: Output,
	dt: number
): (Body, { Contact })
	local rotation = body.Rotation
	local push = output.Force / definition.Mass - Vector3.new(0, body.Gravity, 0)
	local velocity = body.Velocity + push * dt
	local turn = rotation:VectorToObjectSpace(output.Torque) / definition.Inertia
	local spin = body.AngularVelocity + rotation:VectorToWorldSpace(turn) * dt
	-- So small a turn is the same in any order of its three angles.
	local turned = CFrame.Angles(spin.X * dt, spin.Y * dt, spin.Z * dt)

	local moved: { Contact } = table.create(4)
	for index, contact in contacts do
		local after = table.clone(contact)
		if contact.IsTouching then
			local wheelVelocity = velocity + spin:Cross(contact.Point)
			local closed = -wheelVelocity:Dot(contact.Normal) * dt
			after.Compression += closed
			after.Point = turned * contact.Point + contact.Normal * closed
		end
		moved[index] = after
	end
	return {
		Rotation = turned * rotation,
		Velocity = velocity,
		AngularVelocity = spin,
		Gravity = body.Gravity,
	},
		moved
end

return Module
