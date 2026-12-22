-- THIS CRASHES STUDIO (0.751) within about 4 seconds. Only for a report to
-- Roblox, and only in a new, unsaved Baseplate of your own, in Edit.
--
-- It gives 12 empty terrain slots another base material and paints a lot of new
-- ground with them right after.
local T = workspace.Terrain
local M = Enum.Material
local ORIGIN = Vector3.new(3000, 0, 0)
local n = 16
local function newCells(value)
	local cells = table.create(n)
	for i = 1, n do
		cells[i] = {}
		for j = 1, 8 do
			cells[i][j] = table.create(n, value)
		end
	end
	return cells
end
local full, dry = newCells(1), newCells(0)
local names = {
	"Snow",
	"Grass",
	"LeafyGrass",
	"Ground",
	"Mud",
	"Asphalt",
	"Sand",
	"Salt",
	"Limestone",
	"Pavement",
	"Glacier",
	"Sandstone",
}
for i, name in names do
	T:SetMaterialSlot(22 + i, M[name], "", Color3.fromRGB(238, 243, 250))
end
task.wait(0.5)
for x = 0, 7 do
	for z = 0, 11 do
		T:WriteVoxelChannels(
			Region3.new(
				ORIGIN + Vector3.new(x * 64, -32, z * 64),
				ORIGIN + Vector3.new(x * 64 + 64, 0, z * 64 + 64)
			),
			4,
			{ SolidMaterialIndex = newCells(23 + z), SolidOccupancy = full, LiquidOccupancy = dry }
		)
	end
	task.wait()
end
T.Decoration = true
workspace.CurrentCamera.CFrame =
	CFrame.lookAt(ORIGIN + Vector3.new(-60, 160, 384), ORIGIN + Vector3.new(400, 0, 384))
return names
