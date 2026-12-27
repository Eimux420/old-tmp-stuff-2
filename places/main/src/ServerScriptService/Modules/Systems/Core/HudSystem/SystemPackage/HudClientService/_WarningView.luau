--!strict

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const Motion = require("@game/ServerScriptService/Modules/Shared/Look/Motion")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const WarningPlace = require("./_WarningPlace")
const WarningRules = require("../WarningRules")
const WarningWords = require("./_WarningWords")

const create = Vide.create

--[[
	The one warning, on a strip of red tape, or of cream tape for news. On foot it stands a
	little below the middle, because the button of UseSystem floats above the thing that
	the player looks at. In a car it stands higher, between the row of buttons and the
	dashboard, and in Work mode at the bottom, off the bolts. _WarningPlace moves it off
	what is in its way. It takes no taps.
]]
local Module = {}

const ON_TOP = 40
export type Place = WarningPlace.Place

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
-- they would lie on the choke and on Start. One line fits between, on a slim strip.
const LEAST_IN_CAR, ABOVE_ON_SLIM = 285, 5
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

-- What Mount puts on the screen
type Shown = {
	Gui: ScreenGui,
	-- As large as the strip
	Middle: Frame,
	-- Where the strip would be alone, as the upper edge or at work the lower one
	Down: () -> UDim,
	Place: () -> Place,
	-- How far it is from there, in units
	Away: Vide.Source<Vector2>,
}

local shown: Shown? = nil

--[[
	Looks what is in its way now, and moves it off that.
]]
function Module:LookAround()
	if shown == nil or not shown.Gui.Enabled then
		return
	end
	const place: Place, scale = shown.Place(), Screen.scale()
	const screen, size = shown.Gui.AbsoluteSize, shown.Middle.AbsoluteSize
	const down = shown.Down()
	const edge = down.Scale * screen.Y + down.Offset * scale
	const middle = Vector2.new(
		screen.X / 2,
		if place == "AtWork" then edge - size.Y / 2 else edge + size.Y / 2
	)
	const free = WarningPlace.find(middle, {
		Place = place,
		Size = size,
		Screen = screen,
		Taken = ScreenThings.find(WarningPlace.KeptOff[place], shown.Gui),
	})
	shown.Away((free - middle) / scale)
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
	local function height(): number
		return (Screen.view().Y - Screen.topBar()) / Screen.scale()
	end
	local function hasBoth(): boolean
		local now = warning()
		return now == nil or Module.hasRoomForBoth(place(), now.Kind, height())
	end
	local function above(): UDim
		-- News has two lines on every phone, and has to end over the pedals.
		const isSlim = not hasBoth() or place() == "InCar" and height() < LEAST_IN_CAR
		return UDim.new(0, if isSlim then ABOVE_ON_SLIM else ABOVE)
	end
	local function down(): UDim
		local now = warning()
		if place() == "AtWork" and now and now.Ends == nil then
			return LASTING_AT_WORK
		elseif place() == "OnFoot" and Screen.isTouch() and Screen.isPhone() then
			return ON_FOOT_WITH_PHONE
		end
		return PLACES[place()]
	end
	const away = Vide.source(Vector2.zero)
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
		-- Roblox draws nothing turned that lies in a list itself.
		const middle = create("Frame")({
			Name = "Middle",
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			strip :: Instance,
			-- Its size is only right once Roblox has laid out the words.
			Vide.changed("AbsoluteSize", function()
				Module:LookAround()
			end),
		} :: any) :: Frame
		const gui = create("ScreenGui")({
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
					return UDim2.new(UDim.new(0, away().X), down() + UDim.new(0, away().Y))
				end,
				-- As wide as the screen, or Roblox would wrap the words at half of it. The strip
				-- stands in its middle.
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Vide.changed("AbsoluteSize", function(size: Vector2)
					width(size.X / Vide.untrack(Screen.scale))
				end),
				create("UIListLayout")({
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				middle :: Instance,
			} :: any),
		} :: any) :: ScreenGui
		shown = { Gui = gui, Middle = middle, Down = down, Place = place, Away = away }
		Vide.effect(function()
			if warning() then
				-- Sitting down or starting to work is another place.
				place()
				Vide.untrack(function()
					Module:LookAround()
				end)
			end
		end)
		return gui
	end, playerGui)
end

return Module
