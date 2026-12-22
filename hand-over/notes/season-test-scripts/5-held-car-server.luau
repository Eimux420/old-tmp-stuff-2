-- Server, in Play at the lake. Run 5-held-car-client first, get out of the car,
-- press "Turn to ..." on the screen, and run this within a second.
--
-- A car drives over the open field when midnight comes. How far does it move
-- after the turn has let go of it? On 23 December 2026 it was 3.3 studs, all of
-- them between 0.1 and 0.3 seconds after, and with no speed left.
--
-- Don't require VehicleServerService here: a script like this gets its own copy
-- of the module, and that one knows no cars.
local humanoid = game.Players:GetPlayers()[1].Character:FindFirstChildOfClass("Humanoid")
local car
for _, model in workspace:GetChildren() do
	if model:IsA("Model") and model:GetAttribute("VehicleName") == "Kettu" then
		local east = model:GetPivot().Position.X
		if east > -2400 and east < -2100 then
			car = model
		end
	end
end
local block = car.PrimaryPart
car:PivotTo(CFrame.lookAlong(Vector3.new(-2190, 5.2, 350), Vector3.zAxis))
car.DriverSeat:Sit(humanoid)
task.wait(0.9)
local ends = os.clock() + 12
repeat
	workspace:SetAttribute("TryRoll", (workspace:GetAttribute("TryRoll") or 0) + 1)
	task.wait(0.1)
until block.Anchored or os.clock() > ends
task.wait(1.5)
local place = car:GetPivot().Position
repeat
	task.wait()
until not block.Anchored or os.clock() > ends + 10
local out = {}
local from = os.clock()
for _, at in { 0.1, 0.3, 0.6, 1, 2 } do
	task.wait(math.max(0, at - (os.clock() - from)))
	local moved = (car:GetPivot().Position - place).Magnitude
	local speed = block.AssemblyLinearVelocity.Magnitude
	table.insert(out, string.format("%.1f s after: moved %.3f studs, speed %.2f", at, moved, speed))
end
return table.concat(out, "\n")
