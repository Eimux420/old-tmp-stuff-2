-- Server, first of all. Keeps the test car as _G.car and writes down each time the guard puts it back (_G.readHolds()).
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local player = Players:GetPlayers()[1] or Players.PlayerAdded:Wait()
if not player.Character then player.CharacterAdded:Wait() end
workspace:WaitForChild("Kettu", 20)
task.wait(6)
local M = require(game.ReplicatedStorage.Packages.Measuring)
_G.M = M
_G.car = workspace.Kettu
_G.trace, _G.holds = {}, {}
_G.start = os.clock()
local wasHeld = false
local before = nil
-- Writes down each put back, with what the car did in the frames before it
RunService.Heartbeat:Connect(function()
	local block = _G.car.MassBlock
	if not block.Parent or block.Anchored then return end
	local owner = block:GetNetworkOwner()
	local isHeld = owner == nil and _G.car.DriverSeat.Occupant ~= nil
	local now = { os.clock() - _G.start, block.Position, block.AssemblyLinearVelocity, block.AssemblyAngularVelocity.Magnitude }
	if isHeld ~= wasHeld then
		wasHeld = isHeld
		table.insert(_G.holds, string.format("%.2f %s at %.0f, %.0f, %.0f%s", now[1], if isHeld then "PUT BACK" else "given back", block.Position.X, block.Position.Y, block.Position.Z,
			if isHeld and before then string.format(" (the frame before: %.0f, %.0f, %.0f, speed %.0f %.0f %.0f, spin %.1f)", before[2].X, before[2].Y, before[2].Z, before[3].X, before[3].Y, before[3].Z, before[4]) else ""))
	end
	before = now
	if _G.tracing then table.insert(_G.trace, now) end
end)
_G.readHolds = function() local text = #_G.holds == 0 and "none" or table.concat(_G.holds, "; ") _G.holds = {} return text end
return M.sit(CFrame.new(230, 4.05, 300))
