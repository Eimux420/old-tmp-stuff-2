--!strict

const RunService = game:GetService("RunService")

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)

const LiveConfigServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/LiveConfigSystem/SystemPackage/LiveConfigServerService"
)

const FakeCloud = require("../SystemPackage/FakeCloud")
const FirstDrawers = require("./FirstDrawers")
const SaveSchema = require("./SaveSchema")
const SaveServerService = require("../SystemPackage/SaveServerService")
const SaveTest = require("./SaveTest")

--[[
	Gives the save system the game's schema, and for now a cloud that is only
	in this server's memory. So a farm stays while the server runs, and is gone
	after that. Real saves come with the Phase 1 piece "live-save", which puts
	RobloxStore here.
]]
local Module = {}

const SWITCH = "SaveWritesEnabled"
const WARNING = "saving"
const NOT_SAVED = "Your farm is not being saved right now. We keep trying."

function Module:Init()
	SaveServerService:Use(FakeCloud.new():AddServer().Store, {
		Current = SaveSchema.Current,
		Steps = SaveSchema.Steps,
		Drawers = SaveSchema.Drawers,
		MustHave = FirstDrawers,
	})
	SaveServerService:SetSwitch(function()
		return LiveConfigServerService:IsOn(SWITCH)
	end)
	LiveConfigServerService.Changed:Connect(function(name: string)
		-- So players read at once that nothing is saved, or that it is again.
		if name == SWITCH then
			SaveServerService:WriteAll()
		end
	end)
	SaveServerService.SavingFailed:Connect(function(player: Player, isInTrouble: boolean)
		if isInTrouble then
			HudServerService:Warn(player, WARNING, "Saving", NOT_SAVED)
		else
			HudServerService:EndWarning(player, WARNING)
		end
	end)
	-- The line is for the developer playing in Studio, so live servers stay
	-- quiet.
	if RunService:IsStudio() then
		DevToolsServerService:On(SaveTest.Switch, function()
			LiveConfigServerService:Try(SWITCH, not LiveConfigServerService:IsOn(SWITCH))
		end)
		SaveServerService.FarmOpened:Connect(function(farmId: string, owner: Player)
			print(`[Cold Start] Farm opened: {farmId}, for {owner.Name}`)
		end)
	end
end

return Module
