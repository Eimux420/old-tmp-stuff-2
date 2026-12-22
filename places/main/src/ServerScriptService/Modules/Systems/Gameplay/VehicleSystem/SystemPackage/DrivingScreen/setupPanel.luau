--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const DrivingAssists = require("../DrivingAssists")
const GripCatalog = require("../GripCatalog")
const Theme = require("./Theme")

const ROW_HEIGHT = 44
const GAP = 6
const LABEL_WIDTH = 128

export type Props = {
	IsShown: () -> boolean,
	Tyre: () -> GripCatalog.Tyre,
	Settings: () -> DrivingAssists.Settings,
	OnPickTyre: (tyre: GripCatalog.Tyre) -> (),
	OnPickSettings: (settings: DrivingAssists.Settings) -> (),
}

type Choice = {
	Text: string,
	IsPicked: () -> boolean,
	OnPicked: () -> (),
}

-- One of a row's choices. Count is how many the row has.
local function choiceButton(props: { Choice: Choice, Count: number }): TextButton
	local choice, count = props.Choice, props.Count
	return create("TextButton")({
		Name = choice.Text,
		-- A gamepad that starts picking buttons starts in this panel.
		SelectionOrder = -1,
		Size = UDim2.new(1 / count, -GAP * (count - 1) / count, 1, 0),
		BackgroundColor3 = function()
			return if choice.IsPicked() then Theme.Chosen else Theme.Button
		end,
		Font = Theme.BoldFont,
		Text = choice.Text,
		TextColor3 = Theme.Text,
		TextSize = 17,
		Activated = choice.OnPicked,

		create("UICorner")({ CornerRadius = UDim.new(0, 8) }),
	})
end

local function row(props: { LayoutOrder: number, Label: string, Choices: { Choice } }): Frame
	local buttons: { TextButton } = {}
	for _, choice in props.Choices do
		table.insert(buttons, choiceButton({ Choice = choice, Count = #props.Choices }))
	end
	return create("Frame")({
		Name = props.Label,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		BackgroundTransparency = 1,

		create("TextLabel")({
			Name = "Label",
			Size = UDim2.new(0, LABEL_WIDTH, 1, 0),
			BackgroundTransparency = 1,
			Font = Theme.Font,
			Text = props.Label,
			TextColor3 = Theme.Text,
			TextSize = 17,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		create("Frame")({
			Name = "Choices",
			Position = UDim2.fromOffset(LABEL_WIDTH, 0),
			Size = UDim2.new(1, -LABEL_WIDTH, 1, 0),
			BackgroundTransparency = 1,

			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, GAP),
			}),
			buttons,
		}),
	})
end

--[[
	The tyres and the driving assists, to switch while driving.
]]
local function setupPanel(props: Props): Frame
	local function pick(change: (settings: DrivingAssists.Settings) -> ())
		local settings = table.clone(props.Settings())
		change(settings)
		props.OnPickSettings(settings)
	end

	local tyres: { Choice } = {}
	for _, tyre: GripCatalog.Tyre in GripCatalog.Tyres do
		table.insert(tyres, {
			Text = tyre :: string,
			IsPicked = function()
				return props.Tyre() == tyre
			end,
			OnPicked = function()
				props.OnPickTyre(tyre)
			end,
		})
	end

	local function steering(assist: DrivingAssists.SteeringAssist): Choice
		return {
			Text = assist,
			IsPicked = function()
				return props.Settings().Steering == assist
			end,
			OnPicked = function()
				pick(function(settings: DrivingAssists.Settings)
					settings.Steering = assist
				end)
			end,
		}
	end

	local function offOn(
		key: "HasAutomaticGearbox" | "HasGripHelper" | "HasBrakeHelper"
	): { Choice }
		local function choice(text: string, isOn: boolean): Choice
			return {
				Text = text,
				IsPicked = function()
					return props.Settings()[key] == isOn
				end,
				OnPicked = function()
					pick(function(settings: DrivingAssists.Settings)
						settings[key] = isOn
					end)
				end,
			}
		end
		return { choice("Off", false), choice("On", true) }
	end

	return create("Frame")({
		Name = "Setup",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(400, 5 * ROW_HEIGHT + 4 * GAP + 20),
		Visible = props.IsShown,
		-- Keeps a thumb on the panel from turning the driver's head.
		Active = true,
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = 0.15,
		ZIndex = 5,

		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("UIPadding")({
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		create("UIListLayout")({ Padding = UDim.new(0, GAP) }),
		row({ LayoutOrder = 1, Label = "Tyres", Choices = tyres }),
		row({
			LayoutOrder = 2,
			Label = "Steering assist",
			Choices = { steering("Off"), steering("Light"), steering("Strong") },
		}),
		row({
			LayoutOrder = 3,
			Label = "Automatic gears",
			Choices = offOn("HasAutomaticGearbox"),
		}),
		row({ LayoutOrder = 4, Label = "Grip helper", Choices = offOn("HasGripHelper") }),
		row({ LayoutOrder = 5, Label = "Brake helper", Choices = offOn("HasBrakeHelper") }),
	})
end

return setupPanel
