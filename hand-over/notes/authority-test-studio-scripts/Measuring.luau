-- Measures the driving test in both ways (Workspace.AuthorityMode Automatic or Server). Put it in ReplicatedStorage of the
-- open place as a ModuleScript "Measuring", press Play, and call its functions through the Studio MCP:
--   Server: sit, load, crashes, watchCheat, readCheat, stand       Client: network, press, feel, pilot, jumps, crashHalf, crashSeen, cheat, tow
local Players, RunService, Stats = game:GetService("Players"), game:GetService("RunService"), game:GetService("Stats")
local M = {}
local KMH = 1.008 -- studs a second to km/h
local isServerWay = workspace.AuthorityMode == Enum.AuthorityMode.Server

local function cars()
	local list = {}
	for _, item in workspace:GetChildren() do if item.Name == "Kettu" and item:FindFirstChild("MassBlock") then table.insert(list, item) end end
	return list
end
local function groupOf(item, mine)
	return if item == mine then "mine" elseif item:GetAttribute("RobotLoop") then "robots" elseif item:FindFirstChild("TowRope", true) then "towed" else "parked"
end
local function testCar()
	if RunService:IsServer() then
		if not _G.car then
			local best, near = nil, 30
			for _, item in cars() do local d = (item:GetPivot().Position - Vector3.new(230, 4, 0)).Magnitude if d < near and not item:GetAttribute("RobotLoop") then best, near = item, d end end
			_G.car = best
		end
		return _G.car
	end
	local seat = Players.LocalPlayer.Character.Humanoid.SeatPart
	return seat and seat.Parent
end
M.testCar = testCar
local function put(car, frame)
	car.MassBlock.Anchored = false
	-- As the game does it. Roblox gives a part that is no longer anchored to the nearest player.
	if not isServerWay then car.MassBlock:SetNetworkOwner(nil) end
	car:PivotTo(frame)
	car.MassBlock.AssemblyLinearVelocity, car.MassBlock.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
end
local function bytes()
	local stats = Stats.Network.ServerStatsItem.Stats
	return stats.totalBytesReceived:GetValue(), stats.totalBytesSent:GetValue()
