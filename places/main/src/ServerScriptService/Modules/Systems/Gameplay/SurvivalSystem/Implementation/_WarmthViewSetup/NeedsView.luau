--!strict

const Bread = require("./Bread")
const FrostRules = require("../../SystemPackage/FrostRules")
const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const NeedLooks = require("../../SystemPackage/NeedLooks")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const SurvivalClientService = require("../../SystemPackage/SurvivalClientService")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Thermometer = require("./Thermometer")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	The thermometer and the slice of bread. They are large, at the left edge under
	Roblox's own buttons. In Work mode, and for a driver with a phone, that edge is
	taken, so small ones stand in the row at the top.
]]
local Module = {}

const HEIGHT, BREAD = 150, 54
const SMALL_HEIGHT, SMALL_BREAD = 54, 42
-- The strip under it, with arrows for how fast the player gets warmer or colder
const STRIP_DOWN, STRIP_HEIGHT, STRIP_TURN = 4, 28, -2
const ARROW = 14
-- The small one stands on end between the two, with a flake for the word "cold".
const SMALL_STRIP, SMALL_ARROW = 20, 12
const SMALL_LEFT, SMALL_BREAD_LEFT = 2, 48
const MOST_ARROWS = 3

local function isShown(value: () -> number?): () -> boolean
	return function()
		return value() ~= nil
	end
end

--[[
	Whether the large ones show, and not the small ones. Exactly one of the two does.
]]
function Module.isLarge(state: StateRules.State): boolean
	local height = (Screen.view().Y - Screen.topBar()) / Screen.scale()
	return NeedLooks.isLarge(state, Screen.isTouch(), height)
end

-- A full bar can't climb, and an empty one can't fall.
local function arrows(): number
	local count = FrostRules.arrows(SurvivalClientService.Change())
	local warmth = SurvivalClientService.Warmth() or 0
	return if (count > 0 and warmth >= 100) or (count < 0 and warmth <= 0) then 0 else count
end

-- As many arrows as it goes fast, each this large
local function arrowRow(size: number, colour: () -> Color3): { Instance }
	local row: { Instance } = {}
	for number = 1, MOST_ARROWS do
		table.insert(
			row,
			Icon.icon({
				Icon = function()
					return if arrows() > 0 then "Up" else "Down"
				end,
				Colour = colour,
				Size = size,
				LayoutOrder = number,
				IsShown = function()
					return math.abs(arrows()) >= number
				end,
			})
		)
	end
	return row
end

local function strip(stage: () -> Needs.WarmthStage): Instance
	local function word(): string?
		return NeedLooks.word(stage(), SurvivalClientService.Change())
	end
	local function tape(): Tape.Kind
		return if word() then "Red" else "Cream"
	end
	local function colour(): Color3
		return Tape.wordsOn(tape())
	end
	return create("Frame")({
		Name = "Change",
		Position = UDim2.new(0, -2, 1, STRIP_DOWN),
		Size = UDim2.fromOffset(0, STRIP_HEIGHT),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Rotation = STRIP_TURN,
		Visible = function()
			return arrows() ~= 0 or word() ~= nil
		end,
		Tape.tape({ Kind = tape }),
		create("Frame")({
			Name = "Row",
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 2),
			}),
			create("UIPadding")({
				PaddingLeft = UDim.new(0, 14),
				PaddingRight = UDim.new(0, 14),
			}),
			arrowRow(ARROW, colour),
			create("TextLabel")({
				Name = "Word",
				LayoutOrder = MOST_ARROWS + 1,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromScale(0, 1),
				BackgroundTransparency = 1,
				Font = Theme.Marker,
				Text = function()
					return word() or ""
				end,
				TextColor3 = colour,
				TextSize = 17,
				Visible = function()
					return word() ~= nil
				end,
			} :: any),
		} :: any),
	} :: any)
end

