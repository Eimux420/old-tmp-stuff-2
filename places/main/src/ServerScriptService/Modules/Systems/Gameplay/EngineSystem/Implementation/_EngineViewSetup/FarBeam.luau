--!strict

const BeamRules = require("./BeamRules")
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const EngineClientService = require("../../SystemPackage/EngineClientService")
const Headlights = require("../Headlights")
const Units =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/Units")

type Engine = EngineClientService.Engine
type Follower = EngineClientService.Follower

const KMH_PER_STUD = Units.MetresPerStud * 3.6
const COLOUR = ColorSequence.new(Color3.fromRGB(255, 232, 190))
-- The patch is many strips on each other, each a bit wider than the one before, so
-- its edges are soft.
const LAYERS = 12
const LAYER_LIGHT = 0.055
const NARROWEST = 0.12
-- Studs above the road, so the bumps of the snow don't cut it up
const ABOVE_ROAD = 0.35
-- The soft cone before each lamp
const CONE_LENGTH, CONE_DIP = 26, 2.5
const CONE_WIDTH, CONE_END = 0.9, 5
const CONE_LIGHT = 0.15
-- How bright the lamps' own light is when the van stands. The patch is there, too.
const LAMP = 2
-- How far over and under the lamps the road can be
const CLIMB = 30
-- A hill hides the road behind it when it is this much higher than that road.
const HILL = 9
-- Trunks, people and cars that one look goes past
const MOST_PASSED = 4
-- Turns an attachment so that a strip from it lies flat on the road
const FLAT = CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(math.rad(90), 0, 0)

const Stops = BeamRules.Stops

local Module = {}

Module.reachOf = BeamRules.reachOf

type Strip = { Beam: Beam, From: number, To: number, IsCone: boolean }

local function newStrip(holder: Part, from: Attachment, to: Attachment): Beam
	local beam = Instance.new("Beam")
	beam.Attachment0 = from
	beam.Attachment1 = to
	beam.Color = COLOUR
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Segments = 1
	beam.Parent = holder
	return beam
end

local function newHolder(): Part
	local holder = Instance.new("Part")
	holder.Name = "FarBeam"
	holder.Size = Vector3.one * 0.2
	holder.Transparency = 1
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanTouch = false
	holder.CanQuery = false
	holder.CastShadow = false
	return holder
end

local function newPoint(holder: Part, name: string): Attachment
	local point = Instance.new("Attachment")
	point.Name = name
	point.Parent = holder
	return point
end

local function findLamps(model: Model): (Attachment?, Attachment?)
	local left = model:FindFirstChild("headlight_l", true)
	local right = model:FindFirstChild("headlight_r", true)
	if left and left:IsA("Attachment") and right and right:IsA("Attachment") then
		return left, right
	end
	return nil, nil
end

