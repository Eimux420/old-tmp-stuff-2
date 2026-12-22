-- Client half of jump-out-server.luau, run it before the server's half. Puts the Wi-Fi delay on: end with _G.M.network("Off").
local M = require(game.ReplicatedStorage.Packages.Measuring)
_G.M = M
-- The cheat waits for the word of the server's script, then teleports the car and gets out after so many seconds.
local character = game.Players.LocalPlayer.Character
local humanoid = character.Humanoid
_G.jumpOut = character:GetAttributeChangedSignal("JumpOut"):Connect(function()
	local wait = character:GetAttribute("JumpOut")
	local car = humanoid.SeatPart and humanoid.SeatPart.Parent
	if not car then return end
	car:PivotTo(car:GetPivot() + Vector3.new(0, 0, -400))
	car.MassBlock.AssemblyLinearVelocity = Vector3.new(0, 0, -10)
	if wait % 1 > 0 then task.wait(wait % 1) end
	humanoid.Sit = false
end)
return M.network("Wifi")
