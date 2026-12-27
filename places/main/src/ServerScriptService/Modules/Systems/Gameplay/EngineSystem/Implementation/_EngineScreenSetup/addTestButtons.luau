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
		`petrol {string.format("%.1f", engine.Fuel)} L`,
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
	local function addButtons(command: string, changes: { string })
		for _, change in changes do
			DevToolsClientService:AddButton({
				Group = GROUP,
				Text = change,
				OnTap = function()
					DevToolsClientService:Send(command, change)
				end,
			})
		end
	end
	addButtons(ColdStartTest.Command, ColdStartTest.Changes)
	addButtons(ColdStartTest.TankCommand, ColdStartTest.TankChanges)
	addButtons(ColdStartTest.CanCommand, ColdStartTest.CanChanges)
	addButtons(ColdStartTest.PumpCommand, { ColdStartTest.ToPump })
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
