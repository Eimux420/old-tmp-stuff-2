-- Server: lets the driven car fall from 150 studs, tilted a bit more each time, and says when it was put back and why.
local RunService = game:GetService("RunService")
local humanoid = game.Players:GetPlayers()[1].Character.Humanoid
local car = _G.car
local block = car.MassBlock
local out, putBack = {}, 0
for try = 0, 9 do
	humanoid.Sit = false task.wait(1.2)
	block.Anchored = true
	car:PivotTo(CFrame.new(230, 154, 200) * CFrame.Angles(math.rad(try * 4), 0, math.rad(try * 4)))
	task.wait(0.4)
	car.DriverSeat:Sit(humanoid)
	local start, down, up, spin, high, longest = os.clock(), 0, 0, 0, 0, 0
	local back = nil
	while os.clock() - start < 5 do
		local dt = RunService.Heartbeat:Wait()
		if not back and block:GetNetworkOwner() == nil and os.clock() - start > 0.3 then
			back = string.format("PUT BACK after %.2f s at height %.0f", os.clock() - start, block.Position.Y)
			break
		end
		local v, w = block.AssemblyLinearVelocity, block.AssemblyAngularVelocity.Magnitude
		down, up, spin = math.max(down, -v.Y), math.max(up, v.Y), math.max(spin, w)
		high = if w > 12 then high + dt else 0
		longest = math.max(longest, high)
	end
	if back then putBack += 1 task.wait(1.5) end
	table.insert(out, string.format("%d degrees: falls %.0f, up again %.0f studs/s, spins %.1f rad/s, over 12 for %.2f s, up vector %.2f; %s", try * 4, down, up, spin, longest, block.CFrame.UpVector.Y, back or "left alone"))
end
return string.format("%d of 10 put back\n%s", putBack, table.concat(out, "\n"))
