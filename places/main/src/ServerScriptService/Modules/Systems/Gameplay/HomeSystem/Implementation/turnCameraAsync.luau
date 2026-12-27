--!strict

const RunService = game:GetService("RunService")

-- Roblox's camera keeps the way it looks, so a few frames are enough.
const FRAMES = 5

--[[
	Turns this player's camera. A body that is moved doesn't turn its camera, so somebody
	who is put somewhere else would look the way they did before.
]]
local function turnCameraAsync(look: Vector3)
	for _ = 1, FRAMES do
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, look)
		RunService.PreRender:Wait()
	end
end

return turnCameraAsync
