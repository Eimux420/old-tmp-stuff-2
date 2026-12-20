--!strict

const SprayTypes = require("./SprayTypes")

type AimContext = SprayTypes.AimContext
type SpraySettings = SprayTypes.SpraySettings
type Spot = SprayTypes.Spot

local Module = {}

--[[
	Returns the spot a nozzle sprays onto a surface distance studs away, or nil
	when the surface is out of reach. The spot widens with distance. Its
	strength holds until FullStrengthRange, then falls to StrengthAtMaxRange.
	Distances within RangeSlack past MaxRange count as MaxRange, because the
	server sees each player's nozzle a little late.
]]
function Module.getSpot(distance: number, settings: SpraySettings): Spot?
	if distance > settings.MaxRange + settings.RangeSlack then
		return nil
	end

	local reachedDistance = math.min(distance, settings.MaxRange)
	local fadeLength = settings.MaxRange - settings.FullStrengthRange
	local fade = math.clamp((reachedDistance - settings.FullStrengthRange) / fadeLength, 0, 1)

	return {
		Radius = math.lerp(
			settings.SpotRadiusNear,
			settings.SpotRadiusFar,
			reachedDistance / settings.MaxRange
		),
		Strength = settings.CleanRate * math.lerp(1, settings.StrengthAtMaxRange, fade),
		EdgeStrength = settings.EdgeStrength,
	}
end

--[[
	Returns whether position lies inside the box of a zone part, grown by slack
	studs on every side.
]]
function Module.isInZone(
	position: Vector3,
	zoneCFrame: CFrame,
	zoneSize: Vector3,
	slack: number
): boolean
	local offset = zoneCFrame:PointToObjectSpace(position):Abs()
	local limit = zoneSize / 2 + Vector3.one * slack
	return offset.X <= limit.X and offset.Y <= limit.Y and offset.Z <= limit.Z
end

--[[
	Checks an aim point a client sent. Returns it as a Vector3 when the player
	stands in their bay and the point is within reach of the nozzle, or nil.
]]
function Module.checkAim(aim: unknown, context: AimContext, settings: SpraySettings): Vector3?
	if typeof(aim) ~= "Vector3" then
		return nil
	end

	if
		not Module.isInZone(
			context.RootPosition,
			context.ZoneCFrame,
			context.ZoneSize,
			settings.ZoneSlack
		)
	then
		return nil
	end

	-- Written as "not <=" so a NaN aim, whose distance compares false with
	-- everything, is refused too.
	local distance = (aim - context.Nozzle).Magnitude
	if not (distance <= settings.MaxRange + settings.RangeSlack) then
		return nil
	end

	return aim
end

return Module
