--!strict

const STREAM_SECONDS = 10

-- Puts a player's character at a place, once their device has loaded it.
-- Answers whether they had a character to move.
local function bringPlayerAsync(player: Player, place: CFrame): boolean
	if workspace.StreamingEnabled then
		player:RequestStreamAroundAsync(place.Position, STREAM_SECONDS)
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (character and humanoid) then
		return false
	end
	humanoid.Sit = false
	character:PivotTo(place)
	return true
end

return bringPlayerAsync
