--!strict

const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTestMap = require("../SeasonTestMap")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

type Season = SeasonSharedService.Season

const Material = Enum.Material
const rgb = Color3.fromRGB

const HULL = Vector3.new(5, 1.6, 11)
-- Light enough to carry two people
const HULL_WEIGHT = PhysicalProperties.new(0.18, 0.4, 0.2)
const PLANKS = rgb(160, 122, 80)
const RAIL = rgb(66, 102, 74)
const OARS = rgb(198, 172, 128)
-- Studs per second, and radians per second
const SPEED = 12
const TURN_SPEED = 0.9
const PUSH = 700
const TWIST = 4000
const STEER_HZ = 10
const PROMPT_REACH = 12
-- Beside the jetty in summer, and upside down on the shore in winter
const AFLOAT = CFrame.lookAlong(SeasonTestMap.toWorld(Vector2.new(-50, -22), 0.6), -Vector3.xAxis)
const ASHORE = Vector2.new(20, -50)

export type Rowboat = {
	Model: Model,
	Hull: Part,
	Seat: VehicleSeat,
	Push: LinearVelocity,
	Turn: AngularVelocity,
	-- Rows by itself for as long as this is true and somebody sits in it.
	RowsAlone: boolean,
}

--[[
	The rowboat of the season test. The server reads its seat and sets how it
	goes, and the device of whoever sits in it moves it.
]]
local Module = {}

local function join(part: BasePart, hull: Part)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hull
	weld.Part1 = part
	weld.Parent = part
	part.Massless = true
	part.Anchored = false
end

local function buildSeat(model: Model, hull: Part): VehicleSeat
	local seat = Instance.new("VehicleSeat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(2.4, 0.4, 1.6)
	seat.CFrame = hull.CFrame * CFrame.new(0, HULL.Y / 2 + 0.4, 0.6)
	seat.Color = PLANKS
	seat.Material = Material.WoodPlanks
	seat.CanTouch = false
	seat.HeadsUpDisplay = false
	seat.Parent = model
	join(seat, hull)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Row"
	prompt.ObjectText = "Rowboat"
	prompt.MaxActivationDistance = PROMPT_REACH
	prompt.RequiresLineOfSight = false
	prompt.Parent = seat
	prompt.Triggered:Connect(function(player: Player)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and not seat.Occupant and not seat.Disabled then
			seat:Sit(humanoid)
		end
	end)
	return seat
end

local function buildSides(model: Model, hull: Part)
	local up = HULL.Y / 2 + 0.5
	for _, side in { -1, 1 } do
		local rail = Shapes.box(
			model,
			"Rail",
			Vector3.new(0.4, 1.4, HULL.Z),
			hull.CFrame * CFrame.new(side * (HULL.X / 2 - 0.2), up, 0),
			RAIL,
			Material.WoodPlanks
		)
		join(rail, hull)
		local oar = Shapes.bar(
			model,
			"Oar",
			8,
			0.35,
			hull.CFrame
				* CFrame.new(side * (HULL.X / 2 + 2.4), up + 0.5, -0.6)
				* CFrame.Angles(0, 0, side * math.rad(-14)),
			OARS,
			Material.Wood
		)
		oar.CanCollide = false
		join(oar, hull)
	end
	for _, back in { -1, 1 } do
		local rail = Shapes.box(
			model,
			"Rail",
			Vector3.new(HULL.X - 0.8, 1.4, 0.4),
			hull.CFrame * CFrame.new(0, up, back * (HULL.Z / 2 - 0.2)),
			RAIL,
			Material.WoodPlanks
		)
		join(rail, hull)
	end
end

local function buildForces(hull: Part): (LinearVelocity, AngularVelocity)
	local middle = Instance.new("Attachment")
	middle.Name = "Middle"
	middle.Parent = hull
	local push = Instance.new("LinearVelocity")
	push.Attachment0 = middle
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	push.PrimaryTangentAxis = Vector3.xAxis
	push.SecondaryTangentAxis = Vector3.zAxis
	push.MaxForce = PUSH
	push.Parent = hull
	local turn = Instance.new("AngularVelocity")
	turn.Attachment0 = middle
	turn.RelativeTo = Enum.ActuatorRelativeTo.World
	turn.MaxTorque = TWIST
	turn.Parent = hull
	return push, turn
end

local function row(boat: Rowboat)
	local throttle, steer = boat.Seat.ThrottleFloat, boat.Seat.SteerFloat
	if boat.RowsAlone and boat.Seat.Occupant then
		throttle, steer = 0.6, 0.3
	end
	local ahead = boat.Hull.CFrame.LookVector * Vector3.new(1, 0, 1)
	local way = if ahead.Magnitude > 0.1 then ahead.Unit else Vector3.zero
	boat.Push.PlaneVelocity = SPEED * throttle * Vector2.new(way.X, way.Z)
	boat.Turn.AngularVelocity = Vector3.new(0, -TURN_SPEED * steer, 0)
end

function Module.build(parent: Instance): Rowboat
	local model = Instance.new("Model")
	model.Name = "Rowboat"
	local hull = Shapes.box(model, "Hull", HULL, CFrame.identity, PLANKS, Material.WoodPlanks)
	hull.CustomPhysicalProperties = HULL_WEIGHT
	model.PrimaryPart = hull
	local seat = buildSeat(model, hull)
	buildSides(model, hull)
	local push, turn = buildForces(hull)
	model.Parent = parent
	local boat: Rowboat = {
		Model = model,
		Hull = hull,
		Seat = seat,
		Push = push,
		Turn = turn,
		RowsAlone = false,
	}
	SchedulerSharedService:Every("SeasonRowboat", STEER_HZ, function()
		if not hull.Anchored then
			row(boat)
		end
	end)
	return boat
end

-- Puts the boat into the water in summer, and on the shore in winter.
function Module.place(boat: Rowboat, season: Season)
	local isAfloat = season == "Summer"
	boat.Seat.Disabled = not isAfloat
	boat.Hull.Anchored = true
	local prompt = boat.Seat:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Enabled = isAfloat
	end
	if isAfloat then
		boat.Model:PivotTo(AFLOAT)
		boat.Hull.Anchored = false
	else
		local ground = SeasonTestMap.toWorld(ASHORE, SeasonTestMap.getHeight(ASHORE))
		boat.Model:PivotTo(
			CFrame.new(ground + Vector3.new(0, HULL.Y / 2 + 1.2, 0))
				* CFrame.Angles(0, math.rad(35), math.pi)
		)
	end
end

return Module
