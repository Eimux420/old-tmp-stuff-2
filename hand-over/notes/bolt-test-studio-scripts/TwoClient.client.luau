local RS = game:GetService("ReplicatedStorage")
local ask = RS:WaitForChild("TwoAsk", 25)
if not ask then return end
local UIS = game:GetService("UserInputService")
local player = game:GetService("Players").LocalPlayer
local Help = require(workspace:WaitForChild("TestHelp"))
local input = UIS:CreateVirtualInput()
input.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
local Do = {}

function Do.ready()
	player.PlayerGui:WaitForChild("PartHud", 20)
	local character = player.Character or player.CharacterAdded:Wait()
	character:WaitForChild("HumanoidRootPart")
	task.wait(1)
	return `{player.Name} {UIS.PreferredInput} view {workspace.CurrentCamera.ViewportSize}`
end

function Do.stand(from, at)
	player.Character:PivotTo(CFrame.lookAt(from, Vector3.new(at.X, from.Y, at.Z)))
	task.wait(0.4)
	workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, at)
	task.wait(0.5)
	return Do.markers()
end

function Do.markers()
	local out = {}
	for text in Help.measure():gmatch('marker "([^"]+)" true') do table.insert(out, "[" .. text .. "]") end
	for text in Help.measure():gmatch('marker "([^"]+)" false') do table.insert(out, text) end
	return if #out == 0 then "no buttons" else table.concat(out, ", ")
end

function Do.key(name, time)
	input:SendKey(true, Enum.KeyCode[name])
	task.wait(time or 0.08)
	input:SendKey(false, Enum.KeyCode[name])
	return "pressed"
end

local function ringAt(index)
	local rings = player.PlayerGui:FindFirstChild("BoltRings")
	local ring = rings and rings.Rings:GetChildren()[index]
	return ring and ring.AbsolutePosition + ring.AbsoluteSize / 2
end

function Do.hold(index, time)
	local at = ringAt(index)
	if not at then return "no ring " .. index end
	input:SendMousePosition(at)
	task.wait(0.05)
	input:SendMouseButton(at, Enum.UserInputType.MouseButton1, true)
	task.wait(time)
	input:SendMouseButton(at, Enum.UserInputType.MouseButton1, false)
	return "held"
end

function Do.rings()
	local out = {}
	local rings = player.PlayerGui:FindFirstChild("BoltRings")
	if not rings then return "no Work mode" end
	for index, ring in rings.Rings:GetChildren() do
		local owner = ring:FindFirstChild("Owner", true)
		if owner and owner.Text ~= "" then
			table.insert(out, `ring {index} has the name "{owner.Text}" in {owner.TextColor3:ToHex()}`)
		end
	end
	return if #out == 0 then "no names on rings" else table.concat(out, ", ")
end

function Do.message()
	local hud = player.PlayerGui.PartHud
	return `message "{if hud.Message.Visible then hud.Message.Text else ""}", title "{hud.Title.Line.Part.Text}" {hud.Title.Line.State.Text}`
end

function Do.items() return Help.items() end
function Do.camera() return `{workspace.CurrentCamera.CameraType} subject {workspace.CurrentCamera.CameraSubject}` end
function Do.measure() return Help.measure() end

function Do.errors()
	local out = {}
	for _, entry in game:GetService("LogService"):GetLogHistory() do
		if entry.messageType == Enum.MessageType.MessageError then table.insert(out, string.sub(entry.message, 1, 200)) end
	end
	return if #out == 0 then "no errors" else table.concat(out, " | ")
end

function Do.leave()
	task.delay(0.2, function() game:GetService("StudioTestService"):LeaveTest() end)
	return "leaving"
end

ask.OnClientInvoke = function(what, ...)
	return Do[what](...)
end
