--!strict

const RunService = game:GetService("RunService")

const DataCheck = require("../SystemPackage/DataCheck")
const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

local Module = {}

function Module:Start()
	-- The line is for the developer playing in Studio, so live servers stay quiet.
	if not RunService:IsStudio() then
		return
	end
	local ok, line = DataCheck.line({
		Types = Parts.Types,
		Slots = Parts.Slots,
		Remotes = Remotes.List,
		Items = Prices.List,
		Jobs = Jobs.List,
	})
	if ok then
		print(line)
	else
		warn(line)
	end
end

return Module
