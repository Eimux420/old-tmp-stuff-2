-- Server, in Play at the lake: how far does a car roll that was held while it
-- drove? With the cure in both vehicle services every answer is under 0.01.
local VehicleServerService = require(
	game.ServerScriptService.Modules.Systems.Gameplay.VehicleSystem.SystemPackage.VehicleServerService
)
local humanoid = game.Players:GetPlayers()[1].Character:FindFirstChildOfClass("Humanoid")
local car
for _, model in workspace:GetChildren() do
	if
		model:IsA("Model")
		and model:GetAttribute("VehicleName") == "Kettu"
		and model:GetPivot().Position.X < -2290
	then
		car = model
	end
end
local home = CFrame.lookAlong(Vector3.new(-2299, 4.9844, -12), Vector3.zAxis)
local out = {}
for try = 1, 5 do
	if car.DriverSeat.Occupant ~= humanoid then
		car.DriverSeat:Sit(humanoid)
		task.wait(1.5)
	end
	workspace:SetAttribute("TryRoll", (workspace:GetAttribute("TryRoll") or 0) + 1)
	task.wait(0.15)
	VehicleServerService:HoldCars()
	car:PivotTo(home)
	task.wait(1.5)
	VehicleServerService:LetGoOfCars()
	task.wait(1.8)
	local moved = (car:GetPivot().Position - home.Position).Magnitude
	table.insert(out, string.format("try %d: rolled %.3f studs", try, moved))
end
return table.concat(out, "\n")
