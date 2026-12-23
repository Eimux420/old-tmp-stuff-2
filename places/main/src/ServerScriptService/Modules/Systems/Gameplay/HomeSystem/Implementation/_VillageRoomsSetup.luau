--!strict

const Rooms = require("./Rooms")
const SurvivalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
)

--[[
	Keeps the rooms of the village warm: Mirja's shop and every house with a door
	that opens. Somebody always has the heating on there, so it stays as warm
	with an open door too.
]]
local Module = {}

-- In °C. You warm up slower than beside your own stove.
const AIR = 18

function Module:Start()
	task.spawn(function()
		-- The map builds it a moment after the start.
		local village = workspace:WaitForChild("Map"):WaitForChild("Village")
		SurvivalServerService:AddShelter(function(_player: Player, body: Vector3)
			return if Rooms.isInsideOne(village, body) then AIR else nil
		end)
	end)
end

return Module
