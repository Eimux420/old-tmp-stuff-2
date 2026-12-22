--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const ProximityPromptService = game:GetService("ProximityPromptService")
const StarterGui = game:GetService("StarterGui")

const LoanBook = require("./LoanBook")

const WALKING_FIELD_OF_VIEW = 70

--[[
	Lends out what Roblox controls on this player's device, and gives it back:

		PlayerControls:Borrow("Seat", { "Camera", "Thumbstick", "Jump" })
		PlayerControls:GiveBack("Seat")

	A seat, a close view and a menu can all want the same thing, and end in any
	order. So nobody sets these by hand. Each thing goes back to normal once
	nobody has it any more.

	Whoever borrows the camera places it in every frame. Once it is back, it
	follows the player's body again.
]]
local Module = {}

export type Control =
	"Camera"
	| "Thumbstick" -- with Roblox's jump button, on a touch screen
	| "Chat" -- the open chat window. Its button stays
	| "Jump" -- by any key or button
	| "SeatButtons" -- every ProximityPrompt, such as those of the seats

local function takeCamera(): () -> ()
	-- Roblox takes the camera back with a new body, and may bring another one.
	local typeConnection: RBXScriptConnection? = nil
	local function hold()
		if typeConnection then
			typeConnection:Disconnect()
			typeConnection = nil
		end
		local camera = workspace.CurrentCamera
		if camera then
			camera.CameraType = Enum.CameraType.Scriptable
			typeConnection = camera:GetPropertyChangedSignal("CameraType"):Connect(function()
				camera.CameraType = Enum.CameraType.Scriptable
			end)
		end
	end
	hold()
	local cameraConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hold)
	return function()
		cameraConnection:Disconnect()
		if typeConnection then
			typeConnection:Disconnect()
		end
		local current = workspace.CurrentCamera
		if current then
			current.CameraType = Enum.CameraType.Custom
			current.FieldOfView = WALKING_FIELD_OF_VIEW
		end
	end
end

local function takeThumbstick(): () -> ()
	GuiService.TouchControlsEnabled = false
	return function()
		GuiService.TouchControlsEnabled = true
	end
end

local function takeSeatButtons(): () -> ()
	ProximityPromptService.Enabled = false
	return function()
		ProximityPromptService.Enabled = true
	end
end

-- Both calls fail while Roblox still loads the chat.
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

local function takeChat(): () -> ()
	-- Who had closed it finds it closed.
	local wasOpen = isChatOpen()
	setChatOpen(false)
	return function()
		if wasOpen then
			setChatOpen(true)
		end
	end
end

local function setJumping(character: Model?, isOn: boolean)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, isOn)
	end
end

local function takeJump(): () -> ()
	local player = Players.LocalPlayer
	local isTaken = true
	-- A body can come before its Humanoid does.
	local function stopJumping(character: Model)
		character:WaitForChild("Humanoid")
		if isTaken then
			setJumping(character, false)
		end
	end
	if player.Character then
		task.spawn(stopJumping, player.Character)
	end
	-- A new body could jump again.
	local connection = player.CharacterAdded:Connect(stopJumping)
	return function()
		isTaken = false
		connection:Disconnect()
		setJumping(player.Character, true)
	end
end

const book = LoanBook.new({
	Camera = { Take = takeCamera },
	Thumbstick = { Take = takeThumbstick },
	Chat = { Take = takeChat },
	Jump = { Take = takeJump },
	SeatButtons = { Take = takeSeatButtons },
})

--[[
	Takes these from the player until the borrower gives them back. borrower
	is a name of its own for whoever asks.
]]
function Module:Borrow(borrower: string, controls: { Control })
	book:Borrow(borrower, controls :: { any })
end

--[[
	Gives back everything this borrower has.
]]
function Module:GiveBack(borrower: string)
	book:GiveBack(borrower)
end

function Module:IsBorrowed(control: Control): boolean
	return book:IsLent(control)
end

return Module
