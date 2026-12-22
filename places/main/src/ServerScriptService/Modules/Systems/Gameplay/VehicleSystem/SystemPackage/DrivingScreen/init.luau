--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")
Vide.strict = RunService:IsStudio()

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

const cleanup = Vide.cleanup
const create = Vide.create
const effect = Vide.effect
const mount = Vide.mount
const show = Vide.show
const source = Vide.source

const KEYS = "W gas    S brake    A D steer    Space handbrake\n"
	.. "E Q gears    V view    R upright    X get out"
const GAMEPAD_KEYS = "RT gas    LT brake    Left stick steer    B handbrake\n"
	.. "RB LB gears    R3 view    View button upright    Y get out"

export type Props = {
	IsDriving: () -> boolean,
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
	What the driver sees over the world while driving, made of Vide.
]]
local Module = {}

local function topButton(name: string, text: string, order: number): TextButton
	return create("TextButton")({
		Name = name,
		LayoutOrder = order,
		Size = UDim2.fromOffset(78, 72),
		BackgroundColor3 = Theme.Button,
		BackgroundTransparency = 0.25,
		Font = Theme.BoldFont,
		Text = text,
		TextColor3 = Theme.Text,
		TextSize = 17,

		create("UICorner")({ CornerRadius = Theme.Corner }),
	})
end

local function topButtons(controls: DrivingControls.DrivingControls, setup: TextButton): Frame
	local upright = topButton("PutUpright", "Upright", 1)
	cleanup(controls:BindButton("PutUpright", upright))
	local view = topButton("SwitchView", "View", 2)
	cleanup(controls:BindButton("SwitchView", view))
	local leave = topButton("Leave", "Get out", 4)
	cleanup(controls:BindButton("Leave", leave))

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
		setup,
		upright,
		view,
		leave,
	})
end

local function keyHints(): TextLabel
	return create("TextLabel")({
		Name = "KeyHints",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -12),
		Size = UDim2.fromOffset(410, 54),
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = Theme.PlateTransparency,
		Font = Theme.Font,
		Text = function()
			return if ScreenFacts.isGamepad() then GAMEPAD_KEYS else KEYS
		end,
		TextColor3 = Theme.Text,
		TextSize = 16,

		create("UICorner")({ CornerRadius = Theme.Corner }),
	})
end

local function drivingScreen(props: Props): ScreenGui
	local function hasAutomaticGearbox(): boolean
		return props.Settings().HasAutomaticGearbox
	end

	-- The panel would hide the road on a phone, so there it opens on a tap.
	local isSetupOpen = source(false)
	local function isRoomy(): boolean
		return not (ScreenFacts.isTouch() or ScreenFacts.isSmall())
	end
	-- Third, because the open panel covers the first button on a small phone.
	local setup = topButton("Setup", "Setup", 3)
	effect(function()
		setup.Visible = not isRoomy()
	end)
	setup.Activated:Connect(function()
		isSetupOpen(not isSetupOpen())
	end)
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
		topButtons(props.Controls, setup),
		setupPanel({
			IsShown = function()
				return isRoomy() or isSetupOpen()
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
			return ScreenFacts.isWide() and not ScreenFacts.isTouch()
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

--[[
	Puts the screen up for this player. It shows itself while IsDriving is true.
]]
function Module.mountAsync(props: Props)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	mount(function()
		return drivingScreen(props)
	end, playerGui)
end

return Module
