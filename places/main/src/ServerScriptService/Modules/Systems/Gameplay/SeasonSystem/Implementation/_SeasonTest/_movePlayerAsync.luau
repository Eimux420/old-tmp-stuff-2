--!strict

const SeasonTest = require("../SeasonTest")
const bringPlayerAsync = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/bringPlayerAsync"
)

-- Puts a player's character at a place, once their device has loaded it, and
-- notes whether that is on the season test's map.
local function movePlayerAsync(player: Player, place: CFrame, isOnMap: boolean)
	if bringPlayerAsync(player, place) then
		player:SetAttribute(SeasonTest.IsThere, if isOnMap then true else nil)
	end
end

return movePlayerAsync
