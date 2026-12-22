-- Client, during Play. Gets out of the seat whenever the test on the server says so.
local player = game.Players.LocalPlayer
if _G.HopLeave then _G.HopLeave:Disconnect() end
_G.HopLeave = player:GetAttributeChangedSignal("TestLeave"):Connect(function()
	local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
	if string.find(player:GetAttribute("TestLeave"), "jump") then humanoid.Jump = true else humanoid.Sit = false end
end)
return "ready"
