-- Client half of cheat-ten-times.luau, run it before the server's half. Puts the Wi-Fi delay on: end with _G.M.network("Off").
_G.M = require(game.ReplicatedStorage.Packages.Measuring)
local character = game.Players.LocalPlayer.Character
local humanoid = character.Humanoid
-- 200 studs at 1,000 studs a second, each time the server's script asks for it
_G.cheatLink = character:GetAttributeChangedSignal("Cheat"):Connect(function()
	local car = humanoid.SeatPart and humanoid.SeatPart.Parent
	if not car then return end
	local moved = 0
	while moved < 200 do
		local dt = game:GetService("RunService").PreSimulation:Wait()
		local step = math.min(1000 * dt, 200 - moved)
		moved += step
		car:PivotTo(car:GetPivot() + Vector3.new(0, 0, -step))
		car.MassBlock.AssemblyLinearVelocity = Vector3.new(0, 0, -1000)
	end
	car.MassBlock.AssemblyLinearVelocity = Vector3.zero
end)
return _G.M.network("Wifi")
