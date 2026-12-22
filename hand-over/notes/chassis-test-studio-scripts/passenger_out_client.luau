-- Client, during Play, before passenger_out_server. Puts the car on the asphalt lane at a speed, and watches it while the dummy gets out.
local RunService = game:GetService("RunService")
local player = game.Players.LocalPlayer
local car = workspace.Kettu
local block = car.MassBlock
local KMH = 0.28 * 3.6
_G.passengerLog = {}
for _, connection in _G.passengerConnections or {} do connection:Disconnect() end
_G.passengerConnections = {
	player:GetAttributeChangedSignal("TestPlace"):Connect(function()
		local speed = tonumber(string.split(player:GetAttribute("TestPlace"), "|")[1])
		car:PivotTo(CFrame.new(230, 4.05, 500))
		block.AssemblyLinearVelocity = Vector3.new(0, 0, -speed / KMH)
		block.AssemblyAngularVelocity = Vector3.zero
	end),
	player:GetAttributeChangedSignal("TestWatch"):Connect(function()
		local name = player:GetAttribute("TestWatch")
		local from, frame = block.Position, block.CFrame
		local before = block.AssemblyLinearVelocity
		local high, tilt, yaw, aside = 0, 0, 0, 0
		local since = os.clock()
		while os.clock() - since < 1.6 do
			RunService.Heartbeat:Wait()
			high = math.max(high, block.Position.Y - from.Y)
			tilt = math.max(tilt, math.deg(math.acos(math.clamp(block.CFrame.UpVector:Dot(frame.UpVector), -1, 1))))
			yaw = math.max(yaw, math.deg(math.acos(math.clamp(block.CFrame.LookVector:Dot(frame.LookVector), -1, 1))))
			aside = math.max(aside, math.abs(block.Position.X - from.X))
		end
		table.insert(_G.passengerLog, string.format("%-34s jumps %.2f studs, tilts %.1f deg, turns %.1f deg, %.2f studs aside, %.0f -> %.0f km/h", name, high, tilt, yaw, aside, before.Magnitude * KMH, block.AssemblyLinearVelocity.Magnitude * KMH))
	end),
}
return "ready"
