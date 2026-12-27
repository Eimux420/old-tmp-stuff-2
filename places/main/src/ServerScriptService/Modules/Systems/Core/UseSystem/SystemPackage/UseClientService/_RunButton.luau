--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const ThumbTape = require("@game/ServerScriptService/Modules/Shared/Look/ThumbTape")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JumpButton = require("./_JumpButton")
const Pace = require("./_Pace")

const create = Vide.create

--[[
	The Run button of a touch screen. It stands beside Roblox's jump button and
	is as large. While the player runs there is a ring of the red pen around it. It is only there while the player can run.
]]
local Module = {}

--[[
	Puts the button up, once, in this PlayerGui.
]]
function Module:Mount(playerGui: Instance, press: () -> ())
	Vide.mount(function()
		const isPressed = Vide.source(false)
		const button = create("TextButton")({
			Name = "Run",
			AnchorPoint = Vector2.new(1, 0),
			Position = function()
				local jump = JumpButton.find()
				return UDim2.new(1, -jump.Left - JumpButton.Gap, 1, -jump.Up)
			end,
			Size = function()
				local size = JumpButton.find().Size
				return UDim2.fromOffset(size, size)
			end,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Text = "",
			Activated = press,
			Vide.changed("GuiState", function(state: Enum.GuiState)
				isPressed(state == Enum.GuiState.Press)
			end),
			ThumbTape.thumbTape({
				Icon = "Run",
				Words = "Run",
				Turn = -3,
				Size = function()
					return JumpButton.find().Size
				end,
				IsPressed = isPressed,
				IsOn = Pace.IsRunning,
			}),
		} :: any) :: TextButton
		ScreenThings.add("Run", button)
		return create("ScreenGui")({
			Name = "RunButton",
			DisplayOrder = 2,
			ResetOnSpawn = false,
			Enabled = function()
				return Screen.isTouch() and Pace.CanRun()
			end,
			button :: Instance,
		} :: any)
	end, playerGui)
end

return Module
