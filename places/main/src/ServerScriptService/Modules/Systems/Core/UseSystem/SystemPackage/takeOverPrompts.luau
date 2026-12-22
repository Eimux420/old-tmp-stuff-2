--!strict

local function takeOver(prompt: ProximityPrompt)
	-- Without a key and a look of its own, only our button can press it.
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.KeyboardKeyCode = Enum.KeyCode.None
	prompt.GamepadKeyCode = Enum.KeyCode.None
	-- Otherwise Roblox tells a device only about the nearest one.
	prompt.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow
end

--[[
	Takes the key and the look away from every ProximityPrompt in the world, now
	and later. Roblox still finds the ones in reach, and its Triggered event
	still comes on the server. The one button presses them instead of the player.
]]
local function takeOverPrompts()
	workspace.DescendantAdded:Connect(function(thing: Instance)
		if thing:IsA("ProximityPrompt") then
			takeOver(thing)
		end
	end)
	for _, thing in workspace:GetDescendants() do
		if thing:IsA("ProximityPrompt") then
			takeOver(thing)
		end
	end
end

return takeOverPrompts
