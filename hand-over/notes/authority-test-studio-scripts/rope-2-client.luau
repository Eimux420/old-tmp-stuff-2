-- Client. Needs the Wi-Fi delay: _G.M.network("Wifi") before, _G.M.network("Off") after.
-- Drives with the car on the rope while the connection hangs again and again: 0.5 s late, then fast, then late
local n = settings().Network
local input = game:GetService("UserInputService"):CreateVirtualInput()
local mine = game.Players.LocalPlayer.Character.Humanoid.SeatPart.Parent
local block = mine.MassBlock
local from, fastest = block.Position, 0
input:SendKey(true, Enum.KeyCode.W)
task.wait(3)
for hang = 1, 5 do
	n.OutboundNetworkMinDelayMs = 500
	task.wait(0.7)
	n.OutboundNetworkMinDelayMs = 30
	fastest = math.max(fastest, block.AssemblyLinearVelocity.Magnitude)
	task.wait(0.7)
end
input:SendKey(false, Enum.KeyCode.W)
input:SendKey(true, Enum.KeyCode.S) task.wait(2.5) input:SendKey(false, Enum.KeyCode.S)
return string.format("drove %.0f studs with the car on the rope, at most %.0f studs/s", (block.Position - from).Magnitude, fastest)
