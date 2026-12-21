--!strict

const RunService = game:GetService("RunService")

const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

const DataSummary = require("@self/DataSummary")

--[[
	Shows in Studio's Output, when a server starts, whether the shared data
	loaded and hangs together.
]]
local Module = {}

function Module:Start()
	-- The line is for the developer playing in Studio, so live servers stay
	-- quiet.
	if not RunService:IsStudio() then
		return
	end
	local isSound, line = DataSummary.summarize({
		Types = Parts.TypeList,
		Slots = Parts.SlotList,
		Remotes = Remotes.List,
		Items = Prices.List,
		Jobs = Jobs.List,
	})
	if isSound then
		print(line)
	else
		warn(line)
	end
end

return Module
