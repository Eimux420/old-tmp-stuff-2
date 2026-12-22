--!strict

const Players = game:GetService("Players")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const EngineClientService = require("../../SystemPackage/EngineClientService")

const create, source = Vide.create, Vide.source

type Engine = EngineClientService.Engine

export type Dials = {
	Step: (engine: Engine) -> (),
	Destroy: () -> (),
}

type Mark = { Share: number, Text: string?, IsRed: boolean? }

type DialSpec = {
	Name: string,
	Position: UDim2,
	Marks: { Mark },
	-- Where the needle points, from 0 to 1.
	Share: () -> number,
}

type LampSpec = {
	Name: string,
	LayoutOrder: number,
	Colour: Color3,
	IsOn: () -> boolean,
}

const PIXELS_PER_STUD = 200
const FACE = Color3.fromRGB(17, 18, 20)
const INK = Color3.fromRGB(232, 226, 206)
const QUIET_INK = Color3.fromRGB(142, 138, 126)
const NEEDLE = Color3.fromRGB(255, 104, 48)
const RED_INK = Color3.fromRGB(226, 72, 56)
const LAMP_OFF = Color3.fromRGB(48, 46, 42)
const AMBER = Color3.fromRGB(255, 184, 44)
const RED = Color3.fromRGB(255, 62, 44)
const FONT = Font.fromEnum(Enum.Font.BuilderSansBold)

-- A dial sweeps from the lower left to the lower right.
const FIRST_ANGLE = -125
const LAST_ANGLE = 125
const MOST_RPM = 7000
const COLDEST, HOTTEST = -40, 120
const TOO_HOT = 110

-- The starter pulls the lights down, more so with a weak battery.
const DIMMEST = 0.35

local Module = {}

local function angleAt(share: number): number
	return FIRST_ANGLE + (LAST_ANGLE - FIRST_ANGLE) * math.clamp(share, 0, 1)
end

local function mark(spec: Mark): Instance
	local angle = angleAt(spec.Share)
	local radians = math.rad(angle)
	local direction = Vector2.new(math.sin(radians), -math.cos(radians))
	local colour = if spec.IsRed then RED_INK else INK
	return create("Folder")({
		create("Frame")({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + 0.44 * direction.X, 0.5 + 0.44 * direction.Y),
			Size = UDim2.fromScale(if spec.Text then 0.022 else 0.012, 0.075),
			Rotation = angle,
			BackgroundColor3 = colour,
			BorderSizePixel = 0,
		} :: any),
		create("TextLabel")({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + 0.32 * direction.X, 0.5 + 0.32 * direction.Y),
			Size = UDim2.fromScale(0.24, 0.13),
			BackgroundTransparency = 1,
			FontFace = FONT,
			TextColor3 = colour,
			TextScaled = true,
			Text = spec.Text or "",
		} :: any),
	})
end

local function dial(spec: DialSpec): Instance
	local marks = {}
	for i, one in spec.Marks do
		marks[i] = mark(one)
	end
	return create("Frame")({
		Name = spec.Name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = spec.Position,
		Size = UDim2.fromScale(0.94, 0.94),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = FACE,
		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIStroke")({ Color = QUIET_INK, Thickness = 3 }),
		marks,
		create("TextLabel")({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.79),
			Size = UDim2.fromScale(0.5, 0.11),
			BackgroundTransparency = 1,
			FontFace = FONT,
			TextColor3 = QUIET_INK,
			TextScaled = true,
			Text = spec.Name,
		} :: any),
		-- A frame turns about its middle, so the needle is half of a longer one.
		create("Frame")({
			Name = "Needle",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.03, 0.8),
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
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.14, 0.14),
			BackgroundColor3 = Color3.fromRGB(34, 34, 36),
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		}),
	} :: any)
end

local function lamp(spec: LampSpec): Instance
	return create("Frame")({
		Name = spec.Name,
		LayoutOrder = spec.LayoutOrder,
		Size = UDim2.fromScale(1, 0.26),
		BackgroundTransparency = 1,
		create("Frame")({
			Name = "Bulb",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(0.56, 0.56),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundColor3 = function()
				return if spec.IsOn() then spec.Colour else LAMP_OFF
			end,
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		} :: any),
		create("TextLabel")({
			Position = UDim2.fromScale(0, 0.6),
			Size = UDim2.fromScale(1, 0.38),
			BackgroundTransparency = 1,
			FontFace = FONT,
			TextColor3 = function()
				return if spec.IsOn() then INK else QUIET_INK
			end,
			TextScaled = true,
			Text = spec.Name,
		} :: any),
	} :: any)
