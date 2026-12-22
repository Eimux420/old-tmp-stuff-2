-- Script with RunContext Server, in the Workspace of a test place. Plays two players in one car.
local StudioTestService = game:GetService("StudioTestService")
local isAsked, args = pcall(function() return StudioTestService:GetTestArgs() end)
if not isAsked or args ~= "ride" then return end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ask = Instance.new("RemoteFunction")
ask.Name = "RideAsk"
ask.Parent = game:GetService("ReplicatedStorage")

local KMH = 0.28 * 3.6
local began = os.clock()
local report = {}
local function say(text) table.insert(report, string.format("%5.1f s  %s", os.clock() - began, text)) end
local isEnded = false
local function endTest()
	if isEnded then return end
	isEnded = true
	StudioTestService:EndTest(table.concat(report, "\n"))
end
task.delay(170, function() say("STOPPED, it took too long") endTest() end)

local function start(player, what, ...)
	local sent = table.pack(...)
	local call = { Done = false, Answer = "NO ANSWER" }
	task.spawn(function()
		local fine, answer = pcall(function() return ask:InvokeClient(player, what, table.unpack(sent, 1, sent.n)) end)
		call.Answer = if fine then answer else "ERROR " .. tostring(answer)
		call.Done = true
	end)
	return call
end
local function finish(call, time)
	local since = os.clock()
	while not call.Done and os.clock() - since < (time or 15) do task.wait() end
	return call.Answer
end
local function call(player, what, ...) return finish(start(player, what, ...)) end

local car = workspace:WaitForChild("Kettu", 30)
local block = car.MassBlock
local function owner()
	if block.Anchored then return "nobody (anchored)" end
	local who = block:GetNetworkOwner()
	return if who then who.Name else "the server"
end
local function speed() return block.AssemblyLinearVelocity.Magnitude * KMH end
local function sitter(seat)
	local occupant = car[seat].Occupant
	return if occupant then occupant.Parent.Name else "nobody"
end
local function seats() return `driver {sitter("DriverSeat")}, passenger {sitter("PassengerSeat")}, physics by {owner()}` end

-- Looks at the car on the server for a while: the longest step in one frame, how far it rose and leaned.
local function watch()
	local from = car:GetPivot()
	local seen = { Longest = 0, Up = 1, Rise = 0, Frames = 0 }
	local last = from.Position
	local connection = RunService.Heartbeat:Connect(function()
		local now = car:GetPivot()
		seen.Frames += 1
		seen.Longest = math.max(seen.Longest, (now.Position - last).Magnitude)
		seen.Rise = math.max(seen.Rise, math.abs(now.Position.Y - from.Position.Y))
		seen.Up = math.min(seen.Up, now.UpVector.Y)
		last = now.Position
	end)
	return function()
		connection:Disconnect()
		local moved = (car:GetPivot().Position - from.Position).Magnitude
		return string.format("moved %.2f studs, longest step %.2f, up or down %.2f, up direction at least %.3f", moved, seen.Longest, seen.Rise, seen.Up)
	end
end
local function waitUntilStill(most)
	local since = os.clock()
	while speed() > 0.5 and os.clock() - since < most do task.wait() end
	return os.clock() - since
end
local function at(track, time)
	for index = 2, #track do
		local one, two = track[index - 1], track[index]
		if one[1] <= time and time <= two[1] then
			local part = (time - one[1]) / math.max(two[1] - one[1], 1e-6)
			return Vector2.new(one[2] + (two[2] - one[2]) * part, one[3] + (two[3] - one[3]) * part)
		end
	end
	return nil
end

