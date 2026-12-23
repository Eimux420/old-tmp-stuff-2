--!strict

const Players = game:GetService("Players")

const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTestMap = require("../SeasonTestMap")

type Season = SeasonSharedService.Season

-- The tag of the ice, as in the map system's Ice
const ICE = "LakeIce"
const RINGS = { 40, 110, 200 }
const RAYS_A_RING = 8
-- Only where the lake is at least this deep, clear of the ramp and the shore
const DEEP = -4
const RAY_TOP = 40
const RAY_LENGTH = 60

--[[
	Whether the lake around this player is what the season makes of it: ice in
	winter and open water in summer. Rays look at places nearby. A player with
	no lake around them has nothing to wait for.
]]
local function isIceRight(season: Season): boolean
	local character = Players.LocalPlayer.Character
	local root = character and character.PrimaryPart
	if not root then
		return true
	end
	local params = RaycastParams.new()
	params.IgnoreWater = false
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("SeasonMap") }
	local middle = SeasonTestMap.toMap(root.Position)
	for _, distance in RINGS do
		for number = 1, RAYS_A_RING do
			local turn = 2 * math.pi * number / RAYS_A_RING
			local place = middle + distance * Vector2.new(math.cos(turn), math.sin(turn))
			local from = SeasonTestMap.toWorld(place, RAY_TOP)
			if SeasonTestMap.isOnMap(from) and SeasonTestMap.getHeight(place) < DEEP then
				local hit = workspace:Raycast(from, Vector3.new(0, -RAY_LENGTH, 0), params)
				local isIce = hit ~= nil and hit.Instance:HasTag(ICE)
				local isWater = hit ~= nil and hit.Material == Enum.Material.Water
				if season == "Winter" and not isIce or season == "Summer" and not isWater then
					return false
				end
			end
		end
	end
	return true
end

return isIceRight
