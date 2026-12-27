--!strict

const Shapes = require("./Shapes")

const COLOUR = Color3.fromRGB(40, 36, 34)
-- How far over the ceiling it lies, so that nobody sees it
const GAP = 0.1
const THICKNESS = 0.6

--[[
	Keeps the light of the sky out of a finished building. Such a building is one thin
	skin, and Roblox lights its rooms as if they stood under the open sky. Only a block
	that it draws keeps that light out. So a plain one lies between the ceiling and the
	roof, where nobody sees it. The walls need none: on phones, blocks in them make the
	corners of the room dark.

	The building stands on the ground at place. size is the outside of its walls, and
	ceiling is how high the lower side of its ceiling is.
]]
local function addLightLid(model: Model, size: Vector3, place: CFrame, ceiling: number)
	local lid = Shapes.box(
		model,
		"LightLid",
		-- Less deep than the room, because the roof comes down to the ceiling at the eaves.
		Vector3.new(size.X - 1, THICKNESS, size.Z - 2),
		place * CFrame.new(0, ceiling + GAP + THICKNESS / 2, 0),
		COLOUR
	)
	lid.CanCollide = false
	lid.CanTouch = false
	lid.CanQuery = false
end

return addLightLid
