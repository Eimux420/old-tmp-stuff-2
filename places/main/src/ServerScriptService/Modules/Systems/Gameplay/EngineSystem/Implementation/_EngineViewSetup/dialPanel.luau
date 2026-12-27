--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FuelRules = require("../../SystemPackage/FuelRules")

const create = Vide.create

const FACE = Color3.fromRGB(17, 18, 20)
const INK = Color3.fromRGB(232, 226, 206)
const QUIET_INK = Color3.fromRGB(142, 138, 126)
const NEEDLE = Color3.fromRGB(255, 104, 48)
const RED_INK = Color3.fromRGB(226, 72, 56)
const BLUE_INK = Color3.fromRGB(110, 168, 232)
const LAMP_OFF = Color3.fromRGB(48, 46, 42)
const AMBER = Color3.fromRGB(255, 184, 44)
const RED = Color3.fromRGB(255, 62, 44)
const FONT = Font.fromEnum(Enum.Font.BuilderSansBold)

-- How high the big dials and the small ones are. These and the next ones are
-- parts of the panel's height, so words and lines are as big on every dial.
const BIG, SMALL = 0.94, 0.55
const NUMBER_HEIGHT, LABEL_HEIGHT, GEAR_HEIGHT = 0.145, 0.107, 0.18
const THICK_LINE, THIN_LINE, NEEDLE_LINE = 0.0205, 0.0115, 0.028

-- A dial sweeps from the lower left to the lower right.
const FIRST_ANGLE = -125
const LAST_ANGLE = 125
const MOST_RPM, RED_RPM = 7000, 6000
-- km/h. The van reaches 120.
const MOST_SPEED = 140
-- °C
const HOTTEST, TOO_HOT = 120, 110

export type Props = {
	-- Whether the ignition is on. Without it every needle rests but the tank's,
	-- which would say that the tank is empty.
	IsOn: () -> boolean,
	Rpm: () -> number,
	-- km/h
	Speed: () -> number,
	-- The letter or number of the gear, or "" for somebody who can't know it
	Gear: () -> string,
	-- °C
	Temperature: () -> number,
	-- Litres of petrol in the tank
	Fuel: () -> number,
	IsCharging: () -> boolean,
	IsChokeOut: () -> boolean,
}

type Mark = { Share: number, Text: string?, Colour: Color3? }

type DialSpec = {
	Name: string,
	Position: UDim2,
	-- How high it is, as a part of the panel's height
	Size: number,
	-- What it measures, and how far down on it that stands
	Label: string,
	LabelY: number,
	Marks: { Mark },
	-- Where the needle points, from 0 to 1
	Share: () -> number,
	Gear: (() -> string)?,
	-- Whether the lamp behind the label is lit, for a dial that has one
	IsLit: (() -> boolean)?,
}

type LampSpec = {
	Name: string,
	LayoutOrder: number,
	Colour: Color3,
	IsOn: () -> boolean,
}

-- Cold and hot at the two ends, as in a real car. The mark at the top is 60 °C,
-- from which on the heater blows warm.
const TEMPERATURE_MARKS: { Mark } = {
	{ Share = 0, Text = "C", Colour = BLUE_INK },
	{ Share = 30 / HOTTEST },
	{ Share = 60 / HOTTEST },
	{ Share = 90 / HOTTEST },
	{ Share = TOO_HOT / HOTTEST, Colour = RED_INK },
	{ Share = 1, Text = "H", Colour = RED_INK },
}

const TANK_MARKS: { Mark } = {
	{ Share = 0, Text = "E", Colour = RED_INK },
	{ Share = FuelRules.Low / FuelRules.Tank, Colour = RED_INK },
	{ Share = 0.25 },
	{ Share = 0.5 },
	{ Share = 0.75 },
	{ Share = 1, Text = "F" },
}

