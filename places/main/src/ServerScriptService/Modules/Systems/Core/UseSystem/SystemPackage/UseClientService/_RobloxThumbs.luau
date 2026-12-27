--!strict

const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const SheetLoad = require("@game/ServerScriptService/Modules/Shared/Look/SheetLoad")
const ThumbTape = require("@game/ServerScriptService/Modules/Shared/Look/ThumbTape")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JumpButton = require("./_JumpButton")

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
			ThumbTape.thumbTape({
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
	ScreenThings.add("Jump", button)
end

const WHITE = Color3.new(1, 1, 1)

-- The parts of the thumbstick, with the picture that each gets
const STICK: { [string]: Sheet.Name? } = {
	ThumbstickStart = "StickRing",
	ThumbstickEnd = "Roll",
}

local function dressStick(part: ImageLabel, name: Sheet.Name)
	const picture = Sheet.Pictures[name]
	-- Roblox makes its own pictures black, and again at the first touch.
	local function clear()
		part.ImageColor3 = WHITE
	end
	clear()
	part:GetPropertyChangedSignal("ImageColor3"):Connect(clear)
	part.Image = Sheet.Image
	part.ImageRectOffset = Vector2.new(picture.X, picture.Y)
	part.ImageRectSize = Vector2.new(picture.Width, picture.Height)
	if name == "StickRing" then
		ScreenThings.add("Stick", part)
	end
end

local function dress(thing: Instance)
	if thing.Name == "JumpButton" and thing:IsA("ImageButton") then
		dressJump(thing)
		return
	end
	local picture = STICK[thing.Name]
	if picture and thing:IsA("ImageLabel") then
		dressStick(thing, picture)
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
	Dresses them in this PlayerGui, now and whenever Roblox builds them again. Until
	our picture has loaded they keep Roblox's own.
]]
function Module:Watch(playerGui: Instance)
	SheetLoad.whenLoaded(function()
		playerGui.ChildAdded:Connect(watch)
		for _, gui in playerGui:GetChildren() do
			watch(gui)
		end
	end)
end

return Module
