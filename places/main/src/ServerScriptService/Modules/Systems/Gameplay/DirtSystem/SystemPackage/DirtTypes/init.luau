--!strict

local Module = {}

export type DirtKind = "Dust" | "Mud"

--[[
	A patch of a vehicle's surface that holds dirt. Position is in world space
	on the server and in the vehicle's pivot space on the network.
]]
export type Cell = {
	Position: Vector3,
	Normal: Vector3,
}

export type KindSettings = {
	MinAmount: number,
	MaxAmount: number,
	Hardness: number,
	Color: Color3,
}

export type MudPattern = {
	LowBias: number,
	PatchSize: number,
	Threshold: number,
}

export type DirtSettings = {
	CellSize: number,
	SplatScale: number,
	Dust: KindSettings,
	Mud: KindSettings,
	MudPattern: MudPattern,
	WashedAt: number,
	ResetDelay: number,
	UpdatesPerSecond: number,
}

--[[
	One tick of spray on a vehicle. Strength is the dirt removed per second at
	the center of the spot, already scaled for the nozzle's distance.
	EdgeStrength is the fraction of that strength left at the spot's rim.
]]
export type Spray = {
	Origin: Vector3,
	Center: Vector3,
	Radius: number,
	Strength: number,
	EdgeStrength: number,
}

Module.DirtSplat = script.DirtSplat :: Part

return Module
