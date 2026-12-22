local Lighting = game:GetService("Lighting")
Lighting.GeographicLatitude = 0
Lighting.ClockTime = 14.2
local opens = { door_l = CFrame.Angles(0, math.rad(-65), 0), door_r = CFrame.Angles(0, math.rad(65), 0), bonnet = CFrame.Angles(math.rad(55), 0, 0) }
for name, turn in opens do
	local model = workspace.Car[name]
	model.PrimaryPart.Color = Color3.fromHex("D9641E")
	model:PivotTo(CFrame.new(model.PrimaryPart.Mount.WorldPosition) * turn)
end
local camera = workspace.CurrentCamera
camera.FieldOfView = 38
camera.CFrame = CFrame.lookAt(Vector3.new(-9.6, 8.4, -17.5), Vector3.new(-0.9, 2.5, -1.6))
task.wait(1.5)
return "open"