--!strict

const PlayerControls = require("@game/ServerScriptService/Modules/Utilities/PlayerControls")

--[[
	What a player may do while they walk, carry, bolt, read or sit. The server
	and the player's own device both go by it.
]]
local Module = {}

export type State =
	"Walking"
	| "Carrying" -- something in their hands
	| "Sitting" -- in a vehicle, which has its own keys
	| "Bolting" -- Work mode, or a bolt that is turning
	| "Reading" -- something on the screen that takes the whole player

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
Module.Order = { "Walking", "Carrying", "Sitting", "Bolting", "Reading" } :: { State }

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
} :: { [State]: Rule }

--[[
	The state that counts, when each system has said what it knows. Walking is
	what is left when none has said anything.
]]
function Module.strongest(states: { [string]: State? }): State
	local best = 1
	for _, state in states do
		if state then
			best = math.max(best, table.find(Module.Order, state) or 1)
		end
	end
	return Module.Order[best]
end

--[[
	Whether the button may do this in this state.
]]
function Module.allows(state: State, withFullHands: boolean): boolean
	local uses = Module.Rules[state].Uses
	return uses == "All" or (uses == "FullHands" and withFullHands)
end

return Module
