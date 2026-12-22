--!strict

const Players = game:GetService("Players")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create
const mount = Vide.mount
const source = Vide.source

const NIGHT = Color3.fromRGB(9, 12, 20)
const WORDS = Color3.fromRGB(240, 238, 228)
-- Over every other screen of the game
const DISPLAY_ORDER = 1000

--[[
	The dark screen that hides the turn of the year, with the card that says
	what came.
]]
local Module = {}

const darkness = source(0)
const words = source("")
const wordsSeen = source(0)

function Module.mountAsync()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	mount(function()
		return create("ScreenGui")({
			Name = "SeasonFade",
			DisplayOrder = DISPLAY_ORDER,
			ScreenInsets = Enum.ScreenInsets.None,
			ResetOnSpawn = false,
			Enabled = function()
				return darkness() > 0 or wordsSeen() > 0
			end,

			create("Frame")({
				Name = "Dark",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = NIGHT,
				BackgroundTransparency = function()
					return 1 - darkness()
				end,
				BorderSizePixel = 0,
			}),
			create("TextLabel")({
				Name = "Card",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.42),
				Size = UDim2.fromScale(0.8, 0.12),
				BackgroundTransparency = 1,
				Font = Enum.Font.BuilderSansBold,
				Text = words,
				TextColor3 = WORDS,
				TextScaled = true,
				TextTransparency = function()
					return 1 - wordsSeen()
				end,

				create("UITextSizeConstraint")({ MaxTextSize = 54 }),
				create("UIStroke")({
					Color = NIGHT,
					Thickness = 2,
					Transparency = function()
						return 1 - 0.8 * wordsSeen()
					end,
				}),
			}),
		})
	end, playerGui)
end

--[[
	Shows the dark this much, from 0 to 1, and the card's words that much.
]]
function Module.set(dark: number, card: string, cardSeen: number)
	darkness(dark)
	words(card)
	wordsSeen(cardSeen)
end

return Module
