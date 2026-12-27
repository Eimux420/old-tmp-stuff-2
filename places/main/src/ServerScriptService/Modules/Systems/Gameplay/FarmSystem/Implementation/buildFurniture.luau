--!strict

const FarmLayout = require("./FarmLayout")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const FurnitureStandIns = require("./FurnitureStandIns")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

const WOOD = Color3.fromRGB(148, 108, 70)

local function buildBlock(house: Model, at: CFrame, piece: FarmLayout.Furniture): Part
	local size = piece.Size
	local middle = if piece.IsHanging
		then Vector3.new(0, 0, -size.Z / 2)
		else Vector3.new(0, size.Y / 2, 0)
	local block =
		Shapes.box(house, piece.Model, size, at * CFrame.new(middle), WOOD, Enum.Material.Wood)
	block.CanCollide = piece.IsSolid == true
	block.CanQuery = block.CanCollide
	return block
end

--[[
	Furnishes a house. floor is the middle of its floor.

	Players bump into the plain block of a solid piece, with its finished model and
	without it. So nothing about walking changes when a model comes. Until then a
	stand-in shows what it will be.
]]
local function buildFurniture(house: Model, floor: CFrame)
	for _, piece in FarmLayout.Furniture do
		local at = floor * piece.At
		local isFinished = Models:Has(piece.Model)
		local blocks: { Instance } = {}
		if piece.IsSolid or not isFinished then
			table.insert(blocks, buildBlock(house, at, piece))
		end
		if isFinished then
			Finished.put({ Name = piece.Model, At = at, Parent = house, Blocks = blocks })
		else
			FurnitureStandIns.dress(blocks[1] :: Part, piece.Model, at)
		end
	end
end

return buildFurniture
