--!strict

const RunService = game:GetService("RunService")

local Module = {}
Module.__index = Module

--[[
	Whether a player may use the test tools: anybody in Studio, and only the
	owner of the game outside it.
]]
function Module:IsDeveloper(player: Player): boolean
	local isOwner = game.CreatorType == Enum.CreatorType.User and game.CreatorId == player.UserId
	return isOwner or RunService:IsStudio()
end

return Module
