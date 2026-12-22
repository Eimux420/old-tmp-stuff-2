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
const Theme = require("@self/Theme")
const VehicleTypes = require("./VehicleTypes")
const setupPanel = require("@self/setupPanel")
const speedometer = require("@self/speedometer")
const touchControls = require("@self/touchControls")
const wheelPanel = require("@self/wheelPanel")

const KEYS = {
	"W gas    S brake",
	"A D steer    Space handbrake",
	"E Q gears    V view",
	"R upright    X get out",
}
const XBOX_KEYS = {
	"RT gas    Left stick steer",
	"LT brake    B handbrake",
	"RB LB gears    Y get out",
	"RS view    D-pad down upright",
	"View button setup",
}
const PLAYSTATION_KEYS = {
	"R2 gas    Left stick steer",
	"L2 brake    Circle handbrake",
	"R1 L1 gears    Triangle get out",
	"R3 view    D-pad down upright",
	"Create button setup",
}
const HINT_TEXT_SIZE = 16

export type Props = {
	IsDriving: () -> boolean,
	-- Whether the player sits in a car, but not at its wheel
	IsRiding: () -> boolean,
	Controls: DrivingControls.DrivingControls,
	Readings: () -> VehicleTypes.Readings,
	-- Metres that the last stop from 50 km/h took
	LastStop: () -> number?,
	Tyre: () -> GripCatalog.Tyre,
	Settings: () -> DrivingAssists.Settings,
	OnPickTyre: (tyre: GripCatalog.Tyre) -> (),
	OnPickSettings: (settings: DrivingAssists.Settings) -> (),
}

--[[
	What the driver sees over the world while driving, and a passenger while
	riding along, made of Vide.
]]
local Module = {}

local function topButton(props: {
	Name: string,
	Text: string | () -> string,
	LayoutOrder: number,
	Visible: (() -> boolean)?,
	Activated: (() -> ())?,
}): TextButton
	return create("TextButton")({
		Name = props.Name,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromOffset(78, 72),
		Visible = props.Visible or true,
		BackgroundColor3 = Theme.Button,
		BackgroundTransparency = 0.25,
		Font = Theme.BoldFont,
		Text = props.Text,
		TextColor3 = Theme.Text,
		TextSize = 17,
		Activated = props.Activated,

		create("UICorner")({ CornerRadius = Theme.Corner }),
	})
end

-- The buttons at the top right.
local function topRow(buttons: { TextButton }): Frame
	return create("Frame")({
		Name = "TopButtons",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, 8),
		Size = UDim2.fromOffset(340, 72),
		BackgroundTransparency = 1,

		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 8),
		}),
		buttons,
	})
end

local function topButtons(props: {
	Controls: DrivingControls.DrivingControls,
	HasSetupButton: () -> boolean,
	OnSetup: () -> (),
}): Frame
	local upright = topButton({ Name = "PutUpright", Text = "Upright", LayoutOrder = 1 })
	cleanup(props.Controls:BindButton("PutUpright", upright))
	local view = topButton({ Name = "SwitchView", Text = "View", LayoutOrder = 2 })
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
	local leave = topButton({ Name = "Leave", Text = "Get out", LayoutOrder = 4 })
	cleanup(props.Controls:BindButton("Leave", leave))

	return topRow({ upright, view, setup, leave })
end

local function getKeys(): { string }
	if ScreenFacts.isPlayStation() then
		return PLAYSTATION_KEYS
	end
	return if ScreenFacts.isGamepad() then XBOX_KEYS else KEYS
end

-- What the keys do, in short lines or in half as many long ones.
local function getHintLines(): { string }
	local keys = getKeys()
	if not ScreenFacts.isRoomy() then
		return keys
	end
	local lines = {}
	for i = 1, #keys, 2 do
		table.insert(lines, if keys[i + 1] then `{keys[i]}    {keys[i + 1]}` else keys[i])
	end
	return lines
end

local function keyHints(): TextLabel
	return create("TextLabel")({
		Name = "KeyHints",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -12),
		-- AutomaticSize keeps the old size when the text gets another line.
		Size = function()
			local width = if ScreenFacts.isRoomy() then 410 else 204
			return UDim2.fromOffset(width, (#getHintLines() + 1) * HINT_TEXT_SIZE)
		end,
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = Theme.PlateTransparency,
		Font = Theme.Font,
		Text = function()
			return table.concat(getHintLines(), "\n")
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

	-- The panel would hide the road on a small screen, so there it opens on a
	-- tap.
	local isSetupOpen = source(false)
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

		create("UIScale")({ Scale = ScreenFacts.uiScale }),
		wheelPanel({ Readings = props.Readings }),
		speedometer({
			Readings = props.Readings,
			LastStop = props.LastStop,
			HasAutomaticGearbox = hasAutomaticGearbox,
		}),
		topButtons({
			Controls = props.Controls,
			HasSetupButton = function()
				return not isSetupFixed()
			end,
			OnSetup = function()
				isSetupOpen(not isSetupOpen())
			end,
		}),
		setupPanel({
			IsShown = function()
				return isSetupFixed() or isSetupOpen()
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
			return not ScreenFacts.isTouch()
		end, keyHints),
		show(function()
			return props.IsDriving() and ScreenFacts.isTouch()
		end, function()
			return touchControls({
				Controls = props.Controls,
				HasGearButtons = function()
					return not hasAutomaticGearbox()
				end,
			})
		end),
	})
end

-- A button's words, and below them the key that does the same.
local function withKey(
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

-- What a passenger sees: the view and the way out, with their keys.
local function ridingScreen(props: Props): ScreenGui
	local view = topButton({
		Name = "SwitchView",
		Text = withKey("View", { Key = "V", Xbox = "RS", PlayStation = "R3" }),
		LayoutOrder = 1,
	})
	cleanup(props.Controls:BindButton("SwitchView", view))
	-- At the edge, where the driver has it too.
	local leave = topButton({
		Name = "Leave",
		Text = withKey("Get out", { Key = "X", Xbox = "Y", PlayStation = "Triangle" }),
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
