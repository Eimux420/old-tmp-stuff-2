--!strict

const ContextActionService = game:GetService("ContextActionService")
const Players = game:GetService("Players")
const UserInputService = game:GetService("UserInputService")

const GAMEPAD = Enum.UserInputType.Gamepad1
const TRIGGER = Enum.KeyCode.ButtonR2

--[[
	The right trigger of a gamepad, on the player's own device. Roblox's walking
	scripts make it click whatever lies under the pointer. What gives gas or
	turns a bolt with it takes it away from them for that long, or a pull would
	press a button too.
]]
local Module = {}

-- By name. Two can overlap for a moment, when one ends as the other begins.
const takers: { [string]: boolean? } = {}
local inputSwitched: RBXScriptConnection? = nil

function Module:IsTaken(): boolean
	return next(takers) ~= nil
end

-- Roblox lets only a player's own device change what the trigger does, and
-- the specs run where there is no player.
local function setClicking(isClicking: boolean)
	if not Players.LocalPlayer then
		return
	end
	if isClicking then
		ContextActionService:BindActivate(GAMEPAD, TRIGGER)
	else
		ContextActionService:UnbindActivate(GAMEPAD, TRIGGER)
	end
end

local function stopClicking()
	if Module:IsTaken() then
		setClicking(false)
	end
end

function Module:Take(taker: string)
	takers[taker] = true
	stopClicking()
	if not inputSwitched then
		-- The older walking scripts bring the click back each time the player
		-- goes from keys to the gamepad. They hear of it now, so wait for them.
		inputSwitched = UserInputService:GetPropertyChangedSignal("PreferredInput")
			:Connect(function()
				task.defer(stopClicking)
			end)
	end
end

--[[
	Makes the trigger click again, unless somebody else still has it.
]]
function Module:GiveBack(taker: string)
	if not takers[taker] then
		return
	end
	takers[taker] = nil
	if Module:IsTaken() then
		return
	end
	if inputSwitched then
		inputSwitched:Disconnect()
		inputSwitched = nil
	end
	setClicking(true)
end

return Module
