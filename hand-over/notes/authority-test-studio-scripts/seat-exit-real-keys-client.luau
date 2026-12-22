-- Client: E and X with real key presses, 5 times without delay and 5 times with a 4G delay. The player stands beside the car.
local input, camera = game:GetService("UserInputService"):CreateVirtualInput(), workspace.CurrentCamera
local car = workspace.Kettu
local seat, block = car.DriverSeat, car.MassBlock
local character = game.Players.LocalPlayer.Character
local humanoid, root = character.Humanoid, character.HumanoidRootPart
local driving = game.ReplicatedStorage.Driving
local network = settings().Network
local function key(code, seconds) input:SendKey(true, code) task.wait(seconds) input:SendKey(false, code) end
key(Enum.KeyCode.X, 0.15)
task.wait(1.5)
local out = {}
for _, preset in { { "no delay", 0, 0, 0, 0, 0, 0 }, { "4G", 45, 20, 0.4, 55, 30, 0.5 } } do
	network.InboundNetworkMinDelayMs, network.InboundNetworkJitterMs, network.InboundNetworkLossPercent = preset[2], preset[3], preset[4]
	network.OutboundNetworkMinDelayMs, network.OutboundNetworkJitterMs, network.OutboundNetworkLossPercent = preset[5], preset[6], preset[7]
	task.wait(1)
	local sat, got, slowest, far, hop = 0, 0, 0, 0, 0
	for _ = 1, 5 do
		for _ = 1, 3 do
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, seat.Position)
			task.wait(0.6)
			key(Enum.KeyCode.E, 0.3)
			task.wait(1.2)
			if humanoid.SeatPart then break end
		end
		if humanoid.SeatPart and driving.Enabled then sat += 1 end
		task.wait(0.5)
		local height, start = block.Position.Y, os.clock()
		key(Enum.KeyCode.X, 0.1)
		while driving.Enabled and os.clock() - start < 3 do task.wait() end
		if not driving.Enabled and not humanoid.SeatPart then got += 1 slowest = math.max(slowest, os.clock() - start) end
		local since = os.clock()
		while os.clock() - since < 1.2 do hop = math.max(hop, block.Position.Y - height) task.wait() end
		far = math.max(far, (root.Position - seat.Position).Magnitude)
	end
	table.insert(out, string.format("%s: sat down with keys %d of 5, got out %d of 5, at most %.0f ms after X, stands %.1f studs away, the car hops %.2f studs", preset[1], sat, got, slowest * 1000, far, hop))
end
for _, name in { "InboundNetworkMinDelayMs", "InboundNetworkJitterMs", "InboundNetworkLossPercent", "OutboundNetworkMinDelayMs", "OutboundNetworkJitterMs", "OutboundNetworkLossPercent" } do network[name] = 0 end
local before = root.Position
key(Enum.KeyCode.S, 1)
table.insert(out, string.format("walks %.0f studs in 1 s, keys %s", (root.Position - before).Magnitude, tostring(driving.Enabled)))
return table.concat(out, "\n")
