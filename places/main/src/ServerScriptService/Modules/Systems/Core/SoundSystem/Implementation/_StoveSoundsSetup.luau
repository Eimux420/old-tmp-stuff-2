--!strict

const SoundClientService = require("../SystemPackage/SoundClientService")
const UseSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
)
const followTag = require("./followTag")

--[[
	The stoves: a match when somebody lights one, and the fire while it burns.
]]
local Module = {}

-- What the ids of the stoves end with
const STOVE = ":Stove$"
-- Seconds in which the fire behind the door has come to this device too
const PATIENCE = 10

local function followStove(door: BasePart): (() -> ())?
	local id = door:GetAttribute(UseSharedService.UseAttributes.Id)
	if not (typeof(id) == "string" and id:find(STOVE)) then
		return nil
	end
	local listener: RBXScriptConnection? = nil
	local isGone = false

	local function burn(fire: Fire)
		if fire.Enabled then
			SoundClientService:SetLoop(id, "StoveFire", { At = door.Position, Volume = 1 })
		else
			SoundClientService:StopLoop(id)
		end
	end

	task.spawn(function()
		local fire = door:WaitForChild("Fire", PATIENCE)
		if isGone or not (fire and fire:IsA("Fire")) then
			return
		end
		burn(fire)
		listener = fire:GetPropertyChangedSignal("Enabled"):Connect(function()
			if fire.Enabled then
				SoundClientService:Play("StoveLight", { At = door.Position })
			end
			burn(fire)
		end)
	end)

	return function()
		isGone = true
		if listener then
			listener:Disconnect()
		end
		SoundClientService:StopLoop(id)
	end
end

function Module:Start()
	followTag(UseSharedService.Tag, followStove)
end

return Module
