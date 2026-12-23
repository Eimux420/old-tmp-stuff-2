--!strict

const CollectionService = game:GetService("CollectionService")

const EconomyClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyClientService"
)
const EconomySharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomySharedService"
)
const SoundClientService = require("../SystemPackage/SoundClientService")
const UseSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
)

--[[
	Mirja says something in her mumble when you have paid. Its place in the list
	is empty until there is a recording.
]]
local Module = {}

-- Studs from the counter to somebody who buys there
const REACH = 40
-- Seconds until she answers
const PAUSE = 0.4

local function counterNear(position: Vector3): Vector3?
	for _, counter in CollectionService:GetTagged(EconomySharedService.CounterTag) do
		if counter:IsA("BasePart") or counter:IsA("Attachment") then
			local at = UseSharedService.positionOf(counter)
			if (at - position).Magnitude < REACH then
				return at
			end
		end
	end
	return nil
end

function Module:Init()
	EconomyClientService.CashChanged:Connect(function(_cash: number, change: number)
		local camera = workspace.CurrentCamera
		local at = if change < 0 and camera then counterNear(camera.CFrame.Position) else nil
		if at then
			task.delay(PAUSE, function()
				SoundClientService:Play("MirjaMumble", { At = at })
			end)
		end
	end)
end

return Module
