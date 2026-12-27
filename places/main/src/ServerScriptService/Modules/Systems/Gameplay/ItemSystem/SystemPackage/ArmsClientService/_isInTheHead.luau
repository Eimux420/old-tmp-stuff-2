--!strict

-- With the eyes nearer than this to what they turn around, it is first person.
const NEAR = 1

--[[
	Whether the player looks out of their own head. While the game holds the camera, as
	it does in the van and in Work mode, they don't.
]]
local function isInTheHead(camera: Camera): boolean
	return camera.CameraType == Enum.CameraType.Custom
		and (camera.Focus.Position - camera.CFrame.Position).Magnitude < NEAR
end

return isInTheHead
