--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Pace = require("./_Pace")

const create = Vide.create

--[[
	The Run button of a touch screen. It stands beside Roblox's jump button and
	is as large. It is only there while the player can run.
]]
local Module = {}

const GAP = 12

-- Where Roblox puts its jump button, in pixels from the bottom right corner to
-- its top left one. It has one size for phones and one for tablets.
type JumpButton = { Size: number, Left: number, Up: number }
const ON_PHONE: JumpButton = { Size = 70, Left = 95, Up = 90 }
const ON_TABLET: JumpButton = { Size = 120, Left = 170, Up = 210 }
const LARGEST_PHONE = 500

local function jumpButton(): JumpButton
	local view = Screen.view()
	return if math.min(view.X, view.Y) <= LARGEST_PHONE then ON_PHONE else ON_TABLET
end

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
					local jump = jumpButton()
					return UDim2.new(1, -jump.Left - GAP, 1, -jump.Up)
				end,
				Size = function()
					return UDim2.fromOffset(jumpButton().Size, jumpButton().Size)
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
					return jumpButton().Size * 0.3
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
