--!strict

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const BackpackRules = require("./BackpackRules")
const BackpackSharedService = require("./BackpackSharedService")

const source = Vide.source

--[[
	What this player's device knows of their backpack. The server tells it. Both of
	these are Vide sources, to read and not to write.
]]
local Module = {}

Module.Contents = source({} :: BackpackRules.Contents)
-- The id of the food that the player eats right now
Module.Eating = source(nil :: string?)

--[[
	Asks the server for one portion of a food.
]]
function Module:Eat(foodId: string)
	NetClientService:Fire("Use", foodId)
end

function Module:Init()
	NetClientService:Listen("Delta", function(name: string, value: any)
		if name == BackpackSharedService.ContentsMessage then
			Module.Contents(value)
		elseif name == BackpackSharedService.EatingMessage then
			Module.Eating(value)
		end
	end)
end

return Module
