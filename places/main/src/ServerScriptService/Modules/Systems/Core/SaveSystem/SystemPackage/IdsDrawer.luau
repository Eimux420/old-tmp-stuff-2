--!strict

const SaveTypes = require("./SaveTypes")

export type Ids = {
	made: number, -- how many ids this farm has ever given to a thing
}

--[[
	What a farm's record holds to make ids (Shared/ThingId). The count only
	goes up, so no id comes back after its thing is gone.
]]
local Module: SaveTypes.Drawer<Ids> = {
	Record = "Farm",
	Name = "ids",
	IsAlwaysThere = true,
	Blank = function(): Ids
		return { made = 0 }
	end,
	Problem = function(ids: Ids): string?
		local made = ids.made
		if typeof(made) == "number" and made >= 0 and made % 1 == 0 then
			return nil
		end
		return `its ids stand at {made}`
	end,
}

return Module
