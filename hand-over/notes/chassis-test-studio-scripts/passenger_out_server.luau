-- Server, during Play, with passenger_out_client running. A dummy gets out beside a player at the wheel, and stays where it was like somebody on a slow connection.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local car = workspace.Kettu
local player = Players:GetPlayers()[1]
local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
local function wait(seconds) local t = os.clock() while os.clock() - t < seconds do RunService.Heartbeat:Wait() end end
local dummy = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
dummy.Name = "Dummy"
dummy:PivotTo(CFrame.new(260, 8, 520))
dummy.Parent = workspace
local rider = dummy:FindFirstChildOfClass("Humanoid")
car.DriverSeat:Sit(humanoid)
wait(1)
local out = { `driver sits: {humanoid.SeatPart}, owner {car.MassBlock:GetNetworkOwner()}` }
local count = 0
local function case(name, speed, isOld, leaves)
	count += 1
	car.PassengerSeat:Sit(rider)
	wait(0.5)
	local made = 0
	for _, child in dummy:GetChildren() do
		if child.Name == "NoCarCollision" then made += #child:GetChildren() if isOld then child:Destroy() end end
	end
	player:SetAttribute("TestPlace", speed .. "|" .. count)
	wait(0.9)
	player:SetAttribute("TestWatch", name .. " " .. count)
	if leaves then
		rider.Sit = false
		local t = os.clock()
		while rider.SeatPart and os.clock() - t < 0.5 do RunService.Heartbeat:Wait() end
		dummy.PrimaryPart:SetNetworkOwner(nil)
		wait(0.5)
		if speed == 0 then dummy:PivotTo(car:GetPivot() * CFrame.new(5.5, 3.5, 0)) end
	end
	wait(1.9)
	table.insert(out, `{name}: {made} pairs, dummy sits {rider.SeatPart}`)
	if rider.SeatPart then rider.Sit = false wait(0.3) end
end
case("stands, OLD", 0, true, true)
case("stands, NEW", 0, false, true)
case("40 km/h, nobody gets out", 40, false, false)
case("40 km/h, OLD", 40, true, true)
case("40 km/h, NEW", 40, false, true)
case("40 km/h, OLD", 40, true, true)
case("40 km/h, NEW", 40, false, true)
dummy:Destroy()
return table.concat(out, "\n")
