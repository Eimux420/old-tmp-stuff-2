--!strict

const STREAM_SECONDS = 10
-- Seconds until the device of somebody in a seat has put them beside it. Moved
-- before that, they would be back at the car at once.
const STAND_UP = 0.3
-- Seconds that a player gets to leave a seat before they are cut loose
const MOST_STAND_UP = 1

-- Moving somebody in a seat would move the whole car with them.
local function standUpAsync(humanoid: Humanoid)
	if not humanoid.SeatPart then
		return
	end
	humanoid.Sit = false
	task.wait(STAND_UP)
	local latest = os.clock() + MOST_STAND_UP
	while humanoid.SeatPart and os.clock() < latest do
		task.wait()
	end
	local seat = humanoid.SeatPart
	local weld = seat and seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
	end
end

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
	standUpAsync(humanoid)
	character:PivotTo(place)
	return true
end

return bringPlayerAsync
