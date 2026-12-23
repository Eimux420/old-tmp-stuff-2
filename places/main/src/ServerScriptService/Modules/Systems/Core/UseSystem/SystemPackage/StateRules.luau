--!strict

const PlayerControls = require("@game/ServerScriptService/Modules/Utilities/PlayerControls")

--[[
	What a player may do while they walk, carry, sit, bolt or read. The server
	and the player's own device both go by it.
]]
local Module = {}

export type State =
	"Walking"
	| "Carrying" -- something in their hands
	| "Sitting" -- in a vehicle, which has its own keys
	| "Bolting" -- Work mode, or a bolt that is turning
	| "Reading" -- something on the screen that takes the whole player
	| "Down" -- knocked out, or without a body

export type Rule = {
	-- What the button offers: everything, what works with full hands, or
	-- nothing.
	Uses: "All" | "FullHands" | "None",
	CanRun: boolean,
	-- Whether the walking keys rest. In a seat they are up to the vehicle.
	StandsStill: boolean,
	-- What is taken from the player meanwhile.
	Borrows: { PlayerControls.Control },
}

-- From the weakest to the strongest.
Module.Order = {
	"Walking",
	"Carrying",
	"Sitting",
	"Bolting",
	"Reading",
	"Down",
} :: { State }

Module.Rules = {
	Walking = { Uses = "All", CanRun = true, StandsStill = false, Borrows = {} },
	Carrying = { Uses = "FullHands", CanRun = true, StandsStill = false, Borrows = {} },
	Sitting = { Uses = "None", CanRun = false, StandsStill = false, Borrows = {} },
	Bolting = {
		Uses = "None",
		CanRun = false,
		StandsStill = true,
		Borrows = { "Camera", "Thumbstick", "Chat", "Jump" },
	},
	Reading = {
		Uses = "None",
		CanRun = false,
		StandsStill = true,
		Borrows = { "Thumbstick", "Chat", "Jump" },
	},
	-- For somebody who is knocked out. A dead player needs nobody to say it, and
	-- so loses nothing.
	Down = {
		Uses = "None",
		CanRun = false,
		StandsStill = true,
		Borrows = { "Thumbstick", "Jump" },
	},
} :: { [State]: Rule }

function Module.stronger(one: State, other: State): State
	local order = Module.Order
	if (table.find(order, other) or 0) > (table.find(order, one) or 0) then
		return other
	end
	return one
end

--[[
	The state that counts, when each system has said what it knows. Walking is
	what is left when none has said anything.
]]
function Module.strongest(states: { [string]: State? }): State
	local best: State = "Walking"
	for _, state: State in states :: { [string]: State } do
		best = Module.stronger(best, state)
	end
	return best
end

--[[
	Whether the button may do this in this state.
]]
function Module.allows(state: State, withFullHands: boolean): boolean
	local uses = Module.Rules[state].Uses
	return uses == "All" or (uses == "FullHands" and withFullHands)
end

return Module
