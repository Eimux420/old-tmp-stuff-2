--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")
const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const PenRing = require("@game/ServerScriptService/Modules/Shared/Look/PenRing")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const thumbTape = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/thumbTape"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Drag = require("./Drag")
const HelperPlace = require("./HelperPlace")
const ScreenFacts = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/ScreenFacts"
)
const VehicleClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleClientService"
)

const create, source, spring = Vide.create, Vide.source, Vide.spring

const EDGE = HelperPlace.Edge
const CHOKE_SIZE = Vector2.new(116, 300)
const PHONE_CHOKE_SIZE = Vector2.new(HelperPlace.PhoneChoke, 236)
-- Room above and below the choke's slot, for its words.
const SLOT_END = 34
const KNOB, PHONE_KNOB = 74, 60
const ROD = Color3.fromRGB(185, 194, 200)
-- The marks beside the slot, in parts of the choke's way
const MARKS = { 0, 0.5, 1 }
-- A thumb can't rest on the very end of a slider, so the last bit snaps to it.
const SNAP = 0.04
const START_SIZE = 132
-- A bigger one lies over the temperature dial there.
const PHONE_START_SIZE = 108
-- Between Start and the gas
const GAP = 14
const CHOKE_KEYS = { Key = Enum.KeyCode.C, PadKey = Enum.KeyCode.DPadUp }
const START_KEYS = { Key = Enum.KeyCode.F, PadKey = Enum.KeyCode.ButtonA }
const LIGHT_SIZE = Vector2.new(168, 58)
const LIGHT_TURNS = { -1, 1, -1 }
-- Where the icon and the sign are on a strip, in parts of it
const LIGHT_PLACES: { [HelperPlace.Strips]: { Icon: UDim2, IconSize: UDim2, Sign: UDim2 } } = {
	NameAndWord = {
		Icon = UDim2.fromScale(0.05, 0),
		IconSize = UDim2.fromScale(0.23, 1),
		Sign = UDim2.fromScale(0.87, 0.5),
	},
	OneWord = {
		Icon = UDim2.fromScale(0.12, 0.06),
		IconSize = UDim2.fromScale(0.4, 0.5),
		Sign = UDim2.fromScale(0.7, 0.32),
	},
	Signs = {
		Icon = UDim2.fromScale(0.04, 0),
		IconSize = UDim2.fromScale(0.54, 1),
		Sign = UDim2.fromScale(0.77, 0.5),
	},
}
const PEN_GREEN = Color3.fromRGB(27, 100, 44)

export type Actions = {
	-- Where the choke slider was dragged to, from 0 to 1.
	DragChoke: (share: number) -> (),
	HoldChoke: (isHeld: boolean) -> (),
	HoldStart: (isHeld: boolean) -> (),
	-- From 0 to 1, and 0 once the pedal is let go.
	PressGas: (throttle: number) -> (),
}

-- What the pen has written behind the word: a sign, or "!" without one
type Light = { Sign: Icon.Name?, Word: string, IsGood: boolean? }

type LightSpec = {
	Name: string,
	Icon: Icon.Name,
	LayoutOrder: number,
	Look: () -> Light,
}

type Gas = VehicleClientService.Gas

type StartSpec = { Actions: Actions, Gas: Gas }

--[[
	The controls that start an engine: the choke on the left, Start beside the gas
	on the right, and the start helper's lights over the dials. The gas itself
	belongs to the driving.
]]
local Module = {}

-- What the controls show. The screen's setup writes these every frame.
Module.Choke = source(0)
Module.IsStartHeld = source(false)
Module.CanStop = source(false)
Module.HasHelper = source(true)
-- A tester's other way to start: one press turns the engine until it catches.
Module.IsTapStart = source(false)
Module.BatteryLight = source("Green" :: ColdStart.BatteryLight)
Module.ChokeArrow = source("OK" :: ColdStart.ChokeArrow)
Module.FuelLight = source("Dry" :: ColdStart.FuelLight)
Module.IsTankEmpty = source(false)
Module.Caption = source("")
-- For a first start, or nil
Module.BigPrompt = source(nil :: string?)

