--!strict

const UserInputService = game:GetService("UserInputService")

--[[
	Follows a finger or the mouse from the moment it goes down on a control, so
	a thumb that slides off a button still holds it.
]]
local Module = {}

-- A finger that looks around and slides onto a control does not press it.
local function isPress(input: InputObject): boolean
	local kind = input.UserInputType
	return input.UserInputState == Enum.UserInputState.Begin
		and (kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1)
end

--[[
	Calls move with every new position of a press, the first one included, and
	finish once it ends. Nothing happens for an input that is not a press.
]]
function Module.follow(input: InputObject, move: (position: Vector2) -> (), finish: (() -> ())?)
	if not isPress(input) then
		return
	end
	local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
	local function tell(changed: InputObject)
		move(Vector2.new(changed.Position.X, changed.Position.Y))
	end
	local moved = UserInputService.InputChanged:Connect(function(changed: InputObject)
		local isMouseMove = isMouse and changed.UserInputType == Enum.UserInputType.MouseMovement
		if changed == input or isMouseMove then
			tell(changed)
		end
	end)
	local ended: RBXScriptConnection
	ended = UserInputService.InputEnded:Connect(function(finished: InputObject)
		local isMouseUp = isMouse and finished.UserInputType == Enum.UserInputType.MouseButton1
		if finished == input or isMouseUp then
			moved:Disconnect()
			ended:Disconnect()
			if finish then
				finish()
			end
		end
	end)
	tell(input)
end

return Module
