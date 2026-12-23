--!strict

const UserInputService = game:GetService("UserInputService")

--[[
	Follows a finger or the mouse from the moment it goes down on a control, so
	a thumb that slides off a button still holds it. On a button a gamepad's A
	counts too.
]]
local Module = {}

-- What ends each press that is followed now.
const stops: { [() -> ()]: true } = {}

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
	local moved: RBXScriptConnection
	local ended: RBXScriptConnection
	local function stop()
		stops[stop] = nil
		moved:Disconnect()
		ended:Disconnect()
		if finish then
			finish()
		end
	end
	moved = UserInputService.InputChanged:Connect(function(changed: InputObject)
		local isMouseMove = isMouse and changed.UserInputType == Enum.UserInputType.MouseMovement
		if changed == input or isMouseMove then
			tell(changed)
		end
	end)
	ended = UserInputService.InputEnded:Connect(function(finished: InputObject)
		local isMouseUp = isMouse and finished.UserInputType == Enum.UserInputType.MouseButton1
		if finished == input or isMouseUp then
			stop()
		end
	end)
	stops[stop] = true
	tell(input)
end

--[[
	Like follow, for a button. A gamepad's A counts too, and has no position on
	the screen, so move gets the corner.
]]
function Module.hold(input: InputObject, move: (position: Vector2) -> (), finish: () -> ())
	if input.KeyCode ~= Enum.KeyCode.ButtonA then
		Module.follow(input, move, finish)
		return
	end
	if input.UserInputState ~= Enum.UserInputState.Begin then
		return
	end
	local ended: RBXScriptConnection
	local function stop()
		stops[stop] = nil
		ended:Disconnect()
		finish()
	end
	ended = UserInputService.InputEnded:Connect(function(finished: InputObject)
		if finished.KeyCode == Enum.KeyCode.ButtonA then
			stop()
		end
	end)
	stops[stop] = true
	move(Vector2.zero)
end

--[[
	Ends every press that is followed now, as if the finger or the mouse had
	come up.
]]
function Module.letGo()
	for stop in stops do
		stop()
	end
end

return Module