local function rpmMarks(): { Mark }
	local marks: { Mark } = {}
	for rpm = 0, MOST_RPM, 500 do
		table.insert(marks, {
			Share = rpm / MOST_RPM,
			Text = if rpm % 1000 == 0 then tostring(rpm / 1000) else nil,
			Colour = if rpm >= RED_RPM then RED_INK else nil,
		})
	end
	return marks
end

local function speedMarks(): { Mark }
	local marks: { Mark } = {}
	for speed = 0, MOST_SPEED, 10 do
		table.insert(marks, {
			Share = speed / MOST_SPEED,
			Text = if speed % 20 == 0 then tostring(speed) else nil,
		})
	end
	return marks
end

local function angleAt(share: number): number
	return FIRST_ANGLE + (LAST_ANGLE - FIRST_ANGLE) * math.clamp(share, 0, 1)
end

local function words(props: {
	Name: string,
	Middle: Vector2,
	Size: Vector2,
	Text: string | () -> string,
	Colour: Color3 | () -> Color3,
}): TextLabel
	return create("TextLabel")({
		Name = props.Name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(props.Middle.X, props.Middle.Y),
		Size = UDim2.fromScale(props.Size.X, props.Size.Y),
		BackgroundTransparency = 1,
		FontFace = FONT,
		TextColor3 = props.Colour,
		TextScaled = true,
		Text = props.Text,
	} :: any)
end

local function mark(spec: Mark, size: number): { Instance }
	local angle = angleAt(spec.Share)
	local radians = math.rad(angle)
	local direction = Vector2.new(math.sin(radians), -math.cos(radians))
	local middle = Vector2.new(0.5, 0.5)
	local at = middle + 0.44 * direction
	local colour = spec.Colour or INK
	local line: Instance = create("Frame")({
		Name = "Mark",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(at.X, at.Y),
		Size = UDim2.fromScale((if spec.Text then THICK_LINE else THIN_LINE) / size, 0.075),
		Rotation = angle,
		BackgroundColor3 = colour,
		BorderSizePixel = 0,
	})
	if not spec.Text then
		return { line }
	end
	return {
		line,
		words({
			Name = "Number",
			Middle = middle + 0.29 * direction,
			Size = Vector2.new(0.26, NUMBER_HEIGHT / size),
			Text = spec.Text,
			Colour = colour,
		}),
	}
end

local function dial(spec: DialSpec): Frame
	local size, isLit = spec.Size, spec.IsLit
	local marks = {}
	for i, one in spec.Marks do
		marks[i] = mark(one, size)
	end
	return create("Frame")({
		Name = spec.Name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = spec.Position,
		Size = UDim2.fromScale(size, size),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = FACE,
		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIStroke")({ Color = QUIET_INK, Thickness = if size == BIG then 3 else 2 }),
		marks,
		if isLit
			then create("Frame")({
				Name = "Lamp",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, spec.LabelY),
				Size = UDim2.fromScale(0.46, 0.17),
				BackgroundColor3 = AMBER,
				Visible = isLit,
				create("UICorner")({ CornerRadius = UDim.new(0.25, 0) }),
			} :: any)
			else {},
		words({
			Name = "Label",
			Middle = Vector2.new(0.5, spec.LabelY),
			Size = Vector2.new(0.6, LABEL_HEIGHT / size),
			Text = spec.Label,
			Colour = function()
				return if isLit and isLit() then FACE else QUIET_INK
			end,
		}),
		if spec.Gear
			then words({
				Name = "Gear",
				Middle = Vector2.new(0.5, 0.875),
				Size = Vector2.new(0.2, GEAR_HEIGHT / size),
				Text = spec.Gear,
				Colour = INK,
			})
			else {},
		-- A frame turns about its middle, so the needle is half of a longer one. Vide
		-- puts the marks in last, and they would lie over it.
		create("Frame")({
			Name = "Needle",
			ZIndex = 2,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(NEEDLE_LINE / size, 0.8),
			BackgroundTransparency = 1,
			Rotation = function()
				return angleAt(spec.Share())
			end,
			create("Frame")({
				Size = UDim2.fromScale(1, 0.58),
				BackgroundColor3 = NEEDLE,
				BorderSizePixel = 0,
			}),
		} :: any),
		create("Frame")({
			Name = "Cap",
			ZIndex = 3,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.14, 0.14),
			BackgroundColor3 = Color3.fromRGB(34, 34, 36),
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		}),
	} :: any)
