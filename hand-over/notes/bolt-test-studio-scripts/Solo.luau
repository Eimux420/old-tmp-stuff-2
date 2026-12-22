local UIS = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local player = game:GetService("Players").LocalPlayer
local Help = require(workspace.TestHelp)
local input = UIS:CreateVirtualInput()
input.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets

local Solo = { Log = {}, Done = false }
local began = 0
local isTouch = false
local wrong = 0

local function say(text) table.insert(Solo.Log, string.format("%5.1f  %s", os.clock() - began, text)) end
local function check(what, isFine, seen)
	if not isFine then wrong += 1 end
	say(`{if isFine then "ok   " else "WRONG"} {what}{if seen then ": " .. tostring(seen) else ""}`)
	return isFine
end
local function waitFor(time, test)
	local since = os.clock()
	while os.clock() - since < time do
		local answer = test()
		if answer then return answer end
		task.wait()
	end
	return test()
end
local function centre(thing) return thing.AbsolutePosition + thing.AbsoluteSize / 2 end
local function press(at, time, isRight)
	if isTouch then
		input:SendTouch(1, Enum.UserInputState.Begin, at)
		task.wait(time)
		input:SendTouch(1, Enum.UserInputState.End, at)
	else
		local button = if isRight then Enum.UserInputType.MouseButton2 else Enum.UserInputType.MouseButton1
		input:SendMousePosition(at)
		task.wait(0.05)
		input:SendMouseButton(at, button, true)
		task.wait(time)
		input:SendMouseButton(at, button, false)
	end
	task.wait(0.2)
end
Solo.press = press
local function key(name, time)
	input:SendKey(true, Enum.KeyCode[name])
	task.wait(time or 0.08)
	input:SendKey(false, Enum.KeyCode[name])
	task.wait(0.1)
end
Solo.key = key
local function shown(thing)
	while thing and not thing:IsA("ScreenGui") do
		if thing:IsA("GuiObject") and not thing.Visible then return false end
		thing = thing.Parent
	end
	return thing ~= nil and thing.Enabled
end
local function button(words)
	for _, thing in player.PlayerGui.PartHud:GetDescendants() do
		if thing:IsA("TextLabel") and thing.Name == "Words" and thing.Text:find(words, 1, true) and shown(thing) then
			return thing:FindFirstAncestorWhichIsA("GuiButton") or thing.Parent
		end
	end
	return nil
end
Solo.button = button
local function marker()
	for _, pill in player.PlayerGui.PartMarkers:GetChildren() do
		if pill.Name == "Marker" and pill.Words.Visible then return pill end
	end
	return nil
end
Solo.marker = marker
local function tapButton(words, keyName, time)
	if isTouch then
		local thing = button(words)
		if not thing then say("WRONG no button " .. words) wrong += 1 return end
		press(centre(thing), time or 0.08)
	else
		key(keyName, time)
	end
end
local function use()
	if isTouch then
		local pill = marker()
		if not pill then say("WRONG no marker to tap") wrong += 1 return end
		press(centre(pill), 0.08)
	else
		key("E")
	end
end
local function message()
	local label = player.PlayerGui.PartHud.Message
	return if label.Visible then label.Text else ""
end
Solo.message = message
local function item(uid)
	for _, one in CollectionService:GetTagged("CarPart") do
		if one:GetAttribute("Uid") == uid then return one end
	end
	return nil
end
Solo.item = item
local function at(uid) local one = item(uid) return one and one:GetAttribute("At") or "gone" end
local function bolts(uid) local one = item(uid) return one and one:GetAttribute("Bolts") or "gone" end
local function rings()
	local gui = player.PlayerGui:FindFirstChild("BoltRings")
	return if gui and gui.Enabled then gui.Rings:GetChildren() else {}
end
local function hold(index, time, isRight)
	local ring = rings()[index]
	if not ring then say("WRONG no ring " .. index) wrong += 1 return end
	press(centre(ring), time, isRight)