end

local function rpmMarks(): { Mark }
	local marks: { Mark } = {}
	for thousand = 0, 7 do
		local isRed = thousand >= 6
		table.insert(marks, {
			Share = thousand * 1000 / MOST_RPM,
			Text = tostring(thousand),
			IsRed = isRed,
		})
		if thousand < 7 then
			table.insert(marks, { Share = (thousand + 0.5) * 1000 / MOST_RPM, IsRed = isRed })
		end
	end
	return marks
end

local function temperatureMarks(): { Mark }
	local marks: { Mark } = {}
	for degrees = COLDEST, HOTTEST, 10 do
		table.insert(marks, {
			Share = (degrees - COLDEST) / (HOTTEST - COLDEST),
			Text = if degrees % 40 == 0 then tostring(degrees) else nil,
			IsRed = degrees >= TOO_HOT,
		})
	end
	return marks
end

--[[
	Draws the van's dials on a part: revs, engine temperature and three warning
	lamps. The needles only move with the ignition on, as in the real van.
]]
function Module.new(panel: BasePart): Dials
	local rpm, temperature = source(0), source(0)
	local isOn, isStarting, isCharging, isChokeOut =
		source(false), source(false), source(false), source(false)
	local brightness = source(1)
	local gui: SurfaceGui

	local unmount = Vide.mount(function()
		gui = create("SurfaceGui")({
			Name = "VanDials",
			Adornee = panel,
			Face = Enum.NormalId.Back,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = PIXELS_PER_STUD,
			LightInfluence = 0.2,
			Brightness = brightness,
			ResetOnSpawn = false,
			create("Frame")({
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(28, 27, 26),
				BorderSizePixel = 0,
				dial({
					Name = "RPM x1000",
					Position = UDim2.fromScale(0.2, 0.5),
					Marks = rpmMarks(),
					Share = function()
						return if isOn() then rpm() / MOST_RPM else 0
					end,
				}),
				dial({
					Name = "ENGINE °C",
					Position = UDim2.fromScale(0.8, 0.5),
					Marks = temperatureMarks(),
					Share = function()
						return if isOn() then (temperature() - COLDEST) / (HOTTEST - COLDEST) else 0
					end,
				}),
				create("Frame")({
					Name = "Lamps",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.24, 0.88),
					BackgroundTransparency = 1,
					create("UIListLayout")({
						Padding = UDim.new(0.06, 0),
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					lamp({ Name = "IGNITION", LayoutOrder = 1, Colour = AMBER, IsOn = isOn }),
					lamp({
						Name = "BATTERY",
						LayoutOrder = 2,
						Colour = RED,
						IsOn = function()
							return isOn() and not isCharging()
						end,
					}),
					lamp({
						Name = "CHOKE",
						LayoutOrder = 3,
						Colour = AMBER,
						IsOn = function()
							return isOn() and isChokeOut()
						end,
					}),
				} :: any),
			} :: any),
		} :: any) :: SurfaceGui
		-- Unmounting alone would leave it in the PlayerGui.
		Vide.cleanup(gui)
		return gui
	end, Players.LocalPlayer:WaitForChild("PlayerGui"))

	return {
		Step = function(engine: Engine)
			local state = engine.State
			-- Nobody sees a needle turn by a hair, and every turn draws the dial.
			rpm(math.round(engine.Rpm / 10) * 10)
			temperature(math.round(state.Temperature))
			isStarting(state.Phase == "Cranking" or state.Phase == "Clicking")
			isOn(EngineClientService:IsIgnitionOn(engine))
			isCharging(state.Phase == "Running")
			isChokeOut(state.Choke > 0)
			-- A battery that turns the starter fast has more left for the lamps.
			brightness(
				if isStarting()
					then DIMMEST + (0.85 - DIMMEST) * engine.Readings.CrankSpeed
					else 1.1
			)
		end,
		Destroy = unmount,
	}
end

return Module
