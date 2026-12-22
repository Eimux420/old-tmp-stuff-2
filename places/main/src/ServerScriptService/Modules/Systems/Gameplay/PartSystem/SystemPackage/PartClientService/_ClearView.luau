--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const StarterGui = game:GetService("StarterGui")
const StarterPlayer = game:GetService("StarterPlayer")

--[[
	Keeps everything out of the way of the close camera: the player's body
	stands still and out of sight, and Roblox's thumbstick, jump button and
	chat window are gone. LetGo puts back what was there.
]]
local Module = {}

type Before = {
	-- How see-through each piece of the body was.
	Pieces: { [Instance]: number },
	HadTouchControls: boolean,
	WasChatOpen: boolean,
}

-- What to put back, while the view is held.
local before: Before? = nil

-- Roblox's switch for walking. Player scripts from before 2026 do not have
-- it, and there the Work mode context still takes the walking keys.
local function setWalking(isOn: boolean)
	local playerModule = StarterPlayer:FindFirstChild("PlayerModule")
	if playerModule and playerModule:IsA("ModuleScript") then
		(require(playerModule) :: any).ControlModule.Enabled = isOn
	end
end

-- The chat window lies over the buttons at the top left, and takes the clicks
-- meant for them. Both calls fail while Roblox still loads it.
local function isChatOpen(): boolean
	local isRead, isOpen = pcall(function(): any
		return StarterGui:GetCore("ChatActive")
	end)
	return isRead and isOpen == true
end

local function setChatOpen(isOpen: boolean)
	pcall(function()
		StarterGui:SetCore("ChatActive", isOpen)
	end)
end

function Module:Hold()
	if before then
		return
	end
	local pieces: { [Instance]: number } = {}
	before = {
		Pieces = pieces,
		HadTouchControls = GuiService.TouchControlsEnabled,
		WasChatOpen = isChatOpen(),
	}
	GuiService.TouchControlsEnabled = false
	setChatOpen(false)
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

function Module:LetGo()
	local held = before
	if held == nil then
		return
	end
	before = nil
	GuiService.TouchControlsEnabled = held.HadTouchControls
	setWalking(true)
	if held.WasChatOpen then
		setChatOpen(true)
	end
	for piece, transparency in held.Pieces do
		-- Parts and decals both have it, but share no class that does.
		(piece :: any).LocalTransparencyModifier = transparency
	end
end

return Module
