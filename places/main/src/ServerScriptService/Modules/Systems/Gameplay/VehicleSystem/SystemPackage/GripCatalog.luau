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

--[[
	How hard each tyre holds on each surface, and which terrain material is
	which surface.
]]
local Module = {}

Module.Tyres = { "Summer", "Winter", "Studded" } :: { Tyre }

Module.Surfaces = {
	DryAsphalt = {
		Name = "Dry asphalt",
		Grip = { Summer = 1, Winter = 0.9, Studded = 0.85 },
		PeakSlip = 0.12,
		SlideGrip = 0.8,
		Drag = 0,
	},
	PackedSnow = {
		Name = "Packed snow",
		Grip = { Summer = 0.25, Winter = 0.45, Studded = 0.5 },
		PeakSlip = 0.2,
		SlideGrip = 0.9,
		Drag = 0,
	},
	Slush = {
		Name = "Slush",
		Grip = { Summer = 0.35, Winter = 0.5, Studded = 0.5 },
		PeakSlip = 0.2,
		SlideGrip = 0.9,
		Drag = 0,
	},
	FreshSnow = {
		Name = "Fresh snow",
		Grip = { Summer = 0.15, Winter = 0.35, Studded = 0.4 },
		PeakSlip = 0.28,
		SlideGrip = 0.95,
		Drag = 0.03,
	},
	Ice = {
		Name = "Ice",
		Grip = { Summer = 0.08, Winter = 0.18, Studded = 0.4 },
		PeakSlip = 0.15,
		SlideGrip = 0.85,
		Drag = 0,
	},
} :: { [string]: Surface }

const SURFACE_OF_MATERIAL: { [Enum.Material]: string? } = {
	[Enum.Material.Asphalt] = "DryAsphalt",
	[Enum.Material.Glacier] = "PackedSnow",
	[Enum.Material.Mud] = "Slush",
	[Enum.Material.Snow] = "FreshSnow",
	[Enum.Material.Ice] = "Ice",
}

--[[
	The surface under a wheel. A bridge or a floor names its own in its Surface
	attribute, which comes in as named. A material without a surface drives like
	dry asphalt.
]]
function Module.getSurface(material: Enum.Material, named: unknown): Surface
	if typeof(named) == "string" and Module.Surfaces[named] then
		return Module.Surfaces[named]
	end
	return Module.Surfaces[SURFACE_OF_MATERIAL[material] or "DryAsphalt"]
end

return Module
