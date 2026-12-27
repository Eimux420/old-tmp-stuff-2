--!strict

--[[
	The numbers on a petrol pump: litres above, and dalers below. After a sale they run
	up from nothing, as the wheels of an old pump do.
]]
local Module = {}

export type Display = {
	Litres: TextLabel,
	Cost: TextLabel,
	-- What it sold last, and how many seconds the numbers run already
	Sold: { Litres: number, Cost: number }?,
	Seconds: number,
}

const RUN_SECONDS = 2.5
const PIXELS = 100
const FAR = 60
const FACE = Color3.fromRGB(244, 240, 226)
const INK = Color3.fromRGB(34, 36, 40)
const WINDOW = Color3.fromRGB(16, 16, 18)
const ROW = 56
const GAP = 5

local function addText(parent: Instance, text: string, size: number): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Font = Enum.Font.BuilderSansBold
	label.TextSize = size
	label.TextColor3 = INK
	label.Text = text
	label.Parent = parent
	return label
end

-- A black window with a number in it, and beside it what is counted
local function addRow(parent: Instance, number: number, name: string): TextLabel
	local top = GAP + (number - 1) * (ROW + GAP)
	local window = addText(parent, "0", 50)
	window.Name = name
	window.BackgroundTransparency = 0
	window.BackgroundColor3 = WINDOW
	window.TextColor3 = FACE
	window.Position = UDim2.fromOffset(GAP, top)
	window.Size = UDim2.new(0.62, 0, 0, ROW)
	local unit = addText(parent, name, 22)
	unit.Name = "Unit"
	unit.Position = UDim2.new(0.62, GAP, 0, top)
	unit.Size = UDim2.new(0.38, -GAP, 0, ROW)
	return window
end

local function write(display: Display, share: number)
	local sold = display.Sold
	if sold then
		display.Litres.Text = string.format("%.1f", share * sold.Litres)
		display.Cost.Text = string.format("%d", math.round(share * sold.Cost))
	end
end

--[[
	Writes the numbers on the front of a plate, and what a litre costs under them.
]]
function Module.new(plate: BasePart, price: string): Display
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = PIXELS
	surface.LightInfluence = 0.2
	surface.MaxDistance = FAR
	local face = Instance.new("Frame")
	face.Name = "Face"
	face.Size = UDim2.fromScale(1, 1)
	face.BackgroundColor3 = FACE
	face.BorderSizePixel = 0
	face.Parent = surface
	local litres, cost = addRow(face, 1, "LITRES"), addRow(face, 2, "DALER")
	litres.Text = "0.0"
	local line = addText(face, price, 28)
	line.Name = "Price"
	line.Position = UDim2.fromOffset(0, 2 * (ROW + GAP))
	line.Size = UDim2.new(1, 0, 1, -2 * (ROW + GAP))
	surface.Parent = plate
	return { Litres = litres, Cost = cost, Sold = nil, Seconds = 0 }
end

-- Lets the numbers run up to these.
function Module.run(display: Display, litres: number, cost: number)
	display.Sold = { Litres = litres, Cost = cost }
	display.Seconds = 0
	write(display, 0)
end

function Module.step(display: Display, dt: number)
	if display.Sold and display.Seconds < RUN_SECONDS then
		display.Seconds += dt
		write(display, math.min(display.Seconds / RUN_SECONDS, 1))
	end
end

return Module
