--!strict

export type Tyre = "Summer" | "Winter" | "Studded"

export type Surface = {
	Name: string,
	-- A wheel's largest force divided by its load, at real gravity
	Grip: { [Tyre]: number },
	-- The slip at which a tyre pulls hardest, as a part of the car's speed.
	-- Loose snow lets it slip more, so the car slides more softly there.
	PeakSlip: number,
	-- The part of the grip that is left once the tyre slides
	SlideGrip: number,
	-- The part of the load that holds a wheel back
	Drag: number,
}

const DRY_ASPHALT: Surface = {
	Name = "Dry asphalt",
	Grip = { Summer = 1, Winter = 0.9, Studded = 0.85 },
	PeakSlip = 0.12,
	SlideGrip = 0.8,
	Drag = 0,
}
const PACKED_SNOW: Surface = {
	Name = "Packed snow",
	Grip = { Summer = 0.25, Winter = 0.45, Studded = 0.5 },
	PeakSlip = 0.2,
	SlideGrip = 0.9,
	Drag = 0,
}
const SLUSH: Surface = {
	Name = "Slush",
	Grip = { Summer = 0.35, Winter = 0.5, Studded = 0.5 },
	PeakSlip = 0.2,
	SlideGrip = 0.9,
	Drag = 0,
}
const FRESH_SNOW: Surface = {
	Name = "Fresh snow",
	Grip = { Summer = 0.15, Winter = 0.35, Studded = 0.4 },
	PeakSlip = 0.28,
	SlideGrip = 0.95,
	Drag = 0.03,
}
const ICE: Surface = {
	Name = "Ice",
	Grip = { Summer = 0.08, Winter = 0.18, Studded = 0.4 },
	PeakSlip = 0.15,
	SlideGrip = 0.85,
	Drag = 0,
}
const GRAVEL: Surface = {
	Name = "Gravel",
	Grip = { Summer = 0.6, Winter = 0.54, Studded = 0.5 },
	PeakSlip = 0.2,
	SlideGrip = 0.85,
	Drag = 0,
}
const LOOSE_GRAVEL: Surface = {
	Name = "Loose gravel",
	Grip = { Summer = 0.4, Winter = 0.36, Studded = 0.33 },
	PeakSlip = 0.25,
	SlideGrip = 0.9,
	Drag = 0,
}
-- Grass, forest floor, peat, earth and sand
const SOIL: Surface = {
	Name = "Grass or earth",
	Grip = { Summer = 0.45, Winter = 0.41, Studded = 0.38 },
	PeakSlip = 0.2,
	SlideGrip = 0.9,
	Drag = 0,
}

-- Mud grips the same at each level. Deeper mud holds the car back more.
local function mud(level: number, drag: number): Surface
	return {
		Name = `Mud, level {level}`,
		Grip = { Summer = 0.35, Winter = 0.32, Studded = 0.3 },
		PeakSlip = 0.25,
		SlideGrip = 0.95,
		Drag = drag,
	}
end

const SURFACE_OF_MATERIAL: { [Enum.Material]: Surface? } = {
	[Enum.Material.Asphalt] = DRY_ASPHALT,
	[Enum.Material.Glacier] = PACKED_SNOW,
	[Enum.Material.Mud] = SLUSH,
	[Enum.Material.Snow] = FRESH_SNOW,
	[Enum.Material.Ice] = ICE,
}
-- By the name that a floor gives itself in its Surface attribute
const SURFACE_OF_NAME: { [string]: Surface? } = {
	DryAsphalt = DRY_ASPHALT,
	PackedSnow = PACKED_SNOW,
	Slush = SLUSH,
	FreshSnow = FRESH_SNOW,
	Ice = ICE,
	Gravel = GRAVEL,
	LooseGravel = LOOSE_GRAVEL,
	Soil = SOIL,
	Mud1 = mud(1, 0.03),
	Mud2 = mud(2, 0.08),
	Mud3 = mud(3, 0.15),
}

--[[
	How hard each tyre holds on each surface, and which terrain material is
	which surface.
]]
local Module = {}

Module.Tyres = { "Summer", "Winter", "Studded" } :: { Tyre }
Module.Surfaces = SURFACE_OF_NAME

--[[
	The surface under a wheel. A bridge or a floor names its own in its Surface
	attribute, and so does whoever reads the ground (VehicleSharedService). The
	name comes in as named. A material without a surface drives like
	dry asphalt.
]]
function Module.getSurface(material: Enum.Material, named: unknown): Surface
	local own = if typeof(named) == "string" then SURFACE_OF_NAME[named] else nil
	return own or SURFACE_OF_MATERIAL[material] or DRY_ASPHALT
end

return Module
