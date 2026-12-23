--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")
Vide.strict = RunService:IsStudio()

const cleanup = Vide.cleanup
const create = Vide.create
const mount = Vide.mount
const show = Vide.show
const source = Vide.source

const DrivingAssists = require("./DrivingAssists")
const DrivingControls = require("./DrivingControls")
const GripCatalog = require("./GripCatalog")
const ScreenFacts = require("./ScreenFacts")
const PedalPad = require("@self/PedalPad")
const Theme = require("@self/Theme")
const VehicleTypes = require("./VehicleTypes")
const setupPanel = require("@self/setupPanel")
const speedometer = require("@self/speedometer")
const touchControls = require("@self/touchControls")
const wheelPanel = require("@self/wheelPanel")

const VIEW_KEYS = { Key = "V", Xbox = "RS", PlayStation = "R3" }
const LEAVE_KEYS = { Key = "X", Xbox = "Y", PlayStation = "Triangle" }
const HELP_KEYS = { Key = "R", Xbox = "X", PlayStation = "Square" }
const KEYS = {
	"W gas    S brake",
	"A D steer    Space handbrake",
	"V view    X get out",
	"R unstuck",
}
const XBOX_KEYS = {
	"RT gas    Left stick steer",
	"LT brake    B handbrake",
	"RS view    Y get out",
	"X unstuck",
}
const PLAYSTATION_KEYS = {
	"R2 gas    Left stick steer",
	"L2 brake    Circle handbrake",
	"R3 view    Triangle get out",
	"Square unstuck",
}
const XBOX_SETUP_KEY = "View button setup"
const PLAYSTATION_SETUP_KEY = "Create button setup"
const HINT_TEXT_SIZE = 16
const BUTTON_SIZE = Vector2.new(78, 72)
-- On a phone every bit of the windscreen counts. A thumb needs 44.
const SMALL_BUTTON_SIZE = Vector2.new(64, 46)

export type StarterButton = {
	Name: string,
	Text: () -> string,
	LayoutOrder: number,
	IsShown: () -> boolean,
	-- Hears a finger, the mouse or the gamepad come down on it
	Press: (input: InputObject) -> (),
}

-- The gas pedal on a touch screen, for a button beside it.
export type Gas = {
	-- Pixels from the right edge of the screen that it takes
	GetRoom: () -> number,
	-- How far down a thumb at this place on the screen has it, or nil beside it
	Read: (position: Vector2) -> number?,
}

--[[
	What another system adds for a car whose engine has to be started. The driver
	has its controls while IsStarting is true, and those of the driving after it.
]]
export type Starter = {
	IsStarting: () -> boolean,
	-- More buttons for the row at the top
	Buttons: { StarterButton },
	-- One more line for the list of keys, or nil in a car without this
	KeyHint: () -> string?,
	-- Everything else, on the whole screen
	Build: (gas: Gas) -> any,
}

-- What the button that helps a stuck car says, and whether it works now,
-- or later, once the pause after the last help is over
export type Help = { Text: string, IsReady: boolean, IsWaiting: boolean }

export type Props = {
	IsDriving: () -> boolean,
	-- Whether the player sits in a car, but not at its wheel
	IsRiding: () -> boolean,
	Controls: DrivingControls.DrivingControls,
	-- Whether the car leans so far that it needs help to stand
	IsTipped: () -> boolean,
	Help: () -> Help,
	Readings: () -> VehicleTypes.Readings,
	-- Metres that the last stop from 50 km/h took
	LastStop: () -> number?,
	Tyre: () -> GripCatalog.Tyre,
	Settings: () -> DrivingAssists.Settings,
	OnPickTyre: (tyre: GripCatalog.Tyre) -> (),
	OnPickSettings: (settings: DrivingAssists.Settings) -> (),
	-- Whether the grips, the setup and the last stop show, for testing the driving
	HasTestTools: () -> boolean,
	Starter: Starter?,
}

--[[
	What the driver sees over the world while driving, and a passenger while
	riding along, made of Vide.
]]
local Module = {}

-- A button's words, and below them the key that does the same.
function Module.withKey(
	words: string,
	keys: { Key: string, Xbox: string, PlayStation: string }
): () -> string
	return function()
		if ScreenFacts.isTouch() then
			return words
		elseif ScreenFacts.isPlayStation() then
			return `{words}\n{keys.PlayStation}`
		end
		return `{words}\n{if ScreenFacts.isGamepad() then keys.Xbox else keys.Key}`
	end
end

