--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Ground = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Ground"
)
const GroundCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/GroundCatalog"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")

const STEEPEST = 0.08

local function groundAt(place: Vector2): string?
	local _, slot = Ground.read(place)
	local ground = GroundCatalog.getBySlot(slot)
	return if ground then ground.Id else nil
end

describe("the ground of the map", function()
	it("keeps every road gentle, dry and in its own ground", function()
		for _, road in MapCatalog.Roads do
			local last = Ground.getHeight(road.Points[1])
			for along = 10, Roads.getLength(road.Id) - 10, 10 do
				local spot = Roads.at(road.Id, along)
				local height = Ground.getHeight(spot.Place)

				expect(height).toBeGreaterThan(MapCatalog.Water + 1.5)
				expect(math.abs(height - last) / 10).toBeLessThan(STEEPEST)
				last = height
				if along > 30 and along < Roads.getLength(road.Id) - 30 then
					local found = Roads.find(spot.Place)
					expect(groundAt(spot.Place)).toBe(found and found.Piece.Ground)
				end
			end
		end
	end)

	it("lies flat in each plot, with a cleared yard", function()
		for _, plot in MapCatalog.Plots do
			for east = -1, 1 do
				for south = -1, 1 do
					local corner = plot.Middle + 0.49 * plot.Size * Vector2.new(east, south)
					expect(math.abs(Ground.getHeight(corner) - plot.Height)).toBeLessThan(0.3)
				end
			end
			expect(groundAt(plot.Middle + Vector2.new(0, 40))).toBe("Lane")
		end
	end)

	it("covers the edge of the ice with the beach", function()
		local lake = MapCatalog.Lake
		for degrees = 150, 260, 2 do
			local way = Vector2.new(math.cos(math.rad(degrees)), math.sin(math.rad(degrees)))
			for part = 0.9, 1.1, 0.01 do
				local place = lake.Middle + part * way * lake.Radius
				if Ground.getInland(place) >= 0 then
					expect(Ground.getHeight(place)).toBeGreaterThan(MapCatalog.Ice)
				end
			end
		end
	end)
end)
