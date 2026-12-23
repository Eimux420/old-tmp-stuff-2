--!strict

const ColdStartTest = require("../ColdStartTest")
const Controls = require("./Controls")
const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const EngineClientService = require("../../SystemPackage/EngineClientService")

const GROUP = "Engine"

local function getLine(): string
	local engine = EngineClientService:GetDriven()
	if engine == nil then
		return "Engine: sit down in a van"
	end
	local state = engine.State
	local parts = {
		`Engine: {string.lower(state.Phase)}`,
		`{math.round(state.Temperature)} °C`,
		`battery {math.round(state.Charge)}%`,
	}
	if state.FirstTry > 0 then
		table.insert(parts, "first start")
	end
	if not engine.Setup.HasChokeHelper then
		table.insert(parts, "no choke helper")
	end
	if Controls.IsTapStart() then
		table.insert(parts, "tap start")
	end
	return table.concat(parts, ", ")
end

--[[
	Puts the buttons that try the cold start on the test panel. Most of them ask
	the server, which picks the engine.
]]
local function addTestButtons()
	DevToolsClientService:AddLine(getLine)
	for _, change in ColdStartTest.Changes do
		DevToolsClientService:AddButton({
			Group = GROUP,
			Text = change,
			OnTap = function()
				DevToolsClientService:Send(ColdStartTest.Command, change)
			end,
		})
	end
	DevToolsClientService:AddButton({
		Group = GROUP,
		Text = "Helper lights",
		OnTap = function()
			Controls.HasHelper(not Controls.HasHelper())
		end,
	})
	DevToolsClientService:AddButton({
		Group = GROUP,
		Text = "Tap start",
		OnTap = function()
			Controls.IsTapStart(not Controls.IsTapStart())
		end,
	})
end

return addTestButtons
