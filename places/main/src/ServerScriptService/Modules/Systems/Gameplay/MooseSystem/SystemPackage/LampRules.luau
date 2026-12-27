--!strict

-- Studs ahead of a car up to which its headlights show a thing fully, and from which
-- on they don't reach it: the low beam and the high beam of file 01, section 12.6
const FULL, GONE = 143, 321
-- Half the width of the light at the car, and how much wider it gets with every stud.
-- Its soft edge is half as wide again.
const HALF, SPREAD = 10, 0.35
const SOFT = 0.5
const FLAT = Vector3.new(1, 0, 1)

--[[
	How well a car's headlights show a thing that stands on the road or beside it,
	from 0 to 1. They reach farther than the bright patch on the road (BeamRules),
	because what stands up catches more light than flat snow.
]]
local Module = {}

function Module.shareAt(car: CFrame, place: Vector3): number
	local look = car.LookVector * FLAT
	if look.Magnitude < 0.1 then
		return 0
	end
	local way = (place - car.Position) * FLAT
	local ahead = way:Dot(look.Unit)
	if ahead <= 0 then
		return 0
	end
	local aside = (way - ahead * look.Unit).Magnitude
	local half = HALF + SPREAD * ahead
	return math.clamp((GONE - ahead) / (GONE - FULL), 0, 1)
		* math.clamp(1 - (aside - half) / (SOFT * half), 0, 1)
end

return Module
