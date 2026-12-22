-- Client half of seat-exit-server.luau, run it first. Read the result with: return table.concat(_G.out, "\n") .. `\nframes {_G.frames}, wrong {#_G.wrong}, Seated without a seat {_G.noSeat}\n` .. table.concat(_G.wrong, "\n")
local RunService, Players = game:GetService("RunService"), game:GetService("Players")
local input = game:GetService("UserInputService"):CreateVirtualInput()
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid, root = character:WaitForChild("Humanoid"), character:WaitForChild("HumanoidRootPart")
local car = workspace:WaitForChild("Kettu", 20)
local block = car:WaitForChild("MassBlock")
local driving = game.ReplicatedStorage:WaitForChild("Driving")
_G.out, _G.wrong, _G.frames, _G.sitLast, _G.noSeat = {}, {}, 0, 0, 0
local function add(text) table.insert(_G.out, text) end
-- The keys have to be on exactly while the player sits at the wheel, in every frame.
RunService.Heartbeat:Connect(function()
	_G.frames += 1
	local atWheel = humanoid.Sit and humanoid.SeatPart == car.DriverSeat
	if driving.Enabled ~= atWheel then
		table.insert(_G.wrong, `{character:GetAttribute("Step")}: keys {driving.Enabled}, Sit {humanoid.Sit}, Part {humanoid.SeatPart and humanoid.SeatPart.Name}, {humanoid:GetState().Name}`)
	end
end)
humanoid.Seated:Connect(function(is, seat) if is and not seat then _G.noSeat += 1 end end)
-- What the version with every change of Sit would have done, at the same moment.
local standBeside = nil
for _, item in game:GetDescendants() do
	if item.Name == "standBeside" and item:IsA("ModuleScript") then standBeside = require(item) break end
end
local isEarly = false
humanoid:GetPropertyChangedSignal("Sit"):Connect(function()
	if isEarly and not humanoid.Sit and humanoid.SeatPart then
		add(`    Sit is false, SeatPart is still {humanoid.SeatPart.Name}, state {humanoid:GetState().Name}`)
		standBeside(humanoid, humanoid.SeatPart)
	end
end)
character:GetAttributeChangedSignal("Early"):Connect(function() isEarly = character:GetAttribute("Early") end)
character:GetAttributeChangedSignal("Press"):Connect(function()
	local label = character:GetAttribute("Press")
	local place, seat = block.Position, humanoid.SeatPart
	local keys, shift, hop, start, letGo = driving.Enabled, 0, 0, os.clock(), nil
	input:SendKey(true, Enum.KeyCode.X)
	while os.clock() - start < 1.3 do
		RunService.Heartbeat:Wait()
		if os.clock() - start > 0.1 and letGo == nil then input:SendKey(false, Enum.KeyCode.X) letGo = true end
		local way = block.Position - place
		shift, hop = math.max(shift, (way * Vector3.new(1, 0, 1)).Magnitude), math.max(hop, way.Y)
	end
	add(string.format("%s: sat in %s, keys %s; after X: Sit %s, Part %s, keys %s, camera %s, %.1f studs from the seat; the car moved %.2f studs aside and %.2f up", label, seat and seat.Name or "none", tostring(keys), tostring(humanoid.Sit), humanoid.SeatPart and humanoid.SeatPart.Name or "none", tostring(driving.Enabled), workspace.CurrentCamera.CameraType.Name, seat and (root.Position - seat.Position).Magnitude or -1, shift, hop))
end)
character:GetAttributeChangedSignal("Look"):Connect(function()
	add(string.format("%s: Sit %s, Part %s, %s, keys %s, camera %s", character:GetAttribute("Look"), tostring(humanoid.Sit), humanoid.SeatPart and humanoid.SeatPart.Name or "none", humanoid:GetState().Name, tostring(driving.Enabled), workspace.CurrentCamera.CameraType.Name))
end)
return `ready, standBeside found {standBeside ~= nil}, car at {block.Position}`
