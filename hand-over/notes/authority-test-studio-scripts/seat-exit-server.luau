-- Server: every seat once, three times the Roblox fault, six times with four new bodies, three times "moved too early". About a minute.
local Players = game:GetService("Players")
local character = Players:GetPlayers()[1].Character
local humanoid = character.Humanoid
local car = workspace.Kettu
local driver = car.DriverSeat
local rig = Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
local frames, start = 0, os.clock()
local count = game:GetService("RunService").Heartbeat:Connect(function() frames += 1 end)
local function say(text) character:SetAttribute("Step", text) end
local function near() humanoid.Sit = false task.wait(0.5) character:PivotTo(driver.CFrame * CFrame.new(-7, 3, 0)) task.wait(0.5) end
local function sitAndLeave(seat, label)
	say(label) seat:Sit(humanoid) task.wait(1.2)
	character:SetAttribute("Press", label) task.wait(1.6)
end
near()
for _, seat in car:GetChildren() do
	if seat:IsA("Seat") then sitAndLeave(seat, seat.Name) near() end
end
for try = 1, 3 do
	say(`fault {try}`) driver:Sit(humanoid)
	local weld = driver:FindFirstChild("SeatWeld")
	if weld then weld:Destroy() end
	task.wait(1.2) character:SetAttribute("Look", `fault {try}`) task.wait(0.1)
	sitAndLeave(driver, `same seat after fault {try}`) near()
end
for try = 1, 6 do
	local bodies = {}
	for index = 1, 4 do
		local body = rig:Clone()
		body.Name = "NewBody"
		body:PivotTo(driver.CFrame * CFrame.new(-20 - index * 6, 3, 0))
		body.Parent = workspace
		table.insert(bodies, body)
	end
	sitAndLeave(driver, `with four new bodies {try}`)
	for _, body in bodies do body:Destroy() end
end
near()
character:SetAttribute("Early", true)
for try = 1, 3 do sitAndLeave(driver, `player moved as Sit turns false {try}`) near() end
character:SetAttribute("Early", false)
say("done")
rig:Destroy() count:Disconnect()
return string.format("done, server at %.0f heartbeats a second", frames / (os.clock() - start))
