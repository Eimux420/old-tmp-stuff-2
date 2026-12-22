--!strict

const SeasonTest = require("../SeasonTest")

const STREAM_SECONDS = 10

-- Puts a player's character at a place, once their device has loaded it.
local function movePlayerAsync(player: Player, place: CFrame, isOnMap: boolean)
	if workspace.StreamingEnabled then
		player:RequestStreamAroundAsync(place.Position, STREAM_SECONDS)
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character and humanoid then
		humanoid.Sit = false
		player:SetAttribute(SeasonTest.IsThere, if isOnMap then true else nil)
		character:PivotTo(place)
	end
end

return movePlayerAsync
