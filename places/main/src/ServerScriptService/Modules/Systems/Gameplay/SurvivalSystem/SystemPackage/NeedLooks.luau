--!strict

const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")

--[[
	What the thermometer and the slice of bread say at each number, and how large
	they are.
]]
local Module = {}

-- The slice before the first bite
Module.Whole = "Bread4" :: Sheet.Name

-- From a whole slice to the crust, with the least hunger bar in % for each
const SLICES: { { Least: number, Picture: Sheet.Name } } = {
	{ Least = 75, Picture = Module.Whole },
	{ Least = 50, Picture = "Bread3" },
	{ Least = 25, Picture = "Bread2" },
}
const CRUST: Sheet.Name = "Bread1"

-- On a touch screen the thumbstick is below the thermometer.
const FREE_HEIGHT, HEIGHT = 210, 150
const LEAST_SCALE = 0.6
-- On a lower screen the start helper of a vehicle takes the top left corner
-- (HelperPlace in EngineSystem), and Work mode has no room to spare.
const LEAST_HEIGHT_FOR_LARGE = 640

--[[
	The picture of the bread for a hunger bar in %.
]]
function Module.slice(hunger: number): Sheet.Name
	for _, slice in SLICES do
		if hunger >= slice.Least then
			return slice.Picture
		end
	end
	return CRUST
end

--[[
	The word under the thermometer, or nil for none. Only somebody who is getting
	cold needs one.
]]
function Module.word(stage: Needs.WarmthStage, change: number): string?
	return if stage ~= "Warm" and change <= 0 then "cold" else nil
end

--[[
	Whether the large ones show at the left edge, and not the small ones in the top
	row. In a vehicle and in Work mode the edge is taken by the thumbs, and on a low
	screen by other things. height is what a screen has below Roblox's own bar, in
	units.
]]
function Module.isLarge(state: StateRules.State, isTouch: boolean, height: number): boolean
	if state == "Sitting" or state == "Bolting" then
		return not isTouch and height >= LEAST_HEIGHT_FOR_LARGE
	end
	return true
end

--[[
	How large the thermometer is on a screen this high, in units.
]]
function Module.scale(viewHeight: number, isTouch: boolean): number
	return if isTouch then math.clamp((viewHeight - FREE_HEIGHT) / HEIGHT, LEAST_SCALE, 1) else 1
end

return Module