--[[
	Shows the headlights of one van, for this player only: a bright patch on the
	road ahead of it and a soft cone before each lamp. They are strips that shine by
	themselves, because Roblox's own light comes too late at speed on a phone. It
	only helps while the van is slow. The patch ends at a wall and behind a hill.
]]
function Module.new(engine: Engine): Follower
	local holder = newHolder()
	local points: { Attachment } = {}
	for number in Stops do
		points[number] = newPoint(holder, `Road{number}`)
	end
	local coneEnds = { newPoint(holder, "ConeL"), newPoint(holder, "ConeR") }
	local strips: { Strip } = {}
	for number = 1, #Stops - 1 do
		local near, far = Stops[number], Stops[number + 1]
		for layer = 1, LAYERS do
			local wide = math.lerp(NARROWEST, 1, ((layer - 0.5) / LAYERS) ^ 0.8)
			local beam = newStrip(holder, points[number], points[number + 1])
			beam.Name = `Patch{number}`
			beam.FaceCamera = false
			beam.ZOffset = 0.5
			beam.Width0, beam.Width1 = 2 * near.Half * wide, 2 * far.Half * wide
			table.insert(strips, {
				Beam = beam,
				From = LAYER_LIGHT * near.Share,
				To = LAYER_LIGHT * far.Share,
				IsCone = false,
			})
		end
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { engine.Model }
	params.RespectCanCollide = true
	local lampsOf: { Attachment } = {}
	local shownShare = -1

	-- How far the light comes on its way, past trunks, poles and cars. Nil when
	-- nothing stops it.
	local function look(from: Vector3, way: Vector3, far: number, isForWalls: boolean): number?
		local start = 0
		for _ = 1, MOST_PASSED do
			local hit = workspace:Raycast(from + start * way, (far - start) * way, params)
			if hit == nil then
				return nil
			end
			local part = hit.Instance :: BasePart
			local stops = part:IsA("Terrain") or (part.Anchored and BeamRules.isWide(part.Size))
			local distance = (hit.Position - from).Magnitude
			if stops and (not isForWalls or BeamRules.isSteep(hit.Normal)) then
				return distance
			end
			start = distance + 0.5
			if start >= far then
				return nil
			end
		end
		return nil
	end

	local function setLamps(brightness: number, reach: number)
		for _, lamp in lampsOf do
			local light = lamp:FindFirstChildOfClass("SpotLight")
			if light then
				-- Off and not only dark: when it comes on again, Roblox has to light
				-- everything anew, also where its light was stuck.
				light.Enabled = brightness > 0
				light.Brightness = brightness
				light.Range = reach
			end
		end
	end

	local function goDark()
		if holder.Parent then
			holder.Parent = nil
			setLamps(0, BeamRules.reachOf(nil))
		end
	end

	local function meet(left: Attachment, right: Attachment)
		if lampsOf[1] == left and lampsOf[2] == right then
			return
		end
		lampsOf = { left, right }
		for index = #strips, 1, -1 do
			if strips[index].IsCone then
				strips[index].Beam:Destroy()
				table.remove(strips, index)
			end
		end
		for number, lamp in lampsOf do
			local beam = newStrip(holder, lamp, coneEnds[number])
			beam.Name = "Cone"
			beam.FaceCamera = true
			beam.Width0, beam.Width1 = CONE_WIDTH, CONE_END
			table.insert(strips, { Beam = beam, From = CONE_LIGHT, To = 0, IsCone = true })
		end
		shownShare = -1
	end

	local function setShare(share: number)
		if math.abs(share - shownShare) < 0.02 then
			return
		end
		shownShare = share
		for _, strip in strips do
			strip.Beam.Transparency =
				NumberSequence.new(1 - share * strip.From, 1 - share * strip.To)
		end
	end

	return {
		Step = function(_dt: number)
			local left, right = findLamps(engine.Model)
			local frame = engine.Model:GetPivot()
			local ahead = frame.LookVector * Vector3.new(1, 0, 1)
			if
				not (left and right)
				or not Headlights.isOn(engine.Model)
				or ahead.Magnitude < 0.1
			then
				goDark()
				return
			end
			meet(left, right)
			local way = ahead.Unit
			local middle = (left.WorldPosition + right.WorldPosition) / 2

			-- From a little behind the lamps, or a wall right at the bumper would be
			-- missed
			local wall = look(middle - way, way, BeamRules.Reach + 1, true)
			local toWall = if wall then math.max(wall - 1, 0) else nil
			local reach = toWall or BeamRules.Reach

			local places: { Vector3 } = {}
			for number, stop in Stops do
				local flat = middle + math.min(stop.Ahead, reach) * way
				local top = flat + CLIMB * Vector3.yAxis
				local down = look(top, -Vector3.yAxis, 2 * CLIMB, false)
				local place = if down
					then top - down * Vector3.yAxis
					else places[number - 1] or flat
				-- Before the lamps, so nobody who sits in the van is in the way
				local from = middle + way + Vector3.yAxis
				local over = place + HILL * Vector3.yAxis - from
				local hill = if number > 1
					then look(from, over.Unit, over.Magnitude, false)
					else nil
				if hill then
					reach = math.min(reach, stop.Ahead * hill / over.Magnitude)
					place = places[number - 1]
				end
				places[number] = place + (if hill then 0 else ABOVE_ROAD) * Vector3.yAxis
			end
			for number, point in points do
				local before = places[math.max(number - 1, 1)]
				local after = places[math.min(number + 1, #places)]
				local along = after - before
				local slope = if along.Magnitude > 0.1 then along.Unit else way
				point.WorldCFrame = CFrame.lookAlong(places[number], slope) * FLAT
			end
			for number, lamp in lampsOf do
				coneEnds[number].WorldPosition = lamp.WorldPosition
					+ math.min(CONE_LENGTH, reach) * frame.LookVector
					- CONE_DIP * frame.UpVector
			end
			setShare(BeamRules.patchShareAt(ClockSharedService:GetHour()))
			holder.Parent = workspace

			local block = engine.Model.PrimaryPart
			local speed = if block then block.AssemblyLinearVelocity.Magnitude * KMH_PER_STUD else 0
			-- In steps, or Roblox would light everything anew in every frame.
			local brightness = math.round(8 * BeamRules.lampShareAt(speed)) / 8 * LAMP
			setLamps(brightness, BeamRules.reachOf(toWall))
		end,
		Destroy = function()
			holder:Destroy()
		end,
	}
end

return Module
