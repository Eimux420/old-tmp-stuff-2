--!strict

const Shapes = require("./Shapes")

const COLOUR = Color3.fromRGB(40, 36, 34)
-- How far inside a wall and over a ceiling a block stays, so that nobody sees it
const SLACK = 0.1
const THICKNESS = 0.6

--[[
	Keeps the light of the sky out of a finished building. Such a building is one thin
	skin, and Roblox lights its rooms as if they stood under the open sky. Only blocks
	that it draws keep that light out. So plain ones lie inside the walls and over the
	ceiling, where nobody sees them.
]]
local Module = {}

local function add(model: Model, size: Vector3, place: CFrame)
	local block = Shapes.box(model, "LightShell", size, place, COLOUR)
	block.CanCollide = false
	block.CanTouch = false
	block.CanQuery = false
end

--[[
	Fills a piece of a wall. size and place are those of the piece. It must not reach
	into a window or a doorway.
]]
function Module.addWall(model: Model, size: Vector3, place: CFrame)
	add(model, size - 2 * SLACK * Vector3.one, place)
end

--[[
	Covers the ceiling of a building with its zero point on the ground at place. size is
	the outside of its walls, and ceiling is how high the lower side of its ceiling is.
]]
function Module.addCeiling(model: Model, size: Vector3, place: CFrame, ceiling: number)
	add(
		model,
		-- Less deep than the room, because the roof comes down to the ceiling at the eaves.
		Vector3.new(size.X - 1, THICKNESS, size.Z - 2),
		place * CFrame.new(0, ceiling + SLACK + THICKNESS / 2, 0)
	)
end

return Module
