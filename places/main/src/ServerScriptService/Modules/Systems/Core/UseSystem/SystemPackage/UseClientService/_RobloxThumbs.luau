--!strict

const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JumpButton = require("./_JumpButton")
const ThumbLook = require("./_ThumbLook")

--[[
	Puts our tape on Roblox's own jump button and thumbstick. They stay Roblox's and
	work as before. When Roblox builds them another way one day, nothing here finds
	them, and they look like Roblox's again.
]]
local Module = {}

local function dressJump(button: ImageButton)
	const destroy = Vide.mount(function(): any
		const isPressed = Vide.source(false)
		return {
			-- Its picture changes when it is pressed, but never how see-through it is.
			ImageTransparency = 1,
			Vide.changed("GuiState", function(state: Enum.GuiState)
				isPressed(state == Enum.GuiState.Press)
			end),
			ThumbLook.thumbTape({
				Icon = "Jump",
				Words = "Jump",
				Turn = 2,
				Size = function()
					return JumpButton.find().Size
				end,
				IsPressed = isPressed,
			}),
		}
	end, button)
	button.Destroying:Once(destroy)
end

local function dressStick(ring: ImageLabel)
	const picture = Sheet.Pictures.StickRing
	-- Roblox makes its own ring black.
	ring.ImageColor3 = Color3.new(1, 1, 1)
	ring.Image = Sheet.Image
	ring.ImageRectOffset = Vector2.new(picture.X, picture.Y)
	ring.ImageRectSize = Vector2.new(picture.Width, picture.Height)
end

local function dress(thing: Instance)
	if thing.Name == "JumpButton" and thing:IsA("ImageButton") then
		dressJump(thing)
	elseif thing.Name == "ThumbstickStart" and thing:IsA("ImageLabel") then
		dressStick(thing)
	end
end

local function watch(gui: Instance)
	if gui.Name ~= "TouchGui" then
		return
	end
	gui.DescendantAdded:Connect(dress)
	for _, thing in gui:GetDescendants() do
		dress(thing)
	end
end

--[[
	Dresses them in this PlayerGui, now and whenever Roblox builds them again.
]]
function Module:Watch(playerGui: Instance)
	playerGui.ChildAdded:Connect(watch)
	for _, gui in playerGui:GetChildren() do
		watch(gui)
	end
end

return Module
