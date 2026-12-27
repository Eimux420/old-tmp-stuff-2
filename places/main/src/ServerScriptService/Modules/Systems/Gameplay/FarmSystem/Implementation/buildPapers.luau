--!strict

const FarmLayout = require("./FarmLayout")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const writeByHand = require("./writeByHand")

const THICK = 0.1
const PAPER = Color3.fromRGB(240, 232, 208)

type Paper = { At: CFrame, Size: Vector2, Words: string }

-- What Halvor left on the walls of his old house. These papers hang there for good and
-- belong to no goal, so they are not in the story's NoteCatalog.
const PAPERS: { Paper } = {
	{
		At = FarmLayout.HousePapers.Crew,
		Size = Vector2.new(2.8, 2.6),
		Words = "Four beds. In 1979 my whole race crew slept here. The Kettu needs a crew again.\nHalvor",
	},
	{
		At = FarmLayout.HousePapers.Owner,
		Size = Vector2.new(2.2, 1.4),
		Words = "The quiet room is yours.\nHalvor",
	},
}

--[[
	Hangs Halvor's papers in a house. floor is the middle of its floor.
]]
local function buildPapers(house: Model, floor: CFrame)
	for _, paper in PAPERS do
		local part = Shapes.box(
			house,
			"HousePaper",
			Vector3.new(paper.Size.X, paper.Size.Y, THICK),
			floor * paper.At * CFrame.new(0, 0, -THICK / 2),
			PAPER
		)
		part.CanCollide = false
		part.CanQuery = false
		writeByHand(part, paper.Words)
	end
end

return buildPapers
