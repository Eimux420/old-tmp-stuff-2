--!strict

const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)

-- Studs that a player can have moved since their device triggered a prompt
const PROMPT_SLACK = 6

--[[
	The humanoid of a player who asks for a seat with its prompt, or nil for one
	who may not sit down. A device hides the prompts of a player who carries a
	part, but it can hear of the part too late, or be a hacked one.
]]
local function findSitter(player: Player, seat: Seat, prompt: ProximityPrompt): Humanoid?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if not (humanoid and root) or humanoid.Health <= 0 or humanoid.Sit or seat.Occupant then
		return nil
	end
	local distance = (root.Position - seat.Position).Magnitude
	if distance > prompt.MaxActivationDistance + PROMPT_SLACK then
		return nil
	end
	return if PartServerService:IsCarrying(player) then nil else humanoid
end

return findSitter
