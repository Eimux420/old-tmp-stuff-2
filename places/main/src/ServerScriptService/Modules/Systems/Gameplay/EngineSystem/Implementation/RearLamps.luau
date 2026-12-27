--!strict

-- What the driver's device says that the car does
const NOTHING = 0
const BRAKING = 1
const REVERSING = 2

const ATTRIBUTE = "RearLamps"

-- Neon makes a dark red shine, too. With a lighter one here nobody behind the
-- car can tell the two apart.
const TAIL_LIGHT = Color3.fromRGB(90, 5, 4)
const BRAKE_LIGHT = Color3.fromRGB(255, 40, 28)
const REVERSING_LIGHT = Color3.fromRGB(255, 244, 222)

--[[
	The lamps at the back of a car: red while its headlights are on, brighter
	while it brakes, and white while it backs up. Each part called RearRed or
	RearWhite is one of them, whichever car it is on. The server sets them, and
	everybody sees it.

	They shine by themselves and light up nothing else. A light of Roblox would
	hang behind the car at speed (docs/specs/lamps-at-speed.md).
]]
local Module = {}

-- The CarControl control: 0 for nothing, 1 for braking and 2 for backing up.
Module.Control = "rear"
-- Headlights keeps on the car whether they are on.
Module.LightsAttribute = "Lights"

--[[
	What a car does, for the control: from how far down its brake is, and its
	gear, which is below 0 in reverse. The brake wins, so a car that stands is
	red whichever way it came.
]]
function Module.read(brake: number, gear: number): number
	if brake > 0 then
		return BRAKING
	end
	return if gear < 0 then REVERSING else NOTHING
end

local function shine(lamp: BasePart, colour: Color3?)
	lamp.Transparency = if colour then 0 else 1
	if colour then
		lamp.Color = colour
	end
end

-- Shows what the car does now, and whether its headlights are on.
function Module.refresh(model: Model)
	local doing = model:GetAttribute(ATTRIBUTE)
	local hasLights = model:GetAttribute(Module.LightsAttribute) == true
	local red = if doing == BRAKING then BRAKE_LIGHT elseif hasLights then TAIL_LIGHT else nil
	local white = if doing == REVERSING then REVERSING_LIGHT else nil
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			if part.Name == "RearRed" then
				shine(part, red)
			elseif part.Name == "RearWhite" then
				shine(part, white)
			end
		end
	end
end

-- Takes what the driver's device says. Anything it can't mean changes nothing.
function Module.set(model: Model, doing: number)
	if doing == NOTHING or doing == BRAKING or doing == REVERSING then
		model:SetAttribute(ATTRIBUTE, doing)
		Module.refresh(model)
	end
end

return Module
