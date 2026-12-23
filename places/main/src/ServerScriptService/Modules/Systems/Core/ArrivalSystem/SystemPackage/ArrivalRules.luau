--!strict

--[[
	Where a player appears in the world. Facts go in and a place comes out, so the
	server has one answer for a first visit, a second one and a death.
]]
local Module = {}

export type Facts = {
	-- Whether their farm stands, with ground under it
	IsFarmReady: boolean,
	-- Whether they had a body before on this server: they died, or fell out of the
	-- world
	HadBody: boolean,
	-- Whether somebody lit the farm's stove before, on any day
	WasStoveLit: boolean,
	-- Whether this is their own farm, and not a friend's
	IsOwner: boolean,
	IsVanAtGate: boolean,
	IsDriverSeatFree: boolean,
	-- Whether a seat beside the driver is free
	IsPassengerSeatFree: boolean,
}

export type Place = "Wait" | "Driver" | "Passenger" | "Gate" | "Bed"

function Module.choose(facts: Facts): Place
	if not facts.IsFarmReady then
		return "Wait"
	elseif facts.HadBody or facts.WasStoveLit or not facts.IsVanAtGate then
		return "Bed"
	elseif facts.IsOwner and facts.IsDriverSeatFree then
		return "Driver"
	end
	return if facts.IsPassengerSeatFree then "Passenger" else "Gate"
end

--[[
	The bed for a player, from 1. They keep the one they had. Another gets the
	first that is nobody's, or shares the first one when all are taken.
]]
function Module.pickBed<Key>(beds: { [Key]: number }, player: Key, count: number): number
	local own = beds[player]
	if own then
		return own
	end
	local isTaken: { [number]: boolean? } = {}
	for _, bed in beds do
		isTaken[bed] = true
	end
	for bed = 1, count do
		if not isTaken[bed] then
			return bed
		end
	end
	return 1
end

return Module
