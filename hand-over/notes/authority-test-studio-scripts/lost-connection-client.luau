-- Client, sitting at the wheel after server-setup.luau. Then ask the server for _G.readHolds(): it should say "none".
local M = require(game.ReplicatedStorage.Packages.Measuring)
_G.M = M
local input = game:GetService("UserInputService"):CreateVirtualInput()
local car = game.Players.LocalPlayer.Character.Humanoid.SeatPart.Parent
local block = car.MassBlock
local out = {}
-- Four lost connections of 1, 2, 2.5 and 2.9 seconds
for _, seconds in { 1, 2, 2.5, 2.9 } do
	car:PivotTo(car:GetPivot().Rotation + block.Position) -- keeps its place
	block.AssemblyLinearVelocity = block.CFrame.LookVector * 85
	input:SendKey(true, Enum.KeyCode.W)
	task.wait(0.8)
	local speed = block.AssemblyLinearVelocity
	block.Anchored = true
	task.wait(seconds)
	block.Anchored = false
	car:PivotTo(car:GetPivot() + speed * seconds)
	block.AssemblyLinearVelocity = speed
	local should = block.Position.Z
	task.wait(1.2)
	input:SendKey(false, Enum.KeyCode.W)
	table.insert(out, string.format("%.1f s gone at %.0f studs/s: %.0f studs ahead, z %.0f, and 1.2 s later z %.0f", seconds, speed.Magnitude, speed.Magnitude * seconds, should, block.Position.Z))
	input:SendKey(true, Enum.KeyCode.S) task.wait(1.5) input:SendKey(false, Enum.KeyCode.S)
	task.wait(1.5)
end
return table.concat(out, "\n")