end
local function ping() return math.round(Players.LocalPlayer:GetNetworkPing() * 1000) end
local function sorted(t) table.sort(t) return t end
local function at(t, share) return t[math.max(math.ceil(#t * share), 1)] or 0 end

-- Server ---------------------------------------------------------------------------------------------------------------
function M.stand(position)
	local humanoid = Players:GetPlayers()[1].Character.Humanoid
	humanoid.Sit = false task.wait(1)
	if position then humanoid.Parent:PivotTo(CFrame.new(position)) end
	return "stands"
end
function M.sit(frame)
	local humanoid = Players:GetPlayers()[1].Character.Humanoid
	local car = testCar()
	humanoid.Sit = false task.wait(0.8)
	if frame then put(car, frame) end
	humanoid.Parent:PivotTo(car:GetPivot() * CFrame.new(-8, 4, 0)) task.wait(0.5)
	car.DriverSeat:Sit(humanoid) task.wait(1)
	return `{workspace.AuthorityMode.Name}: sits {car.DriverSeat.Occupant ~= nil}, height {car.MassBlock.Position.Y}`
end
function M.load(seconds)
	local counts, start, beats, steps, n = {}, os.clock(), 0, 0, 0
	while os.clock() - start < seconds do
		RunService.Heartbeat:Wait()
		local second = math.floor(os.clock() - start)
		counts[second] = (counts[second] or 0) + 1
		beats += Stats.HeartbeatTimeMs steps += Stats.PhysicsStepTimeMs n += 1
	end
	local least, total, whole = 999, 0, 0
	for second, c in counts do if second > 0 and second < seconds then least = math.min(least, c) total += c whole += 1 end end
	local speeds, awake = {}, 0
	for _, item in cars() do if not item.MassBlock.Anchored then awake += 1 end table.insert(speeds, string.format("%.0f", item.MassBlock.AssemblyLinearVelocity.Magnitude * KMH)) end
	return string.format("%s server: %.1f heartbeats a second, %d in the slowest second; heartbeat %.1f ms, physics step %.1f ms; %d cars, %d awake; km/h %s", workspace.AuthorityMode.Name, total / whole, least, beats / n, steps / n, #speeds, awake, table.concat(speeds, " "))
end
function M.crashes(first, last, speed)
	local humanoid = Players:GetPlayers()[1].Character.Humanoid
	local mine, parked, out, flings = testCar(), {}, {}, 0
	for _, item in cars() do if groupOf(item, mine) == "parked" then table.insert(parked, item) end end
	for try = first, last do
		humanoid.Sit = false task.wait(0.8)
		local other, place = parked[(try - 1) % #parked + 1], CFrame.new(230, 4.05, 200)
		put(mine, place * CFrame.new((try % 3 - 1) * 2, 0, 45))
		put(other, place * CFrame.Angles(0, math.rad((try - 1) * 36), 0))
		task.wait(0.3)
		mine.DriverSeat:Sit(humanoid) task.wait(1.2)
		workspace:SetAttribute("Crash", try)
		if isServerWay then mine.MassBlock.AssemblyLinearVelocity = Vector3.new(0, 0, -speed / KMH) end
		local start, near, rows = os.clock(), 99, { { mine, 0, 0, 0 }, { other, 0, 0, 0 } }
		while os.clock() - start < 3.5 do
			RunService.Heartbeat:Wait()
			near = math.min(near, (mine.MassBlock.Position - other.MassBlock.Position).Magnitude)
			if os.clock() - start > 0.6 then
				for _, row in rows do
					local b = row[1].MassBlock
					row[2] = math.max(row[2], b.Position.Y - 5.8)
					row[3] = math.max(row[3], b.AssemblyLinearVelocity.Magnitude * KMH)
					row[4] = math.max(row[4], b.AssemblyAngularVelocity.Magnitude)
				end
			end
		end
		local isFling = false
		for _, row in rows do if row[2] > 6 or row[3] > speed * 1.3 or row[4] > 12 then isFling = true end end
		if isFling then flings += 1 end
		table.insert(out, string.format("%d: as near as %.1f; mine up %.1f, %.0f km/h, spin %.1f; other up %.1f, %.0f km/h, spin %.1f%s", try, near, rows[1][2], rows[1][3], rows[1][4], rows[2][2], rows[2][3], rows[2][4], if isFling then "  FLING" else ""))
		put(other, CFrame.new(230 + (try % 2) * 14, 4.05, 300 + try * 25))
	end
	workspace:SetAttribute("Crash", nil)
	return `{workspace.AuthorityMode.Name}: {flings} flings in {last - first + 1} crashes at {speed} km/h\n` .. table.concat(out, "\n")
end
function M.watchCheat()
	local block, rows = testCar().MassBlock, {}
	local start, home = os.clock(), block.Position
	_G.cheatRows = rows
	task.spawn(function()
		while os.clock() - start < 10 do RunService.Heartbeat:Wait() table.insert(rows, { os.clock() - start, (block.Position - home).Magnitude }) end
	end)
	return "watching"
end
function M.readCheat()
	local first, back, most = nil, nil, 0
	for _, row in _G.cheatRows do
		most = math.max(most, row[2])
		if row[2] > 20 and not first then first = row[1] end
		if first and row[2] < 20 and not back then back = row[1] end
	end
	return first and string.format("%s: the server saw it away for %.2f s, at most %.0f studs", workspace.AuthorityMode.Name, (back or 99) - first, most) or string.format("%s: the server never had it away (at most %.1f studs)", workspace.AuthorityMode.Name, most)
end

-- Client ---------------------------------------------------------------------------------------------------------------
function M.network(preset)
	local v = ({ Off = {0,0,0,0,0,0}, Floor = {25,0,0,25,0,0}, Wifi = {30,12,0.2,30,15,0.3}, ["4G"] = {45,20,0.4,55,30,0.5}, ["3G"] = {150,70,0.5,180,90,0.5} })[preset]
	local n = settings().Network
	n.InboundNetworkMinDelayMs, n.InboundNetworkJitterMs, n.InboundNetworkLossPercent = v[1], v[2], v[3]
	n.OutboundNetworkMinDelayMs, n.OutboundNetworkJitterMs, n.OutboundNetworkLossPercent = v[4], v[5], v[6]
	task.wait(4)
	return preset .. ` ping {ping()} ms`
end
function M.press(post)
	local input, camera = game:GetService("UserInputService"):CreateVirtualInput(), workspace.CurrentCamera
	for _, prompt in workspace.DrivingTestGround:GetDescendants() do
		if prompt:IsA("ProximityPrompt") and prompt.ObjectText == post then
			local before = #cars()
			for _ = 1, 4 do
				camera.CFrame = CFrame.lookAt(camera.CFrame.Position, prompt.Parent.Position)
				task.wait(0.7)
				input:SendKey(true, Enum.KeyCode.E) task.wait(0.15) input:SendKey(false, Enum.KeyCode.E)
				task.wait(2)
				if #cars() ~= before then break end
			end
			return `{#cars()} cars`
		end
	end
	return "no such post"
end
function M.feel(tries)
	local input, car = game:GetService("UserInputService"):CreateVirtualInput(), testCar()
	local motor, block = car.MassBlock.wheel_fl, car.MassBlock
	local function yaw() local _, y = motor.Transform:ToEulerAnglesYXZ() return y end
	input:SendKey(true, Enum.KeyCode.W) task.wait(3.5) input:SendKey(false, Enum.KeyCode.W)
	local wheel, turn = {}, {}
	for try = 1, tries do
		local key = if try % 2 == 0 then Enum.KeyCode.A else Enum.KeyCode.D
		task.wait(0.9 + math.random() * 0.1)
		local yaw0, spin0, start = yaw(), block.AssemblyAngularVelocity.Y, os.clock()
		input:SendKey(true, key)
		local seenWheel, seenTurn
		while os.clock() - start < 0.6 do
			RunService.PreRender:Wait()
			if not seenWheel and math.abs(yaw() - yaw0) > 0.004 then seenWheel = (os.clock() - start) * 1000 end
			if not seenTurn and math.abs(block.AssemblyAngularVelocity.Y - spin0) > 0.05 then seenTurn = (os.clock() - start) * 1000 end
		end
		input:SendKey(false, key)
		table.insert(wheel, seenWheel or 999) table.insert(turn, seenTurn or 999)
		if try % 4 == 0 then input:SendKey(true, Enum.KeyCode.W) task.wait(0.5) input:SendKey(false, Enum.KeyCode.W) end
	end
	sorted(wheel) sorted(turn)
	return string.format("%s, ping %d ms: key to wheel %.0f ms in the middle, %.0f at worst; key to the car turning %.0f ms in the middle, %.0f at worst", workspace.AuthorityMode.Name, ping(), at(wheel, 0.5), at(wheel, 1), at(turn, 0.5), at(turn, 1))
end
function M.pilot(seconds, kmh, radius)
	local middle, drv, car = Vector3.new(384, 0, 0), game:GetService("ReplicatedStorage").Driving, testCar()
	local block, flat = car.MassBlock, Vector3.new(1, 0, 1)
	_G.stopPilot = true task.wait(0.1)
	_G.stopPilot, _G.pilotStuds = false, 0
	task.spawn(function()
		local start, before = os.clock(), block.Position
		while os.clock() - start < seconds and not _G.stopPilot and car.Parent do
			RunService.Heartbeat:Wait()
			local frame, p = block.CFrame, block.Position
			_G.pilotStuds += ((p - before) * flat).Magnitude before = p
			local from = (p - middle) * flat
			local angle = math.atan2(from.Z, from.X) + 26 / radius
			local way = (middle + Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius - p) * flat
			local speed = block.AssemblyLinearVelocity:Dot(frame.LookVector) * KMH
			drv.Steer.Touch:Fire(Vector2.new(math.clamp(math.atan2(way:Dot(frame.RightVector), way:Dot(frame.LookVector)) / math.rad(30), -1, 1), 0))
			drv.Throttle.Touch:Fire(math.clamp((kmh - speed) / 6, 0, 1))
			drv.Brake.Touch:Fire(math.clamp((speed - kmh - 4) / 20, 0, 1))
		end
		drv.Steer.Touch:Fire(Vector2.zero) drv.Throttle.Touch:Fire(0) drv.Brake.Touch:Fire(1)
		task.wait(3) drv.Brake.Touch:Fire(0)
	end)
	return "drives"
end
-- A jump: how far a car's place in a frame is from where its speed should have brought it since the last frame. Along
-- the way one physics step more or less is no jump. Frames that took over 25 ms, and the one after them, count apart.
function M.jumps(seconds)
	local mine, tracks = testCar(), {}
	for _, item in cars() do table.insert(tracks, { Block = item.MassBlock, Group = groupOf(item, mine), Status = RunService:GetPredictionStatus(item.MassBlock).Name }) end
	local wrong, redone, why = 0, 0, {}
	local link = RunService.Misprediction:Connect(function(_, list, stats)
		wrong += 1 redone += (stats and stats.ResimulationTime or 0) * 60
		for _, entry in list or {} do
			for _, kind in { entry.Properties or {}, entry.Attributes or {} } do
				for name, values in kind do
					local owner = entry.Instance and (entry.Instance:FindFirstAncestor("Kettu") or entry.Instance)
					local key = (if owner and owner.Name == "Kettu" then groupOf(owner, mine) .. "." else "") .. tostring(entry.Instance) .. "." .. name
					why[key] = why[key] or { 0, "" }
					why[key][1] += 1
					why[key][2] = string.sub(tostring(values.Predicted), 1, 40) .. " | " .. string.sub(tostring(values.Authoritative), 1, 40)
				end
			end
		end
	end)
	local groups, frames, frameMs, start, slowBefore = {}, 0, {}, os.clock(), true
	local got, sent = bytes()
	while os.clock() - start < seconds do
		local dt = RunService.PreRender:Wait()
		local isSlow = dt > 0.025
		frames += 1 table.insert(frameMs, dt * 1000)
		for _, track in tracks do
			local block = track.Block
			if block.Parent then
				local p, v = block.Position, block.AssemblyLinearVelocity
				if track.P then
					local way, mean = p - track.P, (v + track.V) / 2
					local dir = if mean.Magnitude > 1 then mean.Unit else Vector3.zAxis
					local along = way:Dot(dir) - mean.Magnitude * dt
					along = math.max(math.abs(along) - mean.Magnitude / 60, 0)
					local jump = math.sqrt(along ^ 2 + (way - dir * way:Dot(dir)).Magnitude ^ 2)
					local g = groups[track.Group] or { All = {}, Big = 0, Slow = 0 }
					groups[track.Group] = g
					if isSlow or slowBefore then g.Slow = math.max(g.Slow, jump) else table.insert(g.All, jump) if jump > 1 then g.Big += 1 end end
				end
				track.P, track.V = p, v
			end
		end
		slowBefore = isSlow
	end
	link:Disconnect()
	local gotNow, sentNow = bytes()
	sorted(frameMs)
	local out = { string.format("%s, ping %d ms, %.0f s at %.0f km/h: %.0f frames a second, middle %.1f ms, 99%% under %.1f ms; %.1f disagreements a second, %.0f steps done again a second; gets %.1f KB a second, sends %.1f",
		workspace.AuthorityMode.Name, ping(), seconds, mine and mine.MassBlock.AssemblyLinearVelocity.Magnitude * KMH or 0, frames / seconds, at(frameMs, 0.5), at(frameMs, 0.99), wrong / seconds, redone / seconds, (gotNow - got) / 1024 / seconds, (sentNow - sent) / 1024 / seconds) }
	for name, g in groups do
		sorted(g.All)
		table.insert(out, string.format("  %s: worst jump %.2f studs, 99%% under %.2f; %d of %d frames over 1 stud (worst in a slow frame %.2f)", name, at(g.All, 1), at(g.All, 0.99), g.Big, #g.All, g.Slow))
	end
	local count, reasons = {}, {}
	for _, track in tracks do local key = track.Group .. " " .. track.Status count[key] = (count[key] or 0) + 1 end
	for key, n in count do table.insert(out, `  {n} x {key}`) end
	for key, row in why do table.insert(reasons, { row[1], key, row[2] }) end
	table.sort(reasons, function(a, b) return a[1] > b[1] end)
	for index = 1, math.min(#reasons, 8) do table.insert(out, `    {reasons[index][1]} x {reasons[index][2]}: {reasons[index][3]}`) end
	return table.concat(out, "\n")
end
function M.crashHalf(speed)
	if _G.crashLink then _G.crashLink:Disconnect() end
	_G.crashLog, _G.crashTry = {}, nil
	_G.crashLink = workspace:GetAttributeChangedSignal("Crash"):Connect(function()
		local try, mine = workspace:GetAttribute("Crash"), testCar()
		if not try or not mine or _G.crashTry == try then return end
		_G.crashTry = try
		local block = mine.MassBlock
		if not isServerWay then block.AssemblyLinearVelocity = Vector3.new(0, 0, -speed / KMH) end
		local other, best = nil, 60
		for _, item in cars() do if item ~= mine then local d = (item.MassBlock.Position - block.Position).Magnitude if d < best then best = d other = item end end end
		local start, worst, near, tracks = os.clock(), { 0, 0 }, 99, { block, other and other.MassBlock }
		local last = {}
		while os.clock() - start < 3.3 do
			local dt = RunService.PreRender:Wait()
			if other then near = math.min(near, (block.Position - other.MassBlock.Position).Magnitude) end
			for index, b in tracks do
				local p, v, before = b.Position, b.AssemblyLinearVelocity, last[index]
				if before and dt < 0.025 and os.clock() - start > 0.45 then worst[index] = math.max(worst[index], (p - before[1] - (v + before[2]) / 2 * dt).Magnitude) end
				last[index] = { p, v }
			end
		end
		table.insert(_G.crashLog, string.format("%d: seen here as near as %.1f, worst jump of mine %.2f, of the other %.2f studs", try, near, worst[1], worst[2]))
	end)
	return "ready"
end
-- Milliseconds a frame of our scripts and of the physics, over several short captures. Drive while it runs.
function M.profile(captures)
	local LibMP = require("@rbx/LibMP")
	LibMP.Control:SetFrameLimit(256) LibMP.Control:EnableProfiler(true) LibMP.Control:EnableCapture(true)
	local total, calls, worst, frames = {}, {}, {}, 0
	for _ = 1, captures do
		task.wait(1)
		local session = LibMP.Session.OpenFromBuffer(LibMP.Control:CaptureToBufferSync())
		local toMs, first, last = session:FetchGlobalDesc().TickToMsCpu, session:GetFrameIdMin() + 1, session:GetFrameIdMax() - 1
		frames += last - first + 1
		local iter = session:CreateLogIterator()
		iter:Configure({ SkipGpuThreads = true, SkipEvents = true }) iter:RewindTo(first, last)
		local state, names, perFrame = iter:GetState(), {}, {}
		while iter:Step() do
			if state:IsExit() and not state:ThreadStackIsUnderflowed() and not state:ThreadStackWasOverflowed() then
				local id = state:TimerId()
				names[id] = names[id] or session:FetchTimerDesc(id).TimerName
				local name = names[id]
				if string.find(name, "^Vehicle") or name == "worldStep" or name == "AuroraService::resimulate" or name == "physicsSteppedTotal" then
					local ms = (state:Timestamp() - iter:GetCurrentThreadStackElement(state:ThreadStackDepth()):EnterTimestamp()) * toMs
					total[name] = (total[name] or 0) + ms calls[name] = (calls[name] or 0) + 1
					local key = name .. "|" .. state:FrameId()
					perFrame[key] = (perFrame[key] or 0) + ms
					worst[name] = math.max(worst[name] or 0, perFrame[key])
				end
			end
		end
		iter:Dispose() session:Dispose()
	end
	local rows = {}
	for name, ms in total do table.insert(rows, string.format("%s %.2f ms a frame, worst %.2f, %.1f calls", name, ms / frames, worst[name], calls[name] / frames)) end
	table.sort(rows)
	return `{workspace.AuthorityMode.Name}, {frames} frames: ` .. table.concat(rows, "; ")
end
function M.crashSeen() return table.concat(_G.crashLog, "\n") end
function M.cheat()
	local car = testCar()
	local block, home, start, moved, most, back = car.MassBlock, car.MassBlock.Position, os.clock(), 0, 0, nil
	while moved < 200 do
		local dt = RunService.PreSimulation:Wait()
		local step = math.min(1000 * dt, 200 - moved)
		moved += step
		car:PivotTo(car:GetPivot() + Vector3.new(0, 0, -step))
		block.AssemblyLinearVelocity = Vector3.new(0, 0, -1000)
	end
	block.AssemblyLinearVelocity = Vector3.zero
	local done = os.clock() - start
	while os.clock() - start < 4 do
		RunService.PreRender:Wait()
		local away = (block.Position - home).Magnitude
		most = math.max(most, away)
		if away > 20 then back = nil elseif not back then back = os.clock() - start end
	end
	return string.format("%s, ping %d ms: the cheat took %.2f s and got at most %.0f studs on this device, which had it back %s s after the start", workspace.AuthorityMode.Name, ping(), done, most, back and string.format("%.2f", back) or "never")
end
function M.tow(seconds)
	local mine, towed = testCar(), nil
	for _, item in cars() do if item:FindFirstChild("TowRope", true) then towed = item end end
	if not towed then return "no car on a rope" end
	local rope = towed:FindFirstChild("TowRope", true)
	local longest, shortest, start, studs, sum, n, rows = 0, 99, os.clock(), _G.pilotStuds, 0, 0, { { mine, 0, 0, 0 }, { towed, 0, 0, 0 } }
	while os.clock() - start < seconds and rope.Parent do
		RunService.PreRender:Wait()
		local length = (rope.Attachment0.WorldPosition - rope.Attachment1.WorldPosition).Magnitude
		longest, shortest = math.max(longest, length), math.min(shortest, length)
		for _, row in rows do
			local b = row[1].MassBlock
			row[2] = math.max(row[2], b.Position.Y - 5.8) row[3] = math.max(row[3], b.AssemblyLinearVelocity.Magnitude * KMH) row[4] = math.max(row[4], b.AssemblyAngularVelocity.Magnitude)
		end
		sum += towed.MassBlock.AssemblyLinearVelocity.Magnitude * KMH n += 1
	end
	return string.format("%s, ping %d ms: %.0f s, %.0f m, towed at %.0f km/h on average; rope %.1f to %.1f studs (18 is tight), still there: %s; mine up %.1f, at most %.0f km/h, spin %.1f; towed up %.1f, at most %.0f km/h, spin %.1f",
		workspace.AuthorityMode.Name, ping(), os.clock() - start, (_G.pilotStuds - studs) * 0.28, sum / n, shortest, longest, tostring(rope.Parent ~= nil), rows[1][2], rows[1][3], rows[1][4], rows[2][2], rows[2][3], rows[2][4])
end
return M
