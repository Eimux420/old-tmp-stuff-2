-- Server, in Play: puts the player in front of the board "SEASON TEST".
local Players = game:GetService("Players")
local ends = os.clock() + 20
local function body()
	local player = Players:GetPlayers()[1]
	return player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
repeat
	task.wait(0.2)
until body() or os.clock() > ends
task.wait(2)
Players:GetPlayers()[1].Character:PivotTo(
	CFrame.lookAt(Vector3.new(-37.5, 3, -44), Vector3.new(-47.5, 3, -55.5))
)
return "there"