end

local function lamp(spec: LampSpec): Frame
	return create("Frame")({
		Name = spec.Name,
		LayoutOrder = spec.LayoutOrder,
		Size = UDim2.fromScale(0.32, 1),
		BackgroundTransparency = 1,
		create("Frame")({
			Name = "Bulb",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(0.5, 0.5),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundColor3 = function()
				return if spec.IsOn() then spec.Colour else LAMP_OFF
			end,
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		} :: any),
		words({
			Name = "Label",
			Middle = Vector2.new(0.5, 0.8),
			Size = Vector2.new(1, 0.4),
			Text = spec.Name,
			Colour = function()
				return if spec.IsOn() then INK else QUIET_INK
			end,
		}),
	} :: any)
end

--[[
	What stands on the van's dashboard: the revs on the left and the speed on the
	right, with the tank, the engine's temperature and three warning lamps between
	them.
]]
local function dialPanel(props: Props): Frame
	-- A needle that rests while the ignition is off
	local function whileOn(share: () -> number): () -> number
		return function()
			return if props.IsOn() then share() else 0
		end
	end

	return create("Frame")({
		Name = "Panel",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(28, 27, 26),
		BorderSizePixel = 0,
		dial({
			Name = "Revs",
			Position = UDim2.fromScale(0.17, 0.5),
			Size = BIG,
			Label = "RPM x1000",
			LabelY = 0.79,
			Marks = rpmMarks(),
			Share = whileOn(function()
				return props.Rpm() / MOST_RPM
			end),
		}),
		dial({
			Name = "Speed",
			Position = UDim2.fromScale(0.83, 0.5),
			Size = BIG,
			Label = "KM/H",
			LabelY = 0.745,
			Marks = speedMarks(),
			Share = whileOn(function()
				return props.Speed() / MOST_SPEED
			end),
			Gear = function()
				return if props.IsOn() then props.Gear() else ""
			end,
		}),
		dial({
			Name = "Tank",
			Position = UDim2.fromScale(0.409, 0.36),
			Size = SMALL,
			Label = "TANK",
			LabelY = 0.83,
			Marks = TANK_MARKS,
			Share = function()
				return props.Fuel() / FuelRules.Tank
			end,
			IsLit = function()
				return props.IsOn() and props.Fuel() <= FuelRules.Low
			end,
		}),
		dial({
			Name = "Temperature",
			Position = UDim2.fromScale(0.591, 0.36),
			Size = SMALL,
			Label = "ENGINE",
			LabelY = 0.83,
			Marks = TEMPERATURE_MARKS,
			Share = whileOn(function()
				return props.Temperature() / HOTTEST
			end),
		}),
		create("Frame")({
			Name = "Lamps",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.715),
			Size = UDim2.fromScale(0.38, 0.27),
			BackgroundTransparency = 1,
			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0.02, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			lamp({ Name = "IGNITION", LayoutOrder = 1, Colour = AMBER, IsOn = props.IsOn }),
			lamp({
				Name = "BATTERY",
				LayoutOrder = 2,
				Colour = RED,
				IsOn = function()
					return props.IsOn() and not props.IsCharging()
				end,
			}),
			lamp({
				Name = "CHOKE",
				LayoutOrder = 3,
				Colour = AMBER,
				IsOn = function()
					return props.IsOn() and props.IsChokeOut()
				end,
			}),
		} :: any),
	} :: any)
end

return dialPanel