local function batteryLook(light: ColdStart.BatteryLight): Light
	if light == "Green" then
		return { Sign = "Tick", Word = "Strong", IsGood = true }
	elseif light == "Yellow" then
		return { Word = "Weak" }
	elseif light == "Red" then
		return { Sign = "Cross", Word = "Too weak" }
	else
		return exhaustiveMatch(light)
	end
end

local function chokeLook(arrow: ColdStart.ChokeArrow): Light
	if arrow == "OK" then
		return { Sign = "Tick", Word = "Right", IsGood = true }
	elseif arrow == "More" then
		return { Sign = "Up", Word = "More" }
	elseif arrow == "Less" then
		return { Sign = "Down", Word = "Less" }
	else
		return exhaustiveMatch(arrow)
	end
end

local function fuelLook(light: ColdStart.FuelLight, isTankEmpty: boolean): Light
	if isTankEmpty then
		return { Sign = "Cross", Word = "Empty" }
	elseif light == "Dry" then
		return { Sign = "Tick", Word = "Good", IsGood = true }
	elseif light == "Wet" then
		return { Word = "Wet" }
	elseif light == "Flooded" then
		return { Sign = "Cross", Word = "Flooded" }
	else
		return exhaustiveMatch(light)
	end
end

local function chalk(): Color3
	return Theme.Chalk
end

local function chokeSize(): Vector2
	return if Screen.isPhone() then PHONE_CHOKE_SIZE else CHOKE_SIZE
end

local function strips(): HelperPlace.Strips
	local width = ScreenFacts.getFreeSize().X
	return HelperPlace.stripsFor(Screen.isPhone(), width, Screen.isTouch())
end

-- A line of the marker pen
local function marked(props: { [any]: any }): TextLabel
	return create("TextLabel")({
		BackgroundTransparency = 1,
		Font = Theme.Marker,
		TextColor3 = Theme.Chalk,
		props,
	} :: any) :: TextLabel
end

-- A row with a few things side by side in its middle
local function row(props: { [any]: any }): Frame
	return create("Frame")({
		BackgroundTransparency = 1,
		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 5),
		}),
		props,
	} :: any) :: Frame
end

-- For what keeps off this, such as the marks of the letters
local function named(name: ScreenThings.Name): any
	return Vide.action(function(thing: Instance)
		ScreenThings.add(name, thing :: GuiObject)
	end)
end

local function chokeSlider(actions: Actions): Instance
	local isHeld = source(false)
	local slot: Frame

	local function knob(): number
		return if Screen.isPhone() then PHONE_KNOB else KNOB
	end
	local function range(): number
		return chokeSize().Y - 2 * SLOT_END - knob()
	end

	local function drag(position: Vector2)
		local bottom = slot.AbsolutePosition.Y + slot.AbsoluteSize.Y
		local travel = range() * Screen.scale()
		local share = (bottom - knob() / 2 * Screen.scale() - position.Y) / travel
		share = math.clamp(share, 0, 1)
		if share < SNAP then
			share = 0
		elseif share > 1 - SNAP then
			share = 1
		end
		actions.DragChoke(share)
	end

	local marks = {}
	for _, share in MARKS do
		table.insert(
			marks,
			create("Frame")({
				Name = "Mark",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = function()
					return UDim2.new(1, 20, 1, -knob() / 2 - range() * share)
				end,
				Size = UDim2.fromOffset(12, 3),
				BackgroundColor3 = Theme.Chalk,
				BorderSizePixel = 0,
			})
		)
	end

	return create("TextButton")({
		Name = "Choke",
		named("Choke"),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, EDGE, 1, -EDGE),
		Size = function()
			return UDim2.fromOffset(chokeSize().X, chokeSize().Y)
		end,
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		InputBegan = function(input: InputObject)
			Drag.follow(input, function(position)
				isHeld(true)
				actions.HoldChoke(true)
				drag(position)
			end, function()
				isHeld(false)
				actions.HoldChoke(false)
			end)
		end,
		-- Only the knob moves, so the tape stays as it is.
		Tape.tape({
			Kind = function()
				return "Black" :: Tape.Kind
			end,
			IsSquare = true,
		}),
		marked({
			Name = "Out",
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.new(1, 0, 0, 20),
			-- Whoever moves it with keys reads here where it is.
			Text = function()
				return `OUT {math.round(Module.Choke())}%`
			end,
			TextSize = 15,
		}),
		row({
			Name = "Title",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, -6),
			Size = UDim2.new(1, 0, 0, 24),
			marked({
				Name = "Word",
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromScale(0, 1),
				Text = "CHOKE",
				-- The narrow tape of a phone has less room beside a key.
				TextSize = function()
					return if Screen.isPhone() and not Screen.isTouch() then 14 else 18
				end,
			}),
			KeyHint.keyHint(CHOKE_KEYS),
		}),
		create("Frame")({
			Name = "Slot",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, SLOT_END),
			Size = UDim2.new(0, 14, 1, -2 * SLOT_END),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.25,
			Vide.action(function(instance: Instance)
				slot = instance :: Frame
			end),
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			marks,
			create("Frame")({
				Name = "Rod",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = function()
					return UDim2.fromOffset(8, knob() / 2 + range() * Module.Choke() / 100)
				end,
				BackgroundColor3 = ROD,
				BorderSizePixel = 0,
			} :: any),
			create("Frame")({
				Name = "Knob",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = function()
					return UDim2.new(0.5, 0, 1, -knob() / 2 - range() * Module.Choke() / 100)
				end,
				Size = function()
					return UDim2.fromOffset(knob(), knob())
				end,
				BackgroundTransparency = 1,
				ZIndex = 2,
				create("UIScale")({
					Scale = function()
						return if isHeld() then 1.1 else 1
					end,
				}),
				create("ImageLabel")({
					Name = "Picture",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Sheet.show("ChokeKnob"),
				} :: any),
				row({
					Name = "Sign",
					Size = UDim2.fromScale(1, 1),
					Icon.icon({
						Icon = function()
							return "Choke" :: Icon.Name
						end,
						Colour = chalk,
						Size = function()
							return knob() * 0.45
						end,
					}),
				}),
			} :: any),
		} :: any),
	} :: any)
