--!strict

const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

-- The body of a player as the server sees it, for checks of who reaches what.
local Module = {}

local function humanoidOf(player: Player): Humanoid?
	local character = player.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

-- A living player's root part.
function Module.living(player: Player): BasePart?
	local humanoid = humanoidOf(player)
	if humanoid == nil or humanoid.Health <= 0 then
		return nil
	end
	return humanoid.RootPart
end

-- The root part of a living player who is on their feet. Nobody carries or
-- works from a seat: a player who asks for a thing as they sit down would drive
-- off with it in their hands. Whoever has fainted isn't on their feet either.
function Module.standing(player: Player): BasePart?
	local humanoid = humanoidOf(player)
	if humanoid == nil or humanoid.Sit or UseServerService:GetState(player) == "Down" then
		return nil
	end
	return Module.living(player)
end

-- Whether a player who stands here has this place within some studs.
function Module.reaches(player: Player, position: Vector3, reach: number): boolean
	local body = Module.standing(player)
	return body ~= nil and (body.Position - position).Magnitude <= reach
end

return Module
