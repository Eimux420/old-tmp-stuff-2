--!strict

--[[
	How often feet touch the ground, and what that sounds like.
]]
local Module = {}

-- Studs of one step: this much, and more the faster somebody goes
const SHORTEST = 4.2
const LONGER = 0.1
-- Slower than this nobody lifts their feet.
const LEAST_SPEED = 1.5
-- The speed of a run, which is the loudest
const LOUDEST_SPEED = 18
const QUIETEST = 0.55

-- What our own ground is, by its name in GripCatalog
const SNOW: { [string]: true? } = { FreshSnow = true, PackedSnow = true }
const MATERIALS: { [Enum.Material]: string? } = {
	[Enum.Material.Snow] = "StepSnow",
	[Enum.Material.Wood] = "StepWood",
	[Enum.Material.WoodPlanks] = "StepWood",
}
const ELSE = "StepHard"

function Module.isWalking(speed: number): boolean
	return speed >= LEAST_SPEED
end

function Module.stride(speed: number): number
	return SHORTEST + LONGER * speed
end

function Module.volume(speed: number): number
	return QUIETEST + (1 - QUIETEST) * math.clamp(speed / LOUDEST_SPEED, 0, 1)
end

--[[
	The sound of a step, by the material and by the name of our own ground.
]]
function Module.soundOn(material: Enum.Material, ground: string?): string
	if ground then
		return if SNOW[ground] then "StepSnow" else ELSE
	end
	return MATERIALS[material] or ELSE
end

return Module
