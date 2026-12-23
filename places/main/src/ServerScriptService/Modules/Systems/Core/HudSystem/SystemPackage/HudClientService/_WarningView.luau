--!strict

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const Motion = require("@game/ServerScriptService/Modules/Shared/Look/Motion")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const WarningRules = require("../WarningRules")
const WarningWords = require("./_WarningWords")

const create = Vide.create

--[[
	The one warning, on a strip of red tape, or of cream tape for news. On foot it stands a little below the middle, because the
	button of UseSystem floats above the thing that the player looks at. In a car
	it stands higher, between the row of buttons and the dashboard. It takes no
	taps.
]]
local Module = {}

const ON_TOP = 40
const ON_FOOT = UDim2.fromScale(0.5, 0.55)
const IN_CAR = UDim2.fromScale(0.5, 0.33)
const TURN = -1
const MARK = 30
const WIDEST = 420
const MAIN_SIZE, REST_SIZE = 23, 19
-- Room for the torn ends
const SIDE, ABOVE = 22, 9

-- Without an icon it is an exclamation mark.
type Look = { Tape: Tape.Kind, Icon: Icon.Name? }

const WATCH_OUT: Look = { Tape = "Red" }
const LOOKS: { [WarningRules.Kind]: Look } = {
	Down = WATCH_OUT,
	CrewDown = WATCH_OUT,
	Weather = { Tape = "Red", Icon = "Snow" },
	Saving = WATCH_OUT,
	Hunger = { Tape = "Red", Icon = "Bowl" },
	PullOver = WATCH_OUT,
	Frozen = { Tape = "Red", Icon = "Snow" },
	News = { Tape = "Cream", Icon = "Note" },
	Refusal = { Tape = "Red", Icon = "Cross" },
}

type LineSpec = {
	Name: string,
	Order: number,
	Font: Enum.Font | () -> Enum.Font,
	Size: number,
	Colour: () -> Color3,
	Text: () -> string?,
}

local function line(spec: LineSpec): Instance
	return create("TextLabel")({
		Name = spec.Name,
		LayoutOrder = spec.Order,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Font = spec.Font,
		Text = function()
			return spec.Text() or ""
		end,
		TextColor3 = spec.Colour,
		TextSize = spec.Size,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = function()
			return spec.Text() ~= nil
		end,
		create("UISizeConstraint")({ MaxSize = Vector2.new(WIDEST, math.huge) }),
	} :: any)
end

--[[
	Puts it on the screen, once. warning is the one to show, or nil for none.
]]
function Module:Mount(
	playerGui: Instance,
	warning: () -> WarningRules.Warning?,
	isInCar: () -> boolean
)
	local function look(): Look
		local now = warning()
		return if now then LOOKS[now.Kind] else WATCH_OUT
	end
	local function words(): WarningWords.Written
		local now = warning()
		return WarningWords.write(if now then now.Words else "")
	end
	local function colour(): Color3
		return Tape.wordsOn(look().Tape)
	end
	Vide.mount(function()
		const scale = Instance.new("UIScale")
		const strip = create("Frame")({
			Name = "Strip",
			-- It is pulled on from the left.
			AnchorPoint = Vector2.new(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Rotation = TURN,
			scale :: Instance,
			Tape.tape({
				Kind = function()
					return look().Tape
				end,
			}),
			create("Frame")({
				Name = "Row",
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				create("UIPadding")({
					PaddingTop = UDim.new(0, ABOVE),
					PaddingBottom = UDim.new(0, ABOVE),
					PaddingLeft = UDim.new(0, SIDE),
					PaddingRight = UDim.new(0, SIDE),
				}),
				create("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, Theme.Edge),
				}),
				Icon.icon({
					Icon = function()
						return look().Icon or "Cross"
					end,
					Colour = colour,
					Size = MARK,
					LayoutOrder = 1,
					IsShown = function()
						return look().Icon ~= nil
					end,
				}),
				line({
					Name = "Mark",
					Order = 1,
					Font = Theme.Marker,
					Size = MARK,
					Colour = colour,
					Text = function()
						return if look().Icon then nil else "!"
					end,
				}),
				create("Frame")({
					Name = "Lines",
					LayoutOrder = 2,
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					create("UIListLayout")({ SortOrder = Enum.SortOrder.LayoutOrder }),
					line({
						Name = "Words",
						Order = 1,
						Font = function()
							return if words().IsMarker then Theme.Marker else Theme.Hand
						end,
						Size = MAIN_SIZE,
						Colour = colour,
						Text = function()
							return words().Main
						end,
					}),
					line({
						Name = "Rest",
						Order = 2,
						Font = Theme.Hand,
						Size = REST_SIZE,
						Colour = colour,
						Text = function()
							return words().Rest
						end,
					}),
				} :: any),
			} :: any),
		} :: any) :: Frame
		Vide.effect(function()
			if warning() then
				Vide.untrack(function()
					Motion.pressOn(strip, scale, TURN)
				end)
			end
		end)
		return create("ScreenGui")({
			Name = "HudWarning",
			ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
			ResetOnSpawn = false,
			DisplayOrder = ON_TOP,
			Enabled = function()
				return warning() ~= nil
			end,
			create("UIScale")({ Scale = Screen.scale }),
			create("Frame")({
				Name = "Warning",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = function()
					return if isInCar() then IN_CAR else ON_FOOT
				end,
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				strip :: Instance,
			} :: any),
		} :: any)
	end, playerGui)
end

return Module
