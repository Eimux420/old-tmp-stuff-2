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
	The number of a player, from 1. They keep the one they had, and another gets the
	lowest that is nobody's.
]]
function Module.pickNumber<Key>(numbers: { [Key]: number }, player: Key): number
	local own = numbers[player]
	if own then
		return own
	end
	local isTaken: { [number]: boolean? } = {}
	for _, number in numbers do
		isTaken[number] = true
	end
	local free = 1
	while isTaken[free] do
		free += 1
	end
	return free
end

--[[
	The bed of the player with this number, and how many others with a lower number
	have the same one. The beds go round once all are taken.
]]
function Module.bedOf(number: number, count: number): (number, number)
	return (number - 1) % count + 1, (number - 1) // count
end

return Module
