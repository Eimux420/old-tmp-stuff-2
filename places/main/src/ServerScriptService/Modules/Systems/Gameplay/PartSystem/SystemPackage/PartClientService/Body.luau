--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const StarterPlayer = game:GetService("StarterPlayer")

--[[
	Keeps the player's body out of the way of the close camera: it stands
	still and out of sight, without Roblox's thumbstick and jump button.
	Letting go of it puts back what was there.
]]
local Module = {}

-- How see-through each piece of the body was before, while it is held.
local before: { [Instance]: number }? = nil
local hadTouchControls = true

-- Roblox's switch for walking. Player scripts from before 2026 do not have
-- it, and there the Work mode context still takes the walking keys.
local function setWalking(isOn: boolean)
	local playerModule = StarterPlayer:FindFirstChild("PlayerModule")
	if playerModule and playerModule:IsA("ModuleScript") then
		(require(playerModule) :: any).ControlModule.Enabled = isOn
	end
end

function Module.hold()
	if before then
		return
	end
	local pieces: { [Instance]: number } = {}
	before = pieces
	hadTouchControls = GuiService.TouchControlsEnabled
	GuiService.TouchControlsEnabled = false
	setWalking(false)
	local character = Players.LocalPlayer.Character
	if character then
		for _, piece in character:GetDescendants() do
			if piece:IsA("BasePart") or piece:IsA("Decal") then
				pieces[piece] = piece.LocalTransparencyModifier
				piece.LocalTransparencyModifier = 1
			end
		end
	end
end

function Module.letGo()
	local pieces = before
	if pieces == nil then
		return
	end
	before = nil
	GuiService.TouchControlsEnabled = hadTouchControls
	setWalking(true)
	for piece, transparency in pieces do
		-- Parts and decals both have it, but share no class that does.
		(piece :: any).LocalTransparencyModifier = transparency
	end
end

return Module