end
local function see(from, spot)
	player.Character:PivotTo(CFrame.lookAt(from, Vector3.new(spot.X, from.Y, spot.Z)))
	task.wait(0.45)
	workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, spot)
	task.wait(0.4)
end
local function take(uid, words)
	local spot = item(uid):GetPivot().Position
	local side = if spot.Z > 8 then -1 else 1
	see(Vector3.new(spot.X, 3.6, spot.Z + side * 4.2), spot)
	local pill = marker()
	check(`the marker at {uid}`, pill ~= nil and pill.Words.Text == words, pill and pill.Words.Text)
	use()
	return check(`{uid} is in my hands`, waitFor(1.5, function() return at(uid) == `hands:{player.UserId}` end), at(uid))
end
local function mount(uid, side, slot, words, count)
	Help.go(side)
	local pill = marker()
	check(`the marker at {slot}`, pill ~= nil and pill.Words.Text == words, pill and pill.Words.Text)
	use()
	check(`{uid} is on the car`, waitFor(1.5, function() return at(uid) == `car:v1:{slot}` end), at(uid))
	count = count or 4
	check(`Work mode is open with {count} rings`, waitFor(1.5, function() return #rings() == count and workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable end), #rings())
	task.wait(0.9)
end
local function tightenFour(uid, time)
	for index = 1, 4 do hold(index, time) end
	check(`{uid} is tight`, waitFor(1, function() return bolts(uid) == "8888" end), bolts(uid))
end
local function loosenFour(uid, time)
	if isTouch then tapButton("Loosen", "") end
	for index = 1, 4 do hold(index, time, true) end
	check(`{uid} is loose`, waitFor(1, function() return bolts(uid) == "0000" end), bolts(uid))
end
local function isWalking() return workspace.CurrentCamera.CameraType == Enum.CameraType.Custom and #rings() == 0 end

local function play()
	local fits = function() return player:GetAttribute("Fits_wheel_steel") or 0 end
	say(`{UIS.PreferredInput}, view {workspace.CurrentCamera.ViewportSize}, streaming {workspace.StreamingEnabled}`)
	take("wheel2", "Pick up wheel")
	mount("wheel2", "left", "wheel_fl", "Fit wheel")
	tapButton("Ratchet", "Three")
	tightenFour("wheel2", 0.95)
	check("the first fit counts", fits() == 1, fits())
	check("it says that the sizes show now", waitFor(1, function() return message() == "New: the rings show the bolt sizes." end), message())
	if not isTouch then
		key("E")
		check("E in the Undo time says why not", message() == "Use Undo to take it off again", message())
	end
	check("Lift off takes the place of Undo", waitFor(9, function() return button("Lift off") end) ~= nil)
	tapButton("Lift off", "E")
	check("Lift off with tight bolts says why not", message() == "Loosen all its bolts first", message())
	if not isTouch then
		key("Z")
		check("Z after its time says why not", message() == "Undo works for 10 seconds after you fit a part", message())
	end
	loosenFour("wheel2", 0.75)
	tapButton("Lift off", "E")
	check("Lift off gives the wheel", waitFor(1.5, function() return at("wheel2") == `hands:{player.UserId}` end), at("wheel2"))
	check("Work mode is closed", waitFor(1, isWalking))
	task.wait(0.35)
	tapButton("Drop", "Q")
	check("the wheel is put down", waitFor(1.5, function() return at("wheel2") == "world" end), at("wheel2"))
	task.wait(1)
	local y = item("wheel2"):GetPivot().Position.Y
	check("it fell to the ground", y < 1.6, math.round(y * 100) / 100)
	take("wheel2", "Pick up wheel")
	mount("wheel2", "left", "wheel_fl", "Fit wheel")
	tapButton("Undo", "Z")
	check("Undo gives the wheel", waitFor(1.5, function() return at("wheel2") == `hands:{player.UserId}` end), at("wheel2"))
	check("Work mode is closed", waitFor(1, isWalking))
	mount("wheel2", "left", "wheel_fl", "Fit wheel")
	tightenFour("wheel2", 0.95)
	check("the second fit counts", fits() == 2, fits())
	tapButton("Back", "Q")
	check("Back closes Work mode", waitFor(1, isWalking))
	take("wheel1", "Pick up wheel")
	Help.go("right")
	local pill = marker()
	check("the far wheel says what goes first", pill ~= nil and pill.Words.Text:find("goes on first") ~= nil, pill and pill.Words.Text)
	use()
	task.wait(0.4)
	check("and it stays in my hands", at("wheel1") == `hands:{player.UserId}`, at("wheel1"))
	tapButton("Drop", "Q")
	task.wait(0.8)
	take("corner2", "Pick up front corner")
	mount("corner2", "right", "corner_fr", "Fit front corner", 5)
	for index = 1, 5 do hold(index, 0.95) end
	check("corner2 is tight", waitFor(1, function() return bolts("corner2") == "88888" end), bolts("corner2"))
	tapButton("Back", "Q")
	waitFor(1, isWalking)
	take("wheel1", "Pick up wheel")
	mount("wheel1", "right", "wheel_fr", "Fit wheel")
	tightenFour("wheel1", 0.95)
	check("the third fit counts", fits() == 3, fits())
	check("it says that Tighten all works", waitFor(1, function() return message() == "New: Tighten all works on this part." end), message())
	loosenFour("wheel1", 0.75)
	if isTouch then tapButton("Tighten", "") end
	tapButton("Tighten all", "F", 1.2)
	check("Tighten all did all four", waitFor(5, function() return bolts("wheel1") == "8888" end), bolts("wheel1"))
	tapButton("Back", "Q")
	check("Back closes Work mode", waitFor(1, isWalking))
	tapButton("View", "V")
	task.wait(0.4)
	local far = (workspace.CurrentCamera.CFrame.Position - player.Character.Head.Position).Magnitude
	check("the view is from behind", far > 4, math.round(far * 10) / 10)
	tapButton("View", "V")
end

Solo.take, Solo.mount, Solo.hold, Solo.rings, Solo.bolts, Solo.at, Solo.see, Solo.use = take, mount, hold, rings, bolts, at, see, use
Solo.say, Solo.check, Solo.waitFor, Solo.centre, Solo.tapButton, Solo.shown, Solo.isWalking = say, check, waitFor, centre, tapButton, shown, isWalking
Solo.input = input
function Solo.run(touch, what)
	isTouch = touch
	began = os.clock()
	Solo.Log, Solo.Done, wrong = {}, false, 0
	task.spawn(function()
		local fine, why = pcall(what)
		if not fine then say("BROKE: " .. tostring(why)) wrong += 1 end
		local bad = {}
		for _, entry in game:GetService("LogService"):GetLogHistory() do
			if entry.messageType == Enum.MessageType.MessageError then table.insert(bad, string.sub(entry.message, 1, 200)) end
		end
		say("errors: " .. if #bad == 0 then "none" else table.concat(bad, " | "))
		say(`{wrong} wrong`)
		Solo.Done = true
	end)
end

function Solo.start(touch)
	isTouch = touch
	began = os.clock()
	Solo.Log, Solo.Done, wrong = {}, false, 0
	task.spawn(function()
		local fine, why = pcall(play)
		if not fine then say("BROKE: " .. tostring(why)) wrong += 1 end
		local bad = {}
		for _, entry in game:GetService("LogService"):GetLogHistory() do
			if entry.messageType == Enum.MessageType.MessageError then table.insert(bad, string.sub(entry.message, 1, 200)) end
		end
		say("errors: " .. if #bad == 0 then "none" else table.concat(bad, " | "))
		say(`{wrong} wrong`)
		Solo.Done = true
	end)
end
return Solo