local function smallStrip(stage: () -> Needs.WarmthStage): Instance
	local function isCold(): boolean
		return NeedLooks.word(stage(), SurvivalClientService.Change()) ~= nil
	end
	local function tape(): Tape.Kind
		return if isCold() then "Red" else "Cream"
	end
	local function colour(): Color3
		return Tape.wordsOn(tape())
	end
	return create("Frame")({
		Name = "Change",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(1, 3, 0.5, 0),
		Size = UDim2.fromOffset(SMALL_STRIP, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Rotation = STRIP_TURN,
		Visible = function()
			return arrows() ~= 0 or isCold()
		end,
		Tape.tape({ Kind = tape, IsSquare = true }),
		create("Frame")({
			Name = "Column",
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			create("UIListLayout")({
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			create("UIPadding")({
				PaddingTop = UDim.new(0, 3),
				PaddingBottom = UDim.new(0, 3),
			}),
			arrowRow(SMALL_ARROW, colour),
			Icon.icon({
				Icon = function()
					return "Snow"
				end,
				Colour = colour,
				Size = SMALL_ARROW,
				LayoutOrder = MOST_ARROWS + 1,
				IsShown = isCold,
			}),
		} :: any),
	} :: any)
end

-- Unseen. It covers both and the strip, so that nothing else lies on them.
local function place(): Instance
	const covered = create("Frame")({
		Name = "Place",
		Position = UDim2.fromOffset(Theme.Edge, Theme.Gap),
		Size = UDim2.fromOffset(Theme.NeedsWidth - Theme.Edge, HEIGHT + STRIP_DOWN + STRIP_HEIGHT),
		BackgroundTransparency = 1,
	}) :: Frame
	ScreenThings.add("Needs", covered)
	return covered
end

--[[
	A component, the large ones, in a ScreenGui of their own.
]]
function Module.large(state: () -> StateRules.State, stage: () -> Needs.WarmthStage): Instance
	return create("ScreenGui")({
		Name = "Needs",
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ResetOnSpawn = false,
		DisplayOrder = 1,
		Enabled = function()
			return Module.isLarge(state())
		end,
		create("UIScale")({
			Scale = function()
				local scale = Screen.scale()
				return scale * NeedLooks.scale(Screen.view().Y / scale, Screen.isTouch())
			end,
		}),
		place(),
		create("Frame")({
			Name = "Warmth",
			Position = UDim2.fromOffset(Theme.Edge, Theme.Gap),
			Size = UDim2.fromOffset(Thermometer.widthAt(HEIGHT), HEIGHT),
			BackgroundTransparency = 1,
			Visible = isShown(SurvivalClientService.Warmth),
			Thermometer.thermometer(),
			strip(stage),
		} :: any),
		create("Frame")({
			Name = "Hunger",
			Position = UDim2.fromOffset(
				Theme.Edge + Thermometer.widthAt(HEIGHT) + Theme.Gap,
				Theme.Gap + 8
			),
			Size = UDim2.fromOffset(BREAD, BREAD),
			BackgroundTransparency = 1,
			Visible = isShown(SurvivalClientService.Hunger),
			Bread(),
		} :: any),
	} :: any)
end

--[[
	A component, the small ones for the place at the top.
]]
function Module.small(state: () -> StateRules.State, stage: () -> Needs.WarmthStage): Instance
	return create("Frame")({
		Name = "Needs",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = function()
			return not Module.isLarge(state())
		end,
		create("Frame")({
			Name = "Warmth",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, SMALL_LEFT, 0.5, 0),
			Size = UDim2.fromOffset(Thermometer.widthAt(SMALL_HEIGHT), SMALL_HEIGHT),
			BackgroundTransparency = 1,
			Visible = isShown(SurvivalClientService.Warmth),
			Thermometer.thermometer(),
			smallStrip(stage),
		} :: any),
		create("Frame")({
			Name = "Hunger",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, SMALL_BREAD_LEFT, 0.5, 0),
			Size = UDim2.fromOffset(SMALL_BREAD, SMALL_BREAD),
			BackgroundTransparency = 1,
			Visible = isShown(SurvivalClientService.Hunger),
			Bread(),
		} :: any),
	} :: any)
end

return Module
