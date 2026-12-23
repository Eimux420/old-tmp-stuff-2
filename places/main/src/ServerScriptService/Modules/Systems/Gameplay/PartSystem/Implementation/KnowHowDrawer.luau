--!strict

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

type Fits = { [string]: number }

local function isCount(value: unknown): boolean
	return typeof(value) == "number" and value >= 1 and value < math.huge and value % 1 == 0
end

--[[
	What a player's record holds of their Know-how: how often they have fitted
	each part type.
]]
local Module: SaveTypes.Drawer<Fits> = {
	Record = "Player",
	Name = "knowhow",
	IsAlwaysThere = true,
	Blank = function(): Fits
		return {}
	end,
	Problem = function(fits: Fits): string?
		for partType, count in fits do
			if Parts.Types[partType] == nil or not isCount(count) then
				return `it has {count} fits of {partType}`
			end
		end
		return nil
	end,
	-- A wrong line costs that line and not the whole save.
	Mend = function(fits: Fits): (Fits, { string })
		local kept: Fits, notes: { string } = {}, {}
		for partType, count in fits do
			if Parts.Types[partType] and isCount(count) then
				kept[partType] = count
			else
				table.insert(notes, `{count} fits of {partType} are gone from the Know-how`)
			end
		end
		return kept, notes
	end,
}

return Module
