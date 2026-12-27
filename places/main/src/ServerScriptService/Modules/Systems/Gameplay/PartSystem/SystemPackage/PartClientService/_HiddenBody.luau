--!strict

const Players = game:GetService("Players")

--[[
	Hides the player's own body from them, so it does not stand between the
	close camera and the car. Show puts back what was there.
]]
local Module = {}

-- How see-through each piece of the body was, while it is hidden.
local pieces: { [Instance]: number }? = nil

function Module:Hide()
	local character = Players.LocalPlayer.Character
	if pieces or character == nil then
		return
	end
	local before: { [Instance]: number } = {}
	for _, piece in character:GetDescendants() do
		if piece:IsA("BasePart") or piece:IsA("Decal") then
			before[piece] = piece.LocalTransparencyModifier
			piece.LocalTransparencyModifier = 1
		end
	end
	pieces = before
end

function Module:Show()
	local before = pieces
	if before == nil then
		return
	end
	pieces = nil
	for piece, transparency in before do
		-- Parts and decals both have it, but share no class that does.
		(piece :: any).LocalTransparencyModifier = transparency
	end
end

return Module
