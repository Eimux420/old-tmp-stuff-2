--!strict
--!native
--!optimize 2

const SeasonTestMap = require("../SeasonTestMap")
const TerrainWriter = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/TerrainWriter"
)

local Module = {}

--[[
	Writes the plan into the terrain, a piece at a time. Between two pieces it
	calls rest, so the server can go on with the game.
]]
function Module.build(plan: SeasonTestMap.Plan, rest: () -> ())
	local side, chunk = plan.Side, TerrainWriter.Chunk
	local reach = SeasonTestMap.Half + SeasonTestMap.Ridge
	for firstColumn = 0, side - 1, chunk do
		for firstRow = 0, side - 1, chunk do
			local corner = SeasonTestMap.toWorld(
				TerrainWriter.Voxel * Vector2.new(firstColumn, firstRow) - reach * Vector2.one,
				0
			)
			TerrainWriter.write(
				Vector2.new(corner.X, corner.Z),
				math.min(chunk, side - firstColumn),
				math.min(chunk, side - firstRow),
				SeasonTestMap.Water,
				function(column, row)
					local cell = (firstRow + row) * side + firstColumn + column
					return buffer.readf32(plan.Heights, 4 * cell), buffer.readu8(plan.Slots, cell)
				end
			)
			rest()
		end
	end
	TerrainWriter.styleWater()
end

return Module
