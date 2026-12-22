--!strict

const Lighting = game:GetService("Lighting")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const Stats = game:GetService("Stats")

const DevToolsClientService = require("../SystemPackage/DevToolsClientService")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const WorldTest = require("./WorldTest")
const mountPanelAsync = require("@self/panel")

-- Pictures a second are counted over this long.
const COUNT_SECONDS = 0.5

--[[
	The test panel of a developer: the button at the top right, and this
	system's own buttons on it. Other systems add theirs through
	DevToolsClientService.
]]
local Module = {}

local frames, countedSince, picturesASecond = 0, os.clock(), 0

local function countFrame()
	frames += 1
	local seconds = os.clock() - countedSince
	if seconds >= COUNT_SECONDS then
		picturesASecond = frames / seconds
		frames, countedSince = 0, os.clock()
	end
end

local function getLine(): string
	return string.format(
		"%.0f pictures a second, %.0f MB",
		picturesASecond,
		Stats:GetTotalMemoryUsageMb()
	)
end

local function addPlace(text: string, id: string)
	DevToolsClientService:AddButton({
		Group = "Go to",
		Text = text,
		OnTap = function()
			DevToolsClientService:Send(WorldTest.GoCommand, id)
		end,
	})
end

local function addLight(text: string, style: Enum.LightingStyle)
	DevToolsClientService:AddButton({
		Group = "Light on this device",
		Text = text,
		OnTap = function()
			Lighting.LightingStyle = style
		end,
		IsChosen = function()
			return Lighting.LightingStyle == style
		end,
	})
end

local function addBoxes(text: string, count: number)
	DevToolsClientService:AddButton({
		Group = "Test boxes",
		Text = text,
		OnTap = function()
			DevToolsClientService:Send(WorldTest.BoxCommand, tostring(count))
		end,
	})
end

function Module:Init()
	DevToolsClientService:AddLine(getLine)
	addPlace("Village", WorldTest.Village)
	for number, plot in MapSharedService:GetPlots() do
		addPlace(`Farm {number}`, plot.Id)
	end
	addPlace("Old tests", WorldTest.Tests)
	addLight("Realistic", Enum.LightingStyle.Realistic)
	addLight("Soft", Enum.LightingStyle.Soft)
	addBoxes(`{WorldTest.Boxes} more`, WorldTest.Boxes)
	addBoxes("None", 0)
end

function Module:Start()
	if not DevToolsClientService:IsDeveloper(Players.LocalPlayer) then
		return
	end
	RunService.PreRender:Connect(countFrame)
	task.spawn(mountPanelAsync, {
		Groups = DevToolsClientService:GetGroups(),
		Lines = DevToolsClientService:GetLines(),
	})
end

return Module
