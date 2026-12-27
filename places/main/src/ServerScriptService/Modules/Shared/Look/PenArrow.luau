--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("../Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	An arrow that somebody has drawn with a red pen from one point to another. It is made
	of short strokes, because a picture of one would be as thick as it is long.
]]
local Module = {}

-- One straight stroke: its middle, its length, and how far it is turned, in degrees
export type Stroke = { Middle: Vector2, Length: number, Turn: number }

-- How many strokes make the line, and the head
const LINE, HEAD = 4, 2
-- In units
const THICK, HEAD_LENGTH = 4.5, 15
-- How far the line bends to one side, as a part of its length
const BEND = 0.25
-- Between the line and each stroke of the head, in degrees
const HEAD_OPEN = 36

local function stroke(from: Vector2, to: Vector2): Stroke
	local way = to - from
	return {
		Middle = (from + to) / 2,
		Length = way.Magnitude,
		Turn = math.deg(math.atan2(way.Y, way.X)),
	}
end

local function turned(way: Vector2, degrees: number): Vector2
	local angle = math.rad(degrees)
	local cos, sin = math.cos(angle), math.sin(angle)
	return Vector2.new(way.X * cos - way.Y * sin, way.X * sin + way.Y * cos)
end

--[[
	The strokes of an arrow whose tip is at to, with a head of this length: first those of
	the line, and then the two of the head.
]]
function Module.strokes(from: Vector2, to: Vector2, head: number): { Stroke }
	local way = to - from
	local bend = (from + to) / 2 + Vector2.new(-way.Y, way.X) * BEND
	local list: { Stroke } = {}
	local last = from
	for piece = 1, LINE do
		local part = piece / LINE
		local at = from:Lerp(bend, part):Lerp(bend:Lerp(to, part), part)
		table.insert(list, stroke(last, at))
		last = at
	end
	local back = (bend - to).Unit * head
	table.insert(list, stroke(to + turned(back, HEAD_OPEN), to))
	table.insert(list, stroke(to + turned(back, -HEAD_OPEN), to))
	return list
end

--[[
	A component. It fills its parent, and from and to are points in that, in pixels.
]]
function Module.penArrow(from: () -> Vector2, to: () -> Vector2): Instance
	const strokes = Vide.derive(function()
		return Module.strokes(from(), to(), HEAD_LENGTH * Screen.scale())
	end)
	const pieces: { Instance } = {}
	for index = 1, LINE + HEAD do
		pieces[index] = create("Frame")({
			Name = "Stroke",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = function()
				local middle = strokes()[index].Middle
				return UDim2.fromOffset(middle.X, middle.Y)
			end,
			-- The round ends lie over each other.
			Size = function()
				local thick = THICK * Screen.scale()
				return UDim2.fromOffset(strokes()[index].Length + thick, thick)
			end,
			Rotation = function()
				return strokes()[index].Turn
			end,
			BackgroundColor3 = Theme.RedPen,
			BorderSizePixel = 0,
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		})
	end
	return create("Frame")({
		Name = "PenArrow",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		pieces,
	} :: any)
end

return Module
