--!strict

const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

export type Starts = {
	-- Whether an engine ever caught while this player sat at the wheel
	hasStarted: boolean,
}

--[[
	What a player's record holds of the engines they started.
]]
local Module: SaveTypes.Drawer<Starts> = {
	Record = "Player",
	Name = "engine",
	IsAlwaysThere = true,
	Blank = function(): Starts
		return { hasStarted = false }
	end,
	Problem = function(starts: Starts): string?
		return if typeof(starts.hasStarted) == "boolean"
			then nil
			else `its hasStarted is {starts.hasStarted}`
	end,
}

return Module
