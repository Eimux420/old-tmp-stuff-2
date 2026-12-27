--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const EngineSim = require("@game/ServerScriptService/Modules/Shared/Sim/EngineSim")

--[[
	One kind of vehicle: what its chassis and its engine are made of, and the
	places in its model, in studs from the ground under the model's middle.
]]
export type Vehicle = {
	Definition: Chassis.Definition,
	Engine: EngineSim.Stats,
	-- m/s on a flat, dry road
	TopSpeed: number,
	CentreOfMass: Vector3,
	-- Where the driver's eyes are
	EyePoint: Vector3,
	-- The eyes of whoever sits in a seat with this name. In any other seat they are
	-- as far from the seat as the driver's.
	SeatEyes: { [string]: Vector3 }?,
	-- How far behind and above the car the chase camera is, and the height it
	-- looks at
	Chase: { Back: number, Up: number, LookUp: number },
}

-- What the driving screen shows about one wheel.
export type WheelReading = {
	-- What the wheel's ray hit: a material's name, or "Air"
	Material: string,
	Surface: string,
	Grip: number,
	-- How much of its grip the tyre uses. Above 1 it slides.
	Slide: number,
}

export type Readings = {
	-- km/h, above 0 forwards
	Speed: number,
	-- The part of its highest rpm that the engine turns at
	Revs: number,
	Gear: number,
	HasHigherGear: boolean,
	IsEngineRunning: boolean,
	IsBraking: boolean,
	Wheels: { WheelReading },
}

return {}
