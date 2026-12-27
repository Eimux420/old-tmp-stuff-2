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
	it stands higher, between the row of buttons and the dashboard, and in Work mode
	at the bottom, off the bolts. It takes no taps.
]]
local Module = {}

const ON_TOP = 40
export type Place = "OnFoot" | "InCar" | "AtWork"

-- Its upper edge, and at work its lower one
const PLACES: { [Place]: UDim } = {
	OnFoot = UDim.new(0.55, 0),
	InCar = UDim.new(0.33, 0),
	AtWork = UDim.new(1, -4),
}
-- One that stays would hide the line of help there, so it stands above it.
const LASTING_AT_WORK = UDim.new(1, -40)
-- On a phone a long one would lie over Run and the jump button, so it ends above
-- them. They are 91 high there with their edge, and a warning of two lines is 64.
const ON_FOOT_WITH_PHONE = UDim.new(1, -158)
const TURN = -1
const MARK = 30
const WIDEST = 420
const MAIN_SIZE, REST_SIZE = 23, 19
-- Room for the torn ends
const SIDE, ABOVE = 22, 9
-- The height below Roblox's bar, in units, that two lines need in a car. On a lower phone
-- they would lie on the choke and on Start. One line fits between, on a slim strip, and
-- a little left of the middle it is off the handbrake too.
const LEAST_IN_CAR, ABOVE_ONE, LEFT_WITH_ONE = 285, 5, 24
-- More than any phone has. The second line about hunger is so long that it lies on the
-- handbrake of every phone, and the goal says there what to do.
const LEAST_FOR_HUNGER = 400

-- Without an icon it is an exclamation mark.
type Look = { Tape: Tape.Kind, Icon: Icon.Name? }

const WATCH_OUT: Look = { Tape = "Red" }
const LOOKS: { [WarningRules.Kind]: Look } = {
	Down = WATCH_OUT,
	CrewDown = WATCH_OUT,
	Weather = { Tape = "Red", Icon = "Snow" },
	Hunger = { Tape = "Red", Icon = "Bowl" },
	Saving = WATCH_OUT,
	PullOver = WATCH_OUT,
	Frozen = { Tape = "Red", Icon = "Snow" },
	News = { Tape = "Cream", Icon = "Note" },
	Refusal = { Tape = "Red", Icon = "Cross" },
}

-- What the sign and the torn ends take of the width
const BESIDE = 2 * SIDE + MARK + Theme.Edge

type LineSpec = {
	Name: string,
	Order: number,
	Font: Enum.Font | () -> Enum.Font,
	Size: number,
	Colour: () -> Color3,
	-- How wide it can be
	Room: () -> number,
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
		create("UISizeConstraint")({
			MaxSize = function()
				return Vector2.new(spec.Room(), math.huge)
			end,
		}),
	} :: any)
end

--[[
	Whether both lines have room on a screen of this height, which is counted below
	Roblox's bar and in units. The first one says what is wrong. News keeps the second
	one everywhere, because nothing else in the game tells it.
]]
function Module.hasRoomForBoth(place: Place, kind: WarningRules.Kind, height: number): boolean
	if place ~= "InCar" or kind == "News" then
		return true
	end
	return height >= if kind == "Hunger" then LEAST_FOR_HUNGER else LEAST_IN_CAR
end

--[[
	Puts it on the screen, once. warning is the one to show, or nil for none.
]]
function Module:Mount(playerGui: Instance, warning: () -> WarningRules.Warning?, place: () -> Place)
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
	local function hasBoth(): boolean
		local now = warning()
		const height = (Screen.view().Y - Screen.topBar()) / Screen.scale()
		return now == nil or Module.hasRoomForBoth(place(), now.Kind, height)
	end
	local function above(): UDim
		return UDim.new(0, if hasBoth() then ABOVE else ABOVE_ONE)
	end
	local width = Vide.source(WIDEST + BESIDE)
	local function room(): number
		return math.clamp(width() - BESIDE, 0, WIDEST)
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
					PaddingTop = above,
					PaddingBottom = above,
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
					Room = room,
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
						Room = room,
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
						Room = room,
						Text = function()
							return if hasBoth() then words().Rest else nil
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
				AnchorPoint = function()
					return Vector2.new(0, if place() == "AtWork" then 1 else 0)
				end,
				Position = function()
					local now = warning()
					local down = PLACES[place()]
					if place() == "AtWork" and now and now.Ends == nil then
						down = LASTING_AT_WORK
					elseif place() == "OnFoot" and Screen.isTouch() and Screen.isPhone() then
						down = ON_FOOT_WITH_PHONE
					end
					return UDim2.new(UDim.new(0, 0), down)
				end,
				-- As wide as the screen, or Roblox would wrap the words at half of it. The strip
				-- stands in its middle.
				Size = function()
					return UDim2.new(1, if hasBoth() then 0 else -2 * LEFT_WITH_ONE, 0, 0)
				end,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Vide.changed("AbsoluteSize", function(size: Vector2)
					width(size.X / Vide.untrack(Screen.scale))
				end),
				create("UIListLayout")({
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				-- Roblox draws nothing turned that lies in a list itself.
				create("Frame")({
					Name = "Middle",
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					strip :: Instance,
				} :: any),
			} :: any),
		} :: any)
	end, playerGui)
end

return Module