local function play()
	while #Players:GetPlayers() < 1 do task.wait(0.1) end
	local ann = Players:GetPlayers()[1]
	say("ANN " .. tostring(finish(start(ann, "ready"), 40)))

	say("--- Ann takes the car")
	say(`at the door she sees {call(ann, "stand", -6, 0.35)}`)
	call(ann, "key", "E", 0.1)
	task.wait(1)
	say(seats())
	call(ann, "drive", { { "W", 0.4, 3.4 }, { "S", 3.5, 6 } })
	say(string.format("drove off and stopped at z %.0f, %.1f km/h", car:GetPivot().Z, speed()))

	say("--- Ben joins late, while Ann drives")
	StudioTestService:AddPlayers(1)
	while #Players:GetPlayers() < 2 do task.wait(0.05) end
	local ben = if Players:GetPlayers()[1] == ann then Players:GetPlayers()[2] else Players:GetPlayers()[1]
	local isReady = start(ben, "ready")
	call(ann, "drive", { { "W", 0.4, 4 }, { "S", 4.1, 7.5 } })
	say("BEN " .. tostring(finish(isReady, 45)))
	task.wait(0.5)
	local here, annSees, benSees = car:GetPivot(), call(ann, "where"), call(ben, "where")
	if typeof(annSees) == "CFrame" and typeof(benSees) == "CFrame" then
		say(string.format("the car stands at z %.1f. Ann sees it %.3f studs from there, Ben %.3f", here.Z,
			(annSees.Position - here.Position).Magnitude, (benSees.Position - here.Position).Magnitude))
	else
		say(`Ann: {annSees}, Ben: {benSees}`)
	end
	say("Ben sees the driver " .. tostring(call(ben, "driver")))

	say("--- Ben sits down beside Ann")
	say(`at the door he sees {call(ben, "stand", 6, 0.35)}`)
	local before = car:GetPivot()
	local seen = watch()
	call(ben, "key", "E", 0.1)
	task.wait(1.2)
	say(seats())
	say("the car on the server: " .. seen())
	say(string.format("it leans %.2f degrees more", math.deg(math.acos(math.clamp(before.UpVector:Dot(car:GetPivot().UpVector), -1, 1)))))
	say(tostring(call(ben, "state")))

	say("--- Ann drives in curves, and Ben presses her keys")
	local annCall = start(ann, "record", 8.5)
	local benCall = start(ben, "record", 8.5)
	finish(annCall) finish(benCall)
	local drive = start(ann, "drive", { { "W", 0.4, 8 }, { "E", 3.6, 3.7 }, { "D", 1.5, 1.8 }, { "A", 2.2, 2.8 }, { "D", 3.2, 3.5 }, { "A", 5, 5.2 }, { "D", 5.6, 6 }, { "A", 6.4, 6.6 } })
	local presses = start(ben, "drive", { { "S", 2, 3 }, { "R", 4, 4.1 }, { "V", 4.5, 4.6 }, { "X", 5, 5.1 }, { "Q", 5.5, 5.6 } })
	finish(presses)
	say(`after Ben's S, R, V, X and Q: {seats()}, {string.format("%.0f", speed())} km/h`)
	finish(drive)
	local fast = speed()
	local isAnnDone, isBenDone = start(ann, "recorded"), start(ben, "recorded")
	local annSaw, benSaw = finish(isAnnDone), finish(isBenDone)
	if type(annSaw) == "table" and type(benSaw) == "table" then
		say("Ann:  " .. annSaw.Text)
		say("Ben:  " .. benSaw.Text)
		local count, apart, most = 0, 0, 0
		for _, point in benSaw.Track do
			local other = at(annSaw.Track, point[1])
			if other then
				local distance = (other - Vector2.new(point[2], point[3])).Magnitude
				count += 1
				apart += distance
				most = math.max(most, distance)
			end
		end
		say(string.format("at the same time Ben sees the car %.1f studs from where Ann has it, at most %.1f (%d times compared)", apart / math.max(count, 1), most, count))
	else
		say(`Ann: {annSaw}, Ben: {benSaw}`)
	end

	say(string.format("--- Ben jumps out at %.0f km/h", fast))
	seen = watch()
	call(ben, "key", "Space", 0.1)
	task.wait(1.5)
	say(seats())
	say("the car on the server: " .. seen())
	say(tostring(call(ben, "state")))
	call(ann, "drive", { { "S", 0, 3.5 } })
	say(string.format("Ann brakes: %.1f km/h", speed()))

	say("--- Ann gets out, and both want the driver's seat")
	seen = watch()
	call(ann, "key", "X", 0.1)
	task.wait(1.5)
	say(`{seats()}. The car: {seen()}`)
	say(tostring(call(ann, "state")))
	local annGoes, benGoes = start(ann, "stand", -6, -1.6), start(ben, "stand", -6, 1.2)
	say(`Ann sees {finish(annGoes)}, Ben sees {finish(benGoes)}`)
	seen = watch()
	annCall, benCall = start(ann, "key", "E", 0.1), start(ben, "key", "E", 0.1)
	finish(annCall) finish(benCall)
	task.wait(1.2)
	say(`both pressed E: {seats()}. The car: {seen()}`)
	local occupant = car.DriverSeat.Occupant
	local driver = occupant and Players:GetPlayerFromCharacter(occupant.Parent)
	if not driver then say("NOBODY drives") return end
	local other = if driver == ann then ben else ann
	say("the driver: " .. tostring(call(driver, "state")))
	say("the other:  " .. tostring(call(other, "state")))

	say(`--- {other.Name} sits beside, and {driver.Name} leaves the game at full gas`)
	call(other, "stand", 6, 0.35)
	call(other, "key", "E", 0.1)
	task.wait(1)
	say(seats())
	say(`errors of {driver.Name}: {call(driver, "errors")}`)
	start(driver, "drive", { { "W", 0.4, 30 } })
	task.wait(4)
	local name = driver.Name
	seen = watch()
	say(string.format("%.0f km/h, now %s leaves", speed(), name))
	start(driver, "leave")
	local gone = os.clock()
	while #Players:GetPlayers() > 1 and os.clock() - gone < 10 do task.wait() end
	local leftAt, leftSpeed = car:GetPivot().Position, speed()
	say(string.format("gone after %.1f s, the car does %.0f km/h, %s", os.clock() - gone, leftSpeed, seats()))
	local seconds = waitUntilStill(8)
	say(string.format("it stands after %.1f s and %.1f m more", seconds, (car:GetPivot().Position - leftAt).Magnitude * 0.28))
	say("the car on the server: " .. seen())
	say(tostring(call(other, "state")))

	say(`--- {other.Name} takes over`)
	call(other, "key", "Space", 0.1)
	task.wait(1)
	say(`at the door: {call(other, "stand", -6, 0.35)}`)
	call(other, "key", "E", 0.1)
	task.wait(1)
	say(seats())
	call(other, "drive", { { "W", 0.4, 3.4 } })
	say(string.format("drives at %.0f km/h", speed()))
	call(other, "drive", { { "S", 0, 2.5 } })
	say(tostring(call(other, "state")))
	say(`errors of {other.Name}: {call(other, "errors")}`)
end

local fine, problem = xpcall(play, function(text) return `{text}\n{debug.traceback()}` end)
if not fine then say("FAILED " .. tostring(problem)) end
local bad = {}
for _, entry in game:GetService("LogService"):GetLogHistory() do
	if entry.messageType == Enum.MessageType.MessageError then table.insert(bad, string.sub(entry.message, 1, 200)) end
end
say(`errors on the server: {if #bad == 0 then "none" else table.concat(bad, " | ")}`)
endTest()
