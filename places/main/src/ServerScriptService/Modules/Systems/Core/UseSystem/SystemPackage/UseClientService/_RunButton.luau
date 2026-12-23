--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JumpButton = require("./_JumpButton")
const Pace = require("./_Pace")

const create = Vide.create

--[[
	The Run button of a touch screen. It stands beside Roblox's jump button and
	is as large. It is only there while the player can run.
]]
local Module = {}

--[[
	Puts the button up, once, in this PlayerGui.
]]
function Module:Mount(playerGui: Instance, press: () -> ())
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "RunButton",
			DisplayOrder = 2,
			ResetOnSpawn = false,
			Enabled = function()
				return Screen.isTouch() and Pace.CanRun()
			end,
			create("TextButton")({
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
				BackgroundColor3 = function()
					return if Pace.IsRunning() then Theme.Main else Theme.Panel
				end,
				BackgroundTransparency = function()
					return Screen.seeThrough(if Pace.IsRunning() then 0.1 else 0.5)
				end,
				Font = Theme.Bold,
				Text = "Run",
				TextColor3 = Theme.Words,
				TextSize = function()
					return JumpButton.find().Size * 0.3
				end,
				Activated = press,
				create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
				create("UIStroke")({
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Thickness = 2,
					Color = Theme.Words,
					Transparency = 0.4,
				}),
			} :: any),
		} :: any)
	end, playerGui)
end

return Module
