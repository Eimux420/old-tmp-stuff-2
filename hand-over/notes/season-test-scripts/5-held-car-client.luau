-- Client, in Play at the lake, before 5-held-car-server: gives the car the
-- player sits in a speed each time the server asks.
workspace:GetAttributeChangedSignal("TryRoll"):Connect(function()
	local humanoid = game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	local car = humanoid.SeatPart and humanoid.SeatPart:FindFirstAncestorOfClass("Model")
	local block = car and car.PrimaryPart
	if block then
		block.AssemblyLinearVelocity = 18 * car:GetPivot().LookVector
	end
end)
return "ready"
