--!strict

const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")

const SaveTypes = require("../SystemPackage/SaveTypes")

--[[
	The schema of the game's saves. It goes up by one with every change that
	an older server could not read, or that gives a save another meaning:
	another shape, a new or removed part type, a new slot or extra value, and
	another Default of an extra value. For such a change:

	1. Add 1 to Current.
	2. Add Steps[n], which turns a save of schema n into one of schema n + 1.
	   A new field gets its first value there. A part type that goes is turned
	   into another one or paid back in cash, never just left out. With another
	   Default, the step writes the old one into every part that has none, or
	   they would all jump to the new one. A step that has nothing to change is
	   still there, and empty.
	3. Add a save of the new schema to Tests/Fixtures/Saves, and leave the
	   older ones as they are.
]]
local Module: SaveTypes.Schema = {
	Current = 1,
	Steps = {},
	Blank = function()
		return {
			schema = 1,
			cash = Prices.StartingCash,
			farms = { main = { parts = {}, vehicles = {} } },
		}
	end,
}

return Module