end

local function startButton(spec: StartSpec): Instance
	local actions, gas = spec.Actions, spec.Gas
	local isOnGas = false
	local function size(): number
		return if Screen.isPhone() then PHONE_START_SIZE else START_SIZE
	end
	local function heldNow(): number
		return if Module.IsStartHeld() then 1 else 0
	end
	local springy = spring(heldNow, 0.14, 0.7)

	-- Start and the gas are both under the right thumb, and a flooded engine
	-- needs the two at once. A thumb that slides on to the gas holds both.
	local function hold(position: Vector2)
		actions.HoldStart(true)
		local throttle = gas.Read(position)
		if throttle then
			isOnGas = true
			actions.PressGas(throttle)
		elseif isOnGas then
			isOnGas = false
			actions.PressGas(0)
		end
	end
	local function letGo()
		actions.HoldStart(false)
		if isOnGas then
			isOnGas = false
			actions.PressGas(0)
		end
	end

	return create("TextButton")({
		Name = "Start",
		named("Start"),
		AnchorPoint = Vector2.new(1, 1),
		Position = function()
			local right = if Screen.isTouch() then gas.GetRoom() + GAP else EDGE
			return UDim2.new(1, -right, 1, -EDGE)
		end,
		Size = function()
			return UDim2.fromOffset(size(), size())
		end,
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		InputBegan = function(input: InputObject)
			Drag.hold(input, hold, letGo)
		end,
		thumbTape({
			Turn = -1.5,
			Kind = function(): Tape.Kind
				return if Module.CanStop() then "Red" else "Black"
			end,
			Pressed = function()
				return if Screen.isCalm() then heldNow() else springy()
			end,
			Children = {
				row({
					Name = "Signs",
					Position = UDim2.fromScale(0, 0.12),
					Size = UDim2.fromScale(1, 0.42),
					Icon.icon({
						Icon = function(): Icon.Name
							return if Module.CanStop() then "Stop" else "Tighten"
						end,
						Colour = chalk,
						Size = function()
							return size() * 0.38
						end,
					}),
					KeyHint.keyHint(START_KEYS),
				}),
				marked({
					Name = "Title",
					Position = UDim2.fromScale(0, 0.56),
					Size = UDim2.fromScale(1, 0.24),
					TextSize = 25,
					Text = function()
						return if Module.CanStop() then "STOP" else "START"
					end,
				}),
				marked({
					Name = "Hint",
					Position = UDim2.fromScale(0, 0.79),
					Size = UDim2.fromScale(1, 0.14),
					Font = Theme.Hand,
					TextSize = 17,
					Text = function()
						return if Module.CanStop() then "press" else "hold"
					end,
					Visible = function()
						return not Screen.isTouch()
					end,
				}),
				PenRing.penRing(Module.IsStartHeld),
			} :: { any },
		}),
	} :: any)
