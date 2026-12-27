--!strict

const ConfigService = game:GetService("ConfigService")
const RunService = game:GetService("RunService")

const LiveConfigServerService = require("../SystemPackage/LiveConfigServerService")

--[[
	Connects the live settings to Roblox's page Experience configs. In Studio the
	usual values count, so a test there is always the same.
]]
local Module = {}

function Module:Start()
	if RunService:IsStudio() then
		return
	end
	task.spawn(function()
		LiveConfigServerService:FollowAsync(function()
			return ConfigService:GetConfigAsync() :: any
		end)
	end)
end

return Module
