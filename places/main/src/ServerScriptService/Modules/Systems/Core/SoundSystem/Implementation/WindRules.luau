--!strict

--[[
	How much of the wind somebody hears where they are.
]]
local Module = {}

export type Place = {
	IsIndoors: boolean,
	-- Whether a door of that room stands open
	IsDoorOpen: boolean,
	IsInCar: boolean,
	IsSnowing: boolean,
}

export type Wind = {
	Volume: number,
	-- Walls keep out what is higher than this, in Hz.
	Cutoff: number,
}

const OUTSIDE: Wind = { Volume = 0.7, Cutoff = 20000 }
const OPEN_DOOR: Wind = { Volume = 0.35, Cutoff = 2500 }
const CAR: Wind = { Volume = 0.25, Cutoff = 900 }
const INSIDE: Wind = { Volume = 0.08, Cutoff = 450 }
-- Snow comes with more wind.
const SNOW = 1.4

function Module.at(place: Place): Wind
	local wind = if not place.IsIndoors
		then OUTSIDE
		elseif place.IsDoorOpen then OPEN_DOOR
		else INSIDE
	-- A car in the barn has the barn's walls round it too.
	if place.IsInCar and wind.Volume > CAR.Volume then
		wind = CAR
	end
	return {
		Volume = wind.Volume * if place.IsSnowing then SNOW else 1,
		Cutoff = wind.Cutoff,
	}
end

return Module