end

local function light(spec: LightSpec): Instance
	local look = spec.Look
	local function ink(): Color3
		return Theme.Ink
	end
	local function signColour(): Color3
		return if look().IsGood then PEN_GREEN else Theme.RedTape
	end
	local function textSize(): number
		return if Screen.isPhone() then 14 else 18
	end
	local function signSize(): number
		return if Screen.isPhone() then 18 else 24
	end
	return create("Frame")({
		Name = spec.Name,
		LayoutOrder = spec.LayoutOrder,
		Size = function()
			if Screen.isPhone() then
				return UDim2.fromOffset(HelperPlace.PhoneWidths[strips()], HelperPlace.PhoneStrip)
			end
			return UDim2.fromOffset(LIGHT_SIZE.X, LIGHT_SIZE.Y)
		end,
		BackgroundTransparency = 1,
		-- The lights lie in a list, and Roblox draws nothing in one turned.
		create("Frame")({
			Name = "Turned",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Rotation = LIGHT_TURNS[spec.LayoutOrder],
			Tape.tape({
				Kind = function()
					return "Cream" :: Tape.Kind
				end,
			}),
			row({
				Name = "Icon",
				Position = function()
					return LIGHT_PLACES[strips()].Icon
				end,
				Size = function()
					return LIGHT_PLACES[strips()].IconSize
				end,
				Icon.icon({
					Icon = function()
						return spec.Icon
					end,
					Colour = ink,
					Size = function()
						return if Screen.isPhone() then 24 else 32
					end,
				}),
			}),
			marked({
				Name = "Title",
				Position = UDim2.fromScale(0.29, 0.1),
				Size = UDim2.fromScale(0.5, 0.4),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = Theme.Ink,
				TextSize = textSize,
				Text = spec.Name,
				Visible = function()
					return strips() == "NameAndWord"
				end,
			}),
			marked({
				Name = "Word",
				Position = function()
					return if strips() == "OneWord"
						then UDim2.fromScale(0, 0.55)
						else UDim2.fromScale(0.29, 0.48)
				end,
				Size = function()
					return UDim2.fromScale(if strips() == "OneWord" then 1 else 0.5, 0.4)
				end,
				TextXAlignment = function()
					return if strips() == "OneWord"
						then Enum.TextXAlignment.Center
						else Enum.TextXAlignment.Left
				end,
				TextColor3 = Theme.Ink,
				TextSize = textSize,
				Text = function()
					return look().Word
				end,
				Visible = function()
					return strips() ~= "Signs"
				end,
			}),
			-- A plain frame: in a row Roblox wouldn't draw the arrows turned.
			create("Frame")({
				Name = "Sign",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = function()
					return LIGHT_PLACES[strips()].Sign
				end,
				Size = function()
					return UDim2.fromOffset(signSize(), signSize())
				end,
				BackgroundTransparency = 1,
				Icon.icon({
					Icon = function(): Icon.Name
						return look().Sign or "Cross"
					end,
					Colour = signColour,
					Size = signSize,
					IsShown = function()
						return look().Sign ~= nil
					end,
				}),
				marked({
					Name = "Mark",
					Size = UDim2.fromScale(1, 1),
					TextColor3 = signColour,
					TextSize = 26,
					Text = "!",
					Visible = function()
						return look().Sign == nil
					end,
				}),
			}),
		} :: any),
	} :: any)
end