local function topButton(
	props: {
		Name: string,
		Text: string | () -> string,
		LayoutOrder: number,
		Visible: (() -> boolean)?,
		-- Whether it does nothing now
		IsDim: (() -> boolean)?,
		Activated: (() -> ())?,
		InputBegan: ((input: InputObject) -> ())?,
	}
): TextButton
	return create("TextButton")({
		Name = props.Name,
		LayoutOrder = props.LayoutOrder,
		Size = function()
			local isSmall = ScreenFacts.isTouch() or ScreenFacts.isNarrow()
			local size = if isSmall then SMALL_BUTTON_SIZE else BUTTON_SIZE
			return UDim2.fromOffset(size.X, size.Y)
		end,
		Visible = props.Visible or true,
		BackgroundColor3 = Theme.Button,
		BackgroundTransparency = 0.25,
		Font = Theme.BoldFont,
		Text = props.Text,
		TextColor3 = Theme.Text,
		TextTransparency = function()
			return if props.IsDim and props.IsDim() then 0.6 else 0
		end,
		TextSize = 17,
		Activated = props.Activated,
		InputBegan = props.InputBegan,

		create("UICorner")({ CornerRadius = Theme.Corner }),
	})
end

-- The buttons at the top right.
local function topRow(buttons: { TextButton }): Frame
	return create("Frame")({
		Name = "TopButtons",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 8),
		Size = UDim2.fromOffset(600, 72),
		BackgroundTransparency = 1,

		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		buttons,
	})
end

local function topButtons(
	props: {
		Controls: DrivingControls.DrivingControls,
		HasSetupButton: () -> boolean,
		OnSetup: () -> (),
		-- Whether the driver drives, and doesn't start the engine
		IsMoving: () -> boolean,
		IsTipped: () -> boolean,
		Help: () -> Help,
		Starter: Starter?,
	}
): Frame
	local upright = topButton({
		Name = "PutUpright",
		Text = function()
			local help = props.Help()
			return if help.IsReady then Module.withKey(help.Text, HELP_KEYS)() else help.Text
		end,
		IsDim = function()
			return not props.Help().IsReady
		end,
		LayoutOrder = 1,
		-- A van on its roof can't start its engine first. On a phone the button
		-- is only there while it does something.
		Visible = function()
			local help = props.Help()
			if ScreenFacts.isTouch() then
				return props.IsTipped() or help.IsReady
			end
			return props.IsMoving() or props.IsTipped() or help.IsWaiting or help.IsReady
		end,
	})
	cleanup(props.Controls:BindButton("PutUpright", upright))
	local view = topButton({
		Name = "SwitchView",
		Text = Module.withKey("View", VIEW_KEYS),
		LayoutOrder = 2,
	})
	cleanup(props.Controls:BindButton("SwitchView", view))
	-- Third, because the open panel covers the first button on a small phone.
	local setup = topButton({
		Name = "Setup",
		Text = "Setup",
		LayoutOrder = 3,
		Visible = props.HasSetupButton,
		Activated = props.OnSetup,
	})
	-- A gamepad that starts picking buttons starts here.
	setup.SelectionOrder = -1
	local leave = topButton({
		Name = "Leave",
		Text = Module.withKey("Get out", LEAVE_KEYS),
		LayoutOrder = 4,
	})
	cleanup(props.Controls:BindButton("Leave", leave))

	local buttons = { upright, view, setup, leave }
	local extra: { StarterButton } = if props.Starter then props.Starter.Buttons else {}
	for _, button in extra do
		table.insert(
			buttons,
			topButton({
				Name = button.Name,
				Text = button.Text,
				LayoutOrder = button.LayoutOrder,
				Visible = button.IsShown,
				InputBegan = button.Press,
			})
		)
	end
	return topRow(buttons)
end

