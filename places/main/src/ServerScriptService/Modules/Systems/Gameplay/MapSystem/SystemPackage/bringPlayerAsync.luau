--!strict

const STREAM_SECONDS = 10
-- Seconds until the device of somebody in a seat has put them beside it. Moved
-- before that, they would be back at the car at once.
const STAND_UP = 0.3
-- Seconds that a player gets to leave a seat before they are cut loose
const MOST_STAND_UP = 1

-- Counts the calls for each player.
const calls: { [Player]: number? } = setmetatable({}, { __mode = "k" }) :: any
-- When each player was last taken out of a seat.
const stoodUpAt: { [Player]: number? } = setmetatable({}, { __mode = "k" }) :: any

-- Moving somebody in a seat would move the whole car with them.
local function standUpAsync(player: Player, humanoid: Humanoid)
	if humanoid.SeatPart then
		humanoid.Sit = false
		stoodUpAt[player] = os.clock()
	end
	-- A newer call can find them standing already, and has to wait as well.
	local rest = (stoodUpAt[player] or -math.huge) + STAND_UP - os.clock()
	if rest > 0 then
		task.wait(rest)
	end
	local latest = os.clock() + MOST_STAND_UP
	while humanoid.SeatPart and os.clock() < latest do
		task.wait()
	end
	-- Roblox can leave SeatPart set after somebody got up, and then the seat can
	-- hold another player.
	local seat = humanoid.SeatPart :: Seat?
	local weld = if seat and seat.Occupant == humanoid then seat:FindFirstChild("SeatWeld") else nil
	if weld then
		weld:Destroy()
	end
end

-- Puts a player's character at a place, once their device has loaded it.
-- Answers whether it did. It does not without a character, or once a newer call
-- wants the player somewhere else: that one may have been quicker, and then this
-- one would take them away again.
local function bringPlayerAsync(player: Player, place: CFrame): boolean
	local call = (calls[player] or 0) + 1
	calls[player] = call
	if workspace.StreamingEnabled then
		player:RequestStreamAroundAsync(place.Position, STREAM_SECONDS)
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if calls[player] ~= call or not (character and humanoid) then
		return false
	end
	standUpAsync(player, humanoid)
	if calls[player] ~= call then
		return false
	end
	character:PivotTo(place)
	return true
end

return bringPlayerAsync
