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
const GAMEPAD_KEYS = {
	"RT gas    LT brake",
	"Left stick steer    B handbrake",
	"RB LB gears    R3 view",
	"View button upright    Y get out",
}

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

local function topButton(props: {
	Name: string,
	Text: string,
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

local function topButtons(props: {
	Controls: DrivingControls.DrivingControls,
	HasSetupButton: () -> boolean,
	OnSetup: () -> (),
}): Frame
	local upright = topButton({ Name = "PutUpright", Text = "Upright", LayoutOrder = 1 })
	cleanup(props.Controls:BindButton("PutUpright", upright))
	local view = topButton({ Name = "SwitchView", Text = "View", LayoutOrder = 2 })
	cleanup(props.Controls:BindButton("SwitchView", view))
	local leave = topButton({ Name = "Leave", Text = "Get out", LayoutOrder = 4 })
	cleanup(props.Controls:BindButton("Leave", leave))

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
		upright,
		view,
		-- Third, because the open panel covers the first button on a small
		-- phone.
		topButton({
			Name = "Setup",
			Text = "Setup",
			LayoutOrder = 3,
			Visible = props.HasSetupButton,
			Activated = props.OnSetup,
		}),
		leave,
	})
end

-- What the keys do, in four short lines or in two long ones.
local function keyHints(): TextLabel
	return create("TextLabel")({
		Name = "KeyHints",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -12),
		Size = function()
			return if ScreenFacts.isRoomy()
				then UDim2.fromOffset(410, 54)
				else UDim2.fromOffset(204, 80)
		end,
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = Theme.PlateTransparency,
		Font = Theme.Font,
		Text = function()
			local keys = if ScreenFacts.isGamepad() then GAMEPAD_KEYS else KEYS
			local between = if ScreenFacts.isRoomy() then "    " else "\n"
			return `{keys[1]}{between}{keys[2]}\n{keys[3]}{between}{keys[4]}`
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
