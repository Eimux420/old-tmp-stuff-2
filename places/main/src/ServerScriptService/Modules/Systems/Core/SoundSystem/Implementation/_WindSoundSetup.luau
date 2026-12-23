--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const DoorLeaf =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorLeaf")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const SoundClientService = require("../SystemPackage/SoundClientService")
const WindRules = require("./WindRules")

--[[
	The wind outdoors. Walls and cars keep it out, so it gets quiet when the door
	closes behind you.
]]
local Module = {}

const LOOKS_A_SECOND = 5
-- Studs to a door that can belong to the room you are in. The barn is the widest.
const DOOR_REACH = 45

local function isDoorOpenNear(position: Vector3): boolean
	for _, leaf in CollectionService:GetTagged(DoorLeaf.Tag) do
		if
			leaf:IsA("BasePart")
			and (leaf.Position - position).Magnitude < DOOR_REACH
			and DoorLeaf.getGoal(leaf) ~= 0
		then
			return true
		end
	end
	return false
end

local function update()
	local character = Players.LocalPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local body = if humanoid then humanoid.RootPart else nil
	if not (humanoid and body) then
		-- As it was, until there is a new body.
		return
	end
	local isIndoors = SeasonSharedService:IsIndoors(body.Position)
	local wind = WindRules.at({
		IsIndoors = isIndoors,
		IsDoorOpen = isIndoors and isDoorOpenNear(body.Position),
		IsInCar = humanoid.Sit,
		IsSnowing = SeasonSharedService:GetWeather() == "Wet",
	})
	SoundClientService:SetLoop("wind", "Wind", { Volume = wind.Volume, Cutoff = wind.Cutoff })
end

function Module:Init()
	SchedulerSharedService:Every("WindSound", LOOKS_A_SECOND, update)
end

return Module
