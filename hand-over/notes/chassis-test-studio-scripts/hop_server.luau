-- Server, during Play, with hop_client running. How far the car jumps when somebody gets out, without and with the fix.
local RunService = game:GetService("RunService")
local car = workspace.Kettu
local block = car.PrimaryPart
local player = game.Players:GetPlayers()[1]
local character = player.Character
local humanoid = character:FindFirstChildOfClass("Humanoid")
local hulls = { car.HullLow, car.HullTop }
local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { character }
local function inside()
	for _, hull in hulls do
		if #workspace:GetPartBoundsInBox(hull.CFrame, hull.Size, params) > 0 then return true end
	end
	return false
end
local function wait(seconds) local t = os.clock() while os.clock() - t < seconds do RunService.Heartbeat:Wait() end end
local function folders()
	local found = {}
	for _, child in character:GetChildren() do if child.Name == "NoCarCollision" then table.insert(found, child) end end
	return found
end
local out, count = {}, 0
local function cycle(seatName, how, isOld)
	count += 1
	car[seatName]:Sit(humanoid)
	wait(1.2)
	if not humanoid.SeatPart then table.insert(out, seatName .. ": did not sit") return end
	local pairsMade = 0
	for _, folder in folders() do pairsMade += #folder:GetChildren() if isOld then folder:Destroy() end end
	wait(0.1)
	local from, up = block.Position, block.CFrame.UpVector
	player:SetAttribute("TestLeave", how .. count)
	local t = os.clock()
	while humanoid.SeatPart and os.clock() - t < 1 do RunService.Heartbeat:Wait() end
	local left = os.clock()
	local high, tilt, outsideAt, solidAt = 0, 0, nil, nil
	while os.clock() - left < 1.6 do
		RunService.Heartbeat:Wait()
		high = math.max(high, block.Position.Y - from.Y)
		tilt = math.max(tilt, math.deg(math.acos(math.clamp(block.CFrame.UpVector:Dot(up), -1, 1))))
		if not outsideAt and not inside() then outsideAt = os.clock() - left end
		if not solidAt and #folders() == 0 then solidAt = os.clock() - left end
	end
	local side = car:GetPivot():PointToObjectSpace(character:GetPivot().Position)
	table.insert(out, string.format("%s %-13s %-4s | jumps %.2f studs, tilts %.1f deg | outside after %s s, solid after %s s, %d pairs | stands %.1f aside %.1f up, massless %s",
		if isOld then "OLD" else "NEW", seatName, how, high, tilt,
		if outsideAt then string.format("%.2f", outsideAt) else "-", if solidAt then string.format("%.2f", solidAt) else "never", pairsMade, side.X, side.Y, tostring(character.Head.Massless)))
end
for _ = 1, 4 do cycle("DriverSeat", "x", true) end
cycle("PassengerSeat", "x", true) cycle("RearSeatRight", "jump", true)
for _ = 1, 4 do cycle("DriverSeat", "x", false) end
for _, name in { "PassengerSeat", "RearSeatLeft", "RearSeatRight" } do cycle(name, "x", false) cycle(name, "jump", false) end
return table.concat(out, "\n")
