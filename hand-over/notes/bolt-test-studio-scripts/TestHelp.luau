local CollectionService = game:GetService("CollectionService")
local player = game:GetService("Players").LocalPlayer
local Help = {}

local SPOTS = {
	bench1 = { Vector3.new(-50, 3.6, 6.6), Vector3.new(-50, 3.6, 11), Vector3.new(-50, 2.9, 11) },
	bench2 = { Vector3.new(-47, 3.6, 6.6), Vector3.new(-47, 3.6, 11), Vector3.new(-47, 2.9, 11) },
	corner = { Vector3.new(-52.8, 3.6, 6.6), Vector3.new(-52.8, 3.6, 11), Vector3.new(-52.8, 2.9, 11) },
	left = { Vector3.new(-55.2, 3.6, 5.2), Vector3.new(-59.6, 3.6, 4.3), Vector3.new(-59.6, 2.2, 4.3) },
	right = { Vector3.new(-68.8, 3.6, 5.2), Vector3.new(-64.4, 3.6, 4.3), Vector3.new(-64.4, 2.4, 4.3) },
}

function Help.go(name)
	local spot = SPOTS[name]
	local character = player.Character or player.CharacterAdded:Wait()
	character:WaitForChild("HumanoidRootPart")
	character:PivotTo(CFrame.lookAt(spot[1], spot[2]))
	task.wait(0.5)
	workspace.CurrentCamera.CFrame = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, spot[3])
	task.wait(0.4)
end

function Help.items()
	local out = {}
	for _, item in CollectionService:GetTagged("CarPart") do
		local at = item:GetPivot().Position
		table.insert(out, `{item:GetAttribute("Uid")} at {item:GetAttribute("At")} bolts "{item:GetAttribute("Bolts")}" pos {math.round(at.X * 10) / 10}, {math.round(at.Y * 10) / 10}, {math.round(at.Z * 10) / 10}`)
	end
	return table.concat(out, "\n")
end

local function isShown(thing)
	while thing and not thing:IsA("ScreenGui") do
		if thing:IsA("GuiObject") and not thing.Visible then
			return false
		end
		thing = thing.Parent
	end
	return thing ~= nil and thing.Enabled
end

function Help.measure()
	local gui = player.PlayerGui
	local safe = gui.PartMarkers
	local out = { `view {workspace.CurrentCamera.ViewportSize} hud {gui.PartHud.AbsolutePosition} {gui.PartHud.AbsoluteSize} scale {gui.PartHud:FindFirstChildOfClass("UIScale").Scale}` }
	local boxes = {}
	local function add(name, thing, isButton)
		if not isShown(thing) then
			return
		end
		local pos, size = thing.AbsolutePosition, thing.AbsoluteSize
		if thing:IsA("TextLabel") and thing.BackgroundTransparency == 1 then
			local bounds = thing.TextBounds
			local x = pos.X + (size.X - bounds.X) / 2
			local y = if thing.TextYAlignment == Enum.TextYAlignment.Bottom then pos.Y + size.Y - bounds.Y else pos.Y
			pos, size = Vector2.new(x, y), bounds
		end
		table.insert(boxes, { Name = name, Pos = pos, Size = size, IsButton = isButton })
	end
	for _, thing in gui.PartHud:GetDescendants() do
		if thing:IsA("TextButton") then
			add(thing.Name, thing, true)
		elseif thing.Parent == gui.PartHud and (thing.Name == "Title" or thing:IsA("TextLabel")) then
			add(thing.Name, thing, false)
		end
		if thing:IsA("TextLabel") and isShown(thing) and thing.Text ~= "" and not thing.TextFits then
			table.insert(out, `TEXT DOES NOT FIT {thing.Name} "{thing.Text}"`)
		end
	end
	if gui:FindFirstChild("BoltRings") then
		for index, ring in gui.BoltRings.Rings:GetChildren() do
			add("ring" .. index, ring, true)
		end
	end
	for _, pill in gui.PartMarkers:GetChildren() do
		if pill.Name == "Marker" then
			add(`marker "{pill.Words.Text}" {pill.Words.Visible}`, pill, true)
		end
	end
	local jump = gui:FindFirstChild("TouchGui") and gui.TouchGui:FindFirstChild("JumpButton", true)
	if jump and isShown(jump) then
		add("ROBLOX JUMP", jump, true)
	end
	for index, box in boxes do
		table.insert(out, `{box.Name} at {math.round(box.Pos.X)},{math.round(box.Pos.Y)} size {math.round(box.Size.X)}x{math.round(box.Size.Y)} middle {math.round(box.Pos.X + box.Size.X / 2)} {math.round(box.Pos.Y + box.Size.Y / 2)}`)
		if box.IsButton and (box.Size.X < 48 or box.Size.Y < 48) then
			table.insert(out, `   SMALL {box.Name}`)
		end
		local low, high = safe.AbsolutePosition, safe.AbsolutePosition + safe.AbsoluteSize
		if box.Pos.X < low.X or box.Pos.Y < low.Y or box.Pos.X + box.Size.X > high.X + 1 or box.Pos.Y + box.Size.Y > high.Y + 1 then
			table.insert(out, `   OFF SCREEN {box.Name}`)
		end
		for other = index + 1, #boxes do
			local two = boxes[other]
			local isApart = box.Pos.X + box.Size.X <= two.Pos.X or two.Pos.X + two.Size.X <= box.Pos.X or box.Pos.Y + box.Size.Y <= two.Pos.Y or two.Pos.Y + two.Size.Y <= box.Pos.Y
			if not isApart then
				table.insert(out, `   OVERLAP {box.Name} and {two.Name}`)
			end
		end
	end
	return table.concat(out, "\n")
end

return Help
