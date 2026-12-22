local StudioTestService = game:GetService("StudioTestService")
local ok, args = pcall(function() return StudioTestService:GetTestArgs() end)
if not ok or type(args) ~= "string" or not args:find("twoPlayers") then return end
local wantsPicture = args:find("picture") ~= nil

local Players = game:GetService("Players")
local ask = Instance.new("RemoteFunction")
ask.Name = "TwoAsk"
ask.Parent = game:GetService("ReplicatedStorage")

local began = os.clock()
local report = {}
local function say(text)
	table.insert(report, `{string.format("%5.1f", os.clock() - began)} s  {text}`)
end
local function start(player, what, ...)
	local args = table.pack(...)
	local call = { Done = false, Answer = "NO ANSWER" }
	task.spawn(function()
		local fine, answer = pcall(function() return ask:InvokeClient(player, what, table.unpack(args, 1, args.n)) end)
		call.Answer = if fine then tostring(answer) else "ERROR " .. tostring(answer)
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
local function item(uid)
	for _, one in game:GetService("CollectionService"):GetTagged("CarPart") do
		if one:GetAttribute("Uid") == uid then return one end
	end
end
local function wheel() 
	for _, one in game:GetService("CollectionService"):GetTagged("CarPart") do
		if one:GetAttribute("At") == "car:v1:wheel_fl" then return one end
	end
end
local function turns(model)
	local out = {}
	for bolt = 1, 4 do
		local id = model:GetAttribute("Turn" .. bolt)
		local who = if id then Players:GetPlayerByUserId(id) else nil
		table.insert(out, if id then (if who then who.Name else tostring(id)) else "-")
	end
	return `bolts "{model:GetAttribute("Bolts")}" hands {table.concat(out, " ")}`
end

local function play()
	while #Players:GetPlayers() < 2 do task.wait(0.2) end
	local both = Players:GetPlayers()
	table.sort(both, function(one, two) return one.UserId < two.UserId end)
	local a, b = both[1], both[2]
	say(`two players: {a.Name} {a.UserId}, {b.Name} {b.UserId}`)
	local readyA, readyB = start(a, "ready"), start(b, "ready")
	say(finish(readyA, 40))
	say(finish(readyB, 40))

	-- Both want the same wheel in the same moment, from both sides of the bench.
	local over = Vector3.new(-47.2, 3.2, 11)
	local goA = start(a, "stand", Vector3.new(-47.2, 3.6, 6.6), over)
	local goB = start(b, "stand", Vector3.new(-47.2, 3.6, 15.4), over)
	say(`{a.Name} sees {finish(goA)}`)
	say(`{b.Name} sees {finish(goB)}`)
	local one, two = start(a, "key", "E"), start(b, "key", "E")
	finish(one) finish(two)
	task.wait(0.7)
	say("after both pressed E: " .. item("wheel2"):GetAttribute("At") .. ", " .. item("wheel1"):GetAttribute("At"))
	local holder = Players:GetPlayerByUserId(tonumber((item("wheel2"):GetAttribute("At") or ""):match("hands:(%-?%d+)")) or 0)
	if not holder then say("nobody has wheel2") return end
	local other = if holder == a then b else a
	say(`{holder.Name} has it. {other.Name} sees {call(other, "markers")}`)
	if (item("wheel1"):GetAttribute("At") or ""):find("hands") then
		call(other, "key", "Q")
		task.wait(0.8)
		say(`{other.Name} took the other wheel and puts it down: {item("wheel1"):GetAttribute("At")}`)
	end

	-- One fits it, the other opens Work mode on the same wheel.
	local at = Vector3.new(-59.6, 2.2, 4.3)
	say(`{holder.Name} at the car sees {call(holder, "stand", Vector3.new(-55.2, 3.6, 4.2), at)}`)
	call(holder, "key", "E")
	task.wait(1.4)
	say(`{holder.Name}: {call(holder, "message")}`)
	say(`{other.Name} at the car sees {call(other, "stand", Vector3.new(-55.4, 3.6, 7.6), at)}`)
	call(other, "key", "E")
	task.wait(1.4)
	say(`{other.Name}: {call(other, "message")}`)
	local model = wheel()
	if not model then say("the wheel is not on the car") return end

	-- Two bolts at the same time.
	local since = os.clock()
	local first, second = start(holder, "hold", 1, 2.9), start(other, "hold", 3, 2.9)
	task.wait(1.4)
	say("both hold: " .. turns(model))
	say(`   {holder.Name} sees {call(holder, "rings")}`)
	say(`   {other.Name} sees {call(other, "rings")}`)
	while model:GetAttribute("Bolts") ~= "8080" and os.clock() - since < 5 do task.wait() end
	say(`   {turns(model)} after {string.format("%.2f", os.clock() - since)} s`)
	finish(first) finish(second)
	task.wait(0.3)

	-- Two players on one bolt.
	first = start(holder, "hold", 2, 2.9)
	task.wait(0.8)
	second = start(other, "hold", 2, 0.5)
	task.wait(0.35)
	say(`{other.Name} presses the bolt of {holder.Name}: {call(other, "message")}, {turns(model)}`)
	finish(second) finish(first)
	task.wait(0.3)
	say("   then " .. turns(model))

	if wantsPicture then
		workspace:SetAttribute("Picture", true)
		local waited = os.clock()
		while workspace:GetAttribute("Picture") and os.clock() - waited < 60 do
			-- Loosen and tighten by turns, so there is something to see.
			first, second = start(holder, "hold", 4, 1.5), start(other, "hold", 4, 0.1)
			finish(first) finish(second)
		end
		say("pictures done")
	end

	-- One leaves in the middle of a turn.
	first = start(holder, "hold", 4, 3)
	task.wait(0.9)
	say(`{holder.Name} turns bolt 4 and leaves: {turns(model)}`)
	local left = holder.Name
	call(holder, "leave")
	local gone = os.clock()
	while #Players:GetPlayers() > 1 and os.clock() - gone < 8 do task.wait() end
	task.wait(0.3)
	say(`   {left} is gone ({#Players:GetPlayers()} player left): {turns(model)}`)
	say(`   {other.Name} sees {call(other, "rings")}`)
	call(other, "hold", 4, 2.9)
	task.wait(0.3)
	say(`   {other.Name} finishes it: {turns(model)}, {call(other, "message")}, fits {other:GetAttribute("Fits_wheel_steel")}`)
	call(other, "key", "Q")
	task.wait(0.8)
	say(`   {other.Name} steps back: {call(other, "camera")}, {call(other, "rings")}`)
	say(`errors for {other.Name}: {call(other, "errors")}`)
	local bad = {}
	for _, entry in game:GetService("LogService"):GetLogHistory() do
		if entry.messageType == Enum.MessageType.MessageError then table.insert(bad, string.sub(entry.message, 1, 200)) end
	end
	say("errors on the server: " .. if #bad == 0 then "none" else table.concat(bad, " | "))
end

local fine, why = pcall(play)
if not fine then say("THE TEST BROKE: " .. tostring(why)) end
StudioTestService:EndTest(table.concat(report, "\n"))