local function lights(): Frame
	return create("Frame")({
		Name = "Lights",
		LayoutOrder = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		-- The caption stays without them, for players who can't hear.
		Visible = Module.HasHelper,
		create("UIListLayout")({
			Padding = UDim.new(0, HelperPlace.StripGap),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		light({
			Name = "Battery",
			Icon = "Battery",
			LayoutOrder = 1,
			Look = function()
				return batteryLook(Module.BatteryLight())
			end,
		}),
		light({
			Name = "Choke",
			Icon = "Choke",
			LayoutOrder = 2,
			Look = function()
				return chokeLook(Module.ChokeArrow())
			end,
		}),
		light({
			Name = "Fuel",
			Icon = "Fuel",
			LayoutOrder = 3,
			Look = function()
				return fuelLook(Module.FuelLight(), Module.IsTankEmpty())
			end,
		}),
	} :: any) :: Frame
end

-- What the engine does, for players who can't hear, on a strip of cream tape
local function caption(): Frame
	return create("Frame")({
		Name = "Caption",
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Visible = function()
			return Module.Caption() ~= "" and Module.BigPrompt() == nil
		end,
		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
			IsSquare = true,
		}),
		create("TextLabel")({
			Name = "Words",
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Font = Theme.Hand,
			TextColor3 = Theme.Ink,
			TextSize = function()
				return if Screen.isPhone() then 18 else 22
			end,
			TextWrapped = true,
			Text = Module.Caption,
			create("UISizeConstraint")({
				MaxSize = function()
					local width = if Screen.isPhone()
						then HelperPlace.captionWidth(ScreenFacts.getFreeSize().X)
						else 620
					return Vector2.new(width, 200)
				end,
			}),
			create("UIPadding")({
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
			}),
		} :: any),
	} :: any) :: Frame
end

-- The one thing to do now. It is red while the choke is wrong, with an arrow to it.
local function bigPrompt(): Frame
	local function kind(): Tape.Kind
		return if Module.ChokeArrow() == "OK" then "Cream" else "Red"
	end
	local function ink(): Color3
		return Tape.wordsOn(kind())
	end
	return create("Frame")({
		Name = "Big prompt",
		LayoutOrder = 3,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = function()
			return UDim2.fromOffset(0, if Screen.isPhone() then HelperPlace.PhoneWords else 68)
		end,
		BackgroundTransparency = 1,
		Visible = function()
			return Module.BigPrompt() ~= nil
		end,
		Tape.tape({ Kind = kind }),
		row({
			Name = "Words",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			create("UIPadding")({
				PaddingLeft = UDim.new(0, 22),
				PaddingRight = UDim.new(0, 22),
			}),
			Icon.icon({
				Icon = function()
					return "Left" :: Icon.Name
				end,
				Colour = ink,
				Size = function()
					return if Screen.isPhone() then 18 else 34
				end,
				IsShown = function()
					return Module.ChokeArrow() ~= "OK"
				end,
			}),
			marked({
				Name = "Word",
				LayoutOrder = 1,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromScale(0, 1),
				TextColor3 = ink,
				TextSize = function()
					return if Screen.isPhone() then 22 else 40
				end,
				Text = function()
					return Module.BigPrompt() or ""
				end,
			}),
		}),
	} :: any) :: Frame
end

-- The lights and the words, over the dials or at the top beside the choke
local function helper(): Instance
	local function isAtTop(): boolean
		return HelperPlace.isAtTop(Screen.isPhone(), ScreenFacts.getHeight())
	end
	return create("Frame")({
		Name = "Start helper",
		named("StartHelp"),
		AnchorPoint = function()
			return if isAtTop() then Vector2.zero else Vector2.new(0.5, 1)
		end,
		Position = function()
			return if isAtTop()
				then UDim2.fromOffset(EDGE + chokeSize().X + 6, HelperPlace.Top)
				else UDim2.fromScale(0.5, HelperPlace.Bottom)
		end,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		create("UIListLayout")({
			Padding = function()
				return UDim.new(0, if Screen.isPhone() then HelperPlace.PhoneGap else 8)
			end,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = function()
				return if isAtTop()
					then Enum.HorizontalAlignment.Left
					else Enum.HorizontalAlignment.Center
			end,
		}),
		lights(),
		caption(),
		bigPrompt(),
	} :: any)
end

--[[
	All the controls, for the driving screen.
]]
function Module.new(actions: Actions, gas: Gas): { Instance }
	return {
		chokeSlider(actions),
		startButton({ Actions = actions, Gas = gas }),
		helper(),
	}
end

return Module
