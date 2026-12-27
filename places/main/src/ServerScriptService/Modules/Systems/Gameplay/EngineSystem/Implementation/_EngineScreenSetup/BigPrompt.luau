--!strict

const Captions = require("./Captions")

--[[
	The big words for somebody who never started an engine: one thing to do at a
	time. They are gone for good once an engine caught for them.
]]
local Module = {}

export type Keys = {
	-- As the player's keys are called, or "" on a touch screen
	Choke: string,
	Start: string,
}

local function withKey(words: string, key: string): string
	return if key == "" then words else `{words}  [{key}]`
end

-- The words, or nil when there is nothing big to say.
function Module.write(engine: Captions.Subject, keys: Keys): string?
	local state = engine.State
	if state.FirstTry == 0 or state.Phase == "Running" then
		return nil
	elseif state.IsFlooded or state.Phase == "Cranking" then
		-- The line under the lights says what happens.
		return nil
	end
	local arrow = engine.Readings.ChokeArrow
	if arrow == "More" then
		return withKey("PULL CHOKE", keys.Choke)
	elseif arrow == "Less" then
		return withKey("PUSH CHOKE IN A BIT", if keys.Choke == "C" then "Shift C" else keys.Choke)
	end
	return withKey("HOLD TO START", keys.Start)
end

return Module
