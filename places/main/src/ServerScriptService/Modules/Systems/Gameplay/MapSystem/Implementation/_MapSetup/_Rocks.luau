--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const LandShape = require("../../SystemPackage/LandShape") :: any
const Shapes = require("../../SystemPackage/Shapes")

-- The name of the model, the place, the turn around up in degrees, and the size
type Row = { any }

-- How far trees stay away, for a rock in the size of its model
const FREE = { rock_face_1 = 13, rock_face_2 = 22 }
const FREE_OF_BOULDER = 7

const rocks: { Row } = LandShape.rocks
const hills: { Row } = LandShape.hills

--[[
	The boulders and rock faces between the trees, and the far hills around the
	whole map. Their places come with the shape of the land. There are none while
	the finished models are not in the game.
]]
local Module = {}

local function placeOf(row: Row): CFrame
	return CFrame.new(row[2], row[3], row[4]) * CFrame.Angles(0, math.rad(row[5]), 0)
end

-- Puts every row's model up, and hands its parts on.
local function putAll(
	rows: { Row },
	parent: Instance,
	scaleOf: (size: number) -> Vector3,
	finish: (part: BasePart) -> ()
)
	const copiers: { [string]: Finished.Copy? } = {}
	for _, row in rows do
		const name = row[1]
		copiers[name] = copiers[name] or Finished.copier(name)
		const copy = copiers[name]
		if copy then
			for _, part in copy(parent, placeOf(row), scaleOf(row[6])) do
				finish(part)
			end
		end
	end
end

--[[
	Whether a rock is so close that no tree may stand there.
]]
function Module.covers(place: Vector2): boolean
	for _, row in rocks do
		const free = (FREE[row[1]] or FREE_OF_BOULDER) * row[6]
		if (Vector2.new(row[2], row[4]) - place).Magnitude < free then
			return true
		end
	end
	return false
end

function Module.build(parent: Instance)
	putAll(rocks, Shapes.folder(parent, "Rocks"), function(size)
		return size * Vector3.one
	end, function(part)
		const isRock = part.Name == "Rock"
		part.CanCollide = isRock
		part.CanQuery = isRock
		part.CastShadow = isRock
	end)

	-- They stand far outside the land, where Roblox would take them away.
	const far = Instance.new("Model")
	far.Name = "FarHills"
	far.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	putAll(hills, far, function(size)
		return Vector3.new(1, size, 1)
	end, function(part)
		part.CastShadow = false
	end)
	far.Parent = parent
end

return Module
