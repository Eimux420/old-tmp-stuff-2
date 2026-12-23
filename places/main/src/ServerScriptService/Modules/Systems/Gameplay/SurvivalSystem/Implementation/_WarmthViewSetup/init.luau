--!strict

const Players = game:GetService("Players")

const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FaintView = require("@self/FaintView")
const FrostView = require("@self/FrostView")
const WarmthBar = require("@self/WarmthBar")

--[[
	Shows the player how cold they are: the bar at the top left, the frost, and
	the white screen when they faint.
]]
local Module = {}

function Module:Start()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	HudClientService:Fill("Bars", WarmthBar)
	Vide.mount(FrostView, playerGui)
	Vide.mount(FaintView, playerGui)
end

return Module