local function getKeys(more: { string }): { string }
	local keys = if ScreenFacts.isPlayStation()
		then PLAYSTATION_KEYS
		elseif ScreenFacts.isGamepad() then XBOX_KEYS
		else KEYS
	local all = table.clone(keys)
	table.move(more, 1, #more, #all + 1, all)
	return all
end

local function getGearKeys(): string
	if ScreenFacts.isPlayStation() then
		return "R1 L1 gears"
	end
	return if ScreenFacts.isGamepad() then "RB LB gears" else "E Q gears"
end

-- What the keys do, in short lines or in half as many long ones.
local function getHintLines(more: { string }): { string }
	local keys = getKeys(more)
	if not ScreenFacts.isRoomy() then
		return keys
	end
	local lines = {}
	for i = 1, #keys, 2 do
		table.insert(lines, if keys[i + 1] then `{keys[i]}    {keys[i + 1]}` else keys[i])
	end
	return lines
end

local function keyHints(getMore: () -> { string }): TextLabel
	return create("TextLabel")({
		Name = "KeyHints",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -12),
		-- AutomaticSize keeps the old size when the text gets another line.
		Size = function()
			local width = if ScreenFacts.isRoomy() then 410 else 204
			return UDim2.fromOffset(width, (#getHintLines(getMore()) + 1) * HINT_TEXT_SIZE)
		end,
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = Theme.PlateTransparency,
		Font = Theme.Font,
		Text = function()
			return table.concat(getHintLines(getMore()), "\n")
		end,
		TextColor3 = Theme.Text,
		TextSize = HINT_TEXT_SIZE,

		create("UICorner")({ CornerRadius = Theme.Corner }),
	})
end

local function drivingScreen(props: Props): ScreenGui
	local function hasAutomaticGearbox(): boolean
		return props.Settings().HasAutomaticGearbox
	end

	local starter = props.Starter
	local function isMoving(): boolean
		return not (starter and starter.IsStarting())
	end

	local pedal: Frame? = nil
	local gas: Gas = {
		GetRoom = PedalPad.getGasRoom,
		Read = function(position: Vector2): number?
			-- A thumb that slides off its far side still has it.
			-- The pedal of an earlier drive by touch may still be known.
			if not (ScreenFacts.isTouch() and pedal) or position.X < pedal.AbsolutePosition.X then
				return nil
			end
			local bottom = pedal.AbsolutePosition.Y + pedal.AbsoluteSize.Y
			return PedalPad.press((bottom - position.Y) / pedal.AbsoluteSize.Y)
		end,
	}

	-- The panel would hide the road on a small screen, so there it opens on a
	-- tap.
	local isSetupOpen = source(false)
	local hasTestTools = props.HasTestTools
	local function isSetupFixed(): boolean
		return ScreenFacts.isRoomy() and not ScreenFacts.isTouch()
	end
	-- On a touch screen the panel lies over the steering, so a pick closes it.
	local function onPicked()
		if ScreenFacts.isTouch() then
			isSetupOpen(false)
		end
	end

	return create("ScreenGui")({
		Name = "DrivingScreen",
		Enabled = props.IsDriving,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

		create("UIScale")({ Scale = ScreenFacts.uiScale }),
		show(isMoving, function()
			return {
				speedometer({
					Readings = props.Readings,
					LastStop = props.LastStop,
					HasTestTools = hasTestTools,
					HasAutomaticGearbox = hasAutomaticGearbox,
				}),
			}
		end),
		show(function()
			return isMoving() and hasTestTools() and ScreenFacts.hasRoomForWheels()
		end, function()
			return wheelPanel({ Readings = props.Readings })
		end),
		topButtons({
			Controls = props.Controls,
			HasSetupButton = function()
				return isMoving() and hasTestTools() and not isSetupFixed()
			end,
			IsMoving = isMoving,
			IsTipped = props.IsTipped,
			Help = props.Help,
			Starter = starter,
			OnSetup = function()
				isSetupOpen(not isSetupOpen())
			end,
		}),
		setupPanel({
			IsShown = function()
				return isMoving() and hasTestTools() and (isSetupFixed() or isSetupOpen())
			end,
			Tyre = props.Tyre,
			Settings = props.Settings,
			OnPickTyre = function(tyre: GripCatalog.Tyre)
				props.OnPickTyre(tyre)
				onPicked()
			end,
			OnPickSettings = function(settings: DrivingAssists.Settings)
				props.OnPickSettings(settings)
				onPicked()
			end,
		}),
		show(function()
			return isMoving() and not ScreenFacts.isTouch()
		end, function()
			return keyHints(function(): { string }
				local more = {}
				local starting = if starter then starter.KeyHint() else nil
				if starting then
					table.insert(more, starting)
				end
				if not hasAutomaticGearbox() then
					table.insert(more, getGearKeys())
				end
				if hasTestTools() and ScreenFacts.isGamepad() then
					local isPlayStation = ScreenFacts.isPlayStation()
					table.insert(
						more,
						if isPlayStation then PLAYSTATION_SETUP_KEY else XBOX_SETUP_KEY
					)
				end
				return more
			end)
		end),
		if starter then starter.Build(gas) else {},
		show(function()
			return props.IsDriving() and ScreenFacts.isTouch()
		end, function()
			return touchControls({
				Controls = props.Controls,
				IsMoving = isMoving,
				OnGas = function(new: Frame)
					pedal = new
				end,
				HasGearButtons = function()
					return not hasAutomaticGearbox()
				end,
			})
		end),
	})
end

-- What a passenger sees: the view and the way out, with their keys.
local function ridingScreen(props: Props): ScreenGui
	local view = topButton({
		Name = "SwitchView",
		Text = Module.withKey("View", VIEW_KEYS),
		LayoutOrder = 1,
	})
	cleanup(props.Controls:BindButton("SwitchView", view))
	-- At the edge, where the driver has it too.
	local leave = topButton({
		Name = "Leave",
		Text = Module.withKey("Get out", LEAVE_KEYS),
		LayoutOrder = 2,
	})
	cleanup(props.Controls:BindButton("Leave", leave))

	return create("ScreenGui")({
		Name = "RidingScreen",
		Enabled = props.IsRiding,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		create("UIScale")({ Scale = ScreenFacts.uiScale }),
		topRow({ view, leave }),
	})
end

--[[
	Puts the screens up for this player. They show themselves while IsDriving or
	IsRiding is true.
]]
function Module.mountAsync(props: Props)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	mount(function()
		return { drivingScreen(props), ridingScreen(props) }
	end, playerGui)
end

return Module
