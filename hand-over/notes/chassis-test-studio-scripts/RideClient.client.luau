-- Script with RunContext Client, in the Workspace of a test place. Does what RideServer asks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ask = ReplicatedStorage:WaitForChild("RideAsk", 40)
if not ask then return end
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = game:GetService("Players").LocalPlayer
local virtual = UserInputService:CreateVirtualInput()
local KMH = 0.28 * 3.6
local Do = {}

local shown = {}
ProximityPromptService.PromptShown:Connect(function(prompt) shown[prompt] = true end)
ProximityPromptService.PromptHidden:Connect(function(prompt) shown[prompt] = nil end)

local function getHumanoid() return player.Character and player.Character:FindFirstChildOfClass("Humanoid") end
local function getCar() return workspace:WaitForChild("Kettu", 20) end

function Do.ready()
	player.PlayerGui:WaitForChild("DrivingScreen", 30)
	local character = player.Character or player.CharacterAdded:Wait()
	local root = character:WaitForChild("HumanoidRootPart", 20)
	getCar():WaitForChild("MassBlock", 20)
	local frames, from = 0, os.clock()
	while os.clock() - from < 1 do RunService.RenderStepped:Wait() frames += 1 end
	return `{player.Name}: {UserInputService.PreferredInput.Name}, {frames} frames a second, stands at {root.Position}`
end

function Do.where() return getCar():GetPivot() end

function Do.driver()
	local occupant = getCar().DriverSeat.Occupant
	if not occupant then return "NOBODY" end
	local place = getCar():GetPivot():PointToObjectSpace(occupant.RootPart.Position)
	return string.format("%s at (%.1f, %.1f, %.1f) in the car", occupant.Parent.Name, place.X, place.Y, place.Z)
end

function Do.stand(x, z)
	local frame = getCar():GetPivot()
	player.Character:PivotTo(CFrame.lookAt((frame * CFrame.new(x, 3, z)).Position, (frame * CFrame.new(0, 3, z)).Position))
	task.wait(0.3)
	local camera = workspace.CurrentCamera
	camera.CFrame = CFrame.lookAt(camera.CFrame.Position, (frame * CFrame.new(0, 2, 0.35)).Position)
	task.wait(0.7)
	local out = {}
	for prompt in shown do table.insert(out, `"{prompt.ActionText}" of {prompt.Parent}`) end
	return if #out == 0 then "no prompt" else table.concat(out, ", ")
end

function Do.key(name, time)
	virtual:SendKey(true, Enum.KeyCode[name])
	task.wait(time or 0.1)
	virtual:SendKey(false, Enum.KeyCode[name])
	return "pressed"
end

-- Each line of the plan is a key, when it goes down and when it comes up.
function Do.drive(plan)
	local last = 0
	for _, line in plan do
		last = math.max(last, line[3])
		task.delay(line[2], function() virtual:SendKey(true, Enum.KeyCode[line[1]]) end)
		task.delay(line[3], function() virtual:SendKey(false, Enum.KeyCode[line[1]]) end)
	end
	task.wait(last + 0.1)
	return "driven"
end

local samples = {}
function Do.record(seconds)
	local car, root = getCar(), getHumanoid().RootPart
	local from = os.clock()
	samples = {}
	local connection
	connection = RunService.PreRender:Connect(function(dt)
		table.insert(samples, { workspace:GetServerTimeNow(), dt, car:GetPivot(), root.CFrame, car.MassBlock.AssemblyLinearVelocity })
		if os.clock() - from > seconds then connection:Disconnect() end
	end)
	return "recording"
end

function Do.recorded()
	local first = samples[1]
	local sitsAt = first[3]:PointToObjectSpace(first[4].Position)
	local drift, backwards, longest, fastest, time = 0, 0, 0, 0, 0
	local jumps, track = {}, { { first[1], first[3].X, first[3].Z } }
	for index = 2, #samples do
		local before, now = samples[index - 1], samples[index]
		local moved = now[3].Position - before[3].Position
		time += now[2]
		longest = math.max(longest, now[2])
		fastest = math.max(fastest, now[5].Magnitude * KMH)
		drift = math.max(drift, (now[3]:PointToObjectSpace(now[4].Position) - sitsAt).Magnitude)
		if now[5].Magnitude > 5 and moved:Dot(now[5].Unit) < -0.02 then backwards += 1 end
		table.insert(jumps, (moved - now[5] * now[2]).Magnitude)
		if now[1] - track[#track][1] > 0.1 then table.insert(track, { now[1], now[3].X, now[3].Z }) end
	end
	table.sort(jumps)
	return {
		Track = track,
		Text = string.format("%d frames, %.0f a second, longest %.0f ms, up to %.0f km/h. Sits still within %.3f studs. Car off its even way by %.2f studs in 95 of 100 frames, at most %.2f, backwards %d times",
			#samples, #samples / time, longest * 1000, fastest, drift, jumps[math.ceil(#jumps * 0.95)], jumps[#jumps], backwards),
	}
end

function Do.state()
	local car, humanoid = getCar(), getHumanoid()
	local root = humanoid.RootPart
	local place = car:GetPivot():PointToObjectSpace(root.Position)
	local gui = player.PlayerGui:FindFirstChild("DrivingScreen")
	local context = ReplicatedStorage:FindFirstChild("Driving")
	return string.format("%s: seat %s, %s, at (%.1f, %.1f, %.1f) from the car, up direction %.2f, driving screen %s, driving keys %s, prompts %s, camera %s, gear %s, sees the car at %.0f km/h",
		player.Name, tostring(humanoid.SeatPart), humanoid:GetState().Name, place.X, place.Y, place.Z, root.CFrame.UpVector.Y,
		tostring(gui and gui.Enabled), tostring(context and context.Enabled), tostring(ProximityPromptService.Enabled),
		workspace.CurrentCamera.CameraType.Name, tostring(car:GetAttribute("Gear")), car.MassBlock.AssemblyLinearVelocity.Magnitude * KMH)
end

function Do.errors()
	local out = {}
	for _, entry in game:GetService("LogService"):GetLogHistory() do
		if entry.messageType == Enum.MessageType.MessageError then table.insert(out, string.sub(entry.message, 1, 200)) end
	end
	return if #out == 0 then "none" else table.concat(out, " | ")
end

function Do.leave()
	task.delay(0.1, function() game:GetService("StudioTestService"):LeaveTest() end)
	return "leaving"
end

ask.OnClientInvoke = function(what, ...) return Do[what](...) end
