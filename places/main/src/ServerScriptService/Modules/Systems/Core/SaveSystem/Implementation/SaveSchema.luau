--!strict

const IdsDrawer = require("../SystemPackage/IdsDrawer")
const PartsDrawer = require("./PartsDrawer")
const SaveTypes = require("../SystemPackage/SaveTypes")
const VehiclesDrawer = require("./VehiclesDrawer")

--[[
	The schema of the game's saves. It goes up by one with every change that
	an older server could not read, or that gives a save another meaning:
	another shape, a new or removed part type, a new slot, extra value or kind of
	place (Shared/Places), and another Default of an extra value. For such a change:

	1. Add 1 to Current.
	2. Add Steps[n], which turns a save of schema n into one of schema n + 1.
	   A new field gets its first value there. A part type that goes is turned
	   into another one or paid back in cash, never just left out. With another
	   Default, the step writes the old one into every part that has none, or
	   they would all jump to the new one. A step that has nothing to change is
	   still there, and empty.
	3. Add a save of the new schema to Tests/Fixtures/Saves, and leave the
	   older ones as they are.

	A new system with a drawer of its own needs none of this: older saves get
	a blank drawer, and an older server leaves one alone that it doesn't know. So
	it doesn't say IsAlwaysThere. The ten in MustHave were there with the first
	real save, and do.
]]
local Module: SaveTypes.Schema = {
	Current = 1,
	Steps = {},
	-- The drawers of the save system itself. Every other system brings its own
	-- (SaveServerService:AddDrawer).
	Drawers = { IdsDrawer, PartsDrawer, VehiclesDrawer },
	-- Saves have these names in them, so a line here never changes or goes away.
	MustHave = {
		"Player.money",
		"Player.needs",
		"Player.backpack",
		"Player.knowhow",
		"Player.jobs",
		"Player.engine",
		"Farm.ids",
		"Farm.parts",
		"Farm.vehicles",
		"Farm.story",
	},
}

return Module
