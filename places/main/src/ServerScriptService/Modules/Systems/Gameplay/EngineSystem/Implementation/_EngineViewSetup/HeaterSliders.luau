--!strict

const Players = game:GetService("Players")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

export type HeaterSliders = {
	-- Takes how far up the heater is, from 0 for normal to 1 for high.
	Show: (heat: number) -> (),
	Destroy: () -> (),
}

const PIXELS_PER_STUD = 200
-- Studs. From farther away nobody can tell where a slider is.
const FARTHEST = 25

-- The plate, the slots and the sliders look as they do on the painted dashboard.
const PLATE = Color3.fromRGB(37, 39, 42)
const SLOT = Color3.fromRGB(5, 5, 6)
const RED = Color3.fromRGB(194, 58, 36)
const CREAM = Color3.fromRGB(217, 213, 203)
const BLUE = Color3.fromRGB(63, 107, 159)
const MIDDLE = Vector2.new(0.5, 0.5)

-- Where the red slider is at normal and at high, as a part of the plate's width
const NORMAL_AT, HIGH_AT = 0.38, 0.86

local Module = {}

local function slider(row: number, colour: Color3, at: () -> number): { Instance }
	return {
		create("Frame")({
			Name = "Slot",
			AnchorPoint = MIDDLE,
			Position = UDim2.fromScale(0.5, row),
			Size = UDim2.fromScale(0.76, 0.08),
			BackgroundColor3 = SLOT,
			BorderSizePixel = 0,
		}),
		create("Frame")({
			Name = "Slider",
			AnchorPoint = MIDDLE,
			Position = function()
				return UDim2.fromScale(at(), row)
			end,
			Size = UDim2.fromScale(0.05, 0.18),
			BackgroundColor3 = colour,
			BorderSizePixel = 0,
		} :: any),
	}
end

--[[
	Draws the heater's three sliders on a part that lies over the painted ones. The
	red one says how high the heater is, and the other two stay where they are.
]]
function Module.new(panel: BasePart): HeaterSliders
	local heat = source(0)

	local unmount = Vide.mount(function()
		local gui = create("SurfaceGui")({
			Name = "VanHeater",
			Adornee = panel,
			Face = Enum.NormalId.Back,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = PIXELS_PER_STUD,
			MaxDistance = FARTHEST,
			-- With all of the light around it the sliders would be black at night.
			LightInfluence = 0.4,
			ResetOnSpawn = false,
			create("Frame")({
				Name = "Plate",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = PLATE,
				BorderSizePixel = 0,
				slider(0.23, RED, function()
					return NORMAL_AT + (HIGH_AT - NORMAL_AT) * heat()
				end),
				slider(0.5, CREAM, function()
					return 0.68
				end),
				slider(0.77, BLUE, function()
					return 0.24
				end),
			} :: any),
		} :: any) :: SurfaceGui
		-- Unmounting alone would leave it in the PlayerGui.
		Vide.cleanup(gui)
		return gui
	end, Players.LocalPlayer:WaitForChild("PlayerGui"))

	return {
		Show = function(value: number)
			-- Every move draws the plate, and nobody sees one of a hair.
			heat(math.round(value * 50) / 50)
		end,
		Destroy = unmount,
	}
end

return Module
