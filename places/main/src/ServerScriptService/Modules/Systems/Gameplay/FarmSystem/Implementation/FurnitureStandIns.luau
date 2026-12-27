--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const writeByHand = require("./writeByHand")

const Material = Enum.Material
const rgb = Color3.fromRGB
const v = Vector3.new

-- The colours of the four beds, for whatever comes in fours
const RED, BLUE, GREEN, YELLOW =
	rgb(142, 52, 44), rgb(52, 84, 124), rgb(86, 110, 70), rgb(176, 132, 62)
-- The panels on the walls of the finished house
const SAGE, PALE_SAGE = rgb(104, 126, 107), rgb(134, 154, 134)
const OAK, DARK_OAK, PINE = rgb(142, 100, 62), rgb(92, 62, 40), rgb(176, 134, 88)
const PAINT, PALE_PAINT = rgb(88, 112, 128), rgb(112, 136, 150)
const CORD, PALE_CORD = rgb(118, 80, 54), rgb(142, 100, 68)
const CREAM, WHITE, PAPER = rgb(230, 220, 194), rgb(240, 238, 230), rgb(226, 212, 176)
const IRON, STEEL, BRASS = rgb(52, 54, 58), rgb(176, 180, 184), rgb(188, 150, 78)
const SKY, ORANGE = rgb(150, 178, 196), rgb(196, 98, 44)

type Box = {
	Size: Vector3,
	-- Its middle, from the zero point of the piece
	At: Vector3,
	Colour: Color3,
	Material: Enum.Material,
	Words: string?,
	Ink: Color3?,
}

local function box(size: Vector3, at: Vector3, colour: Color3, material: Enum.Material?): Box
	return { Size = size, At = at, Colour = colour, Material = material or Material.Wood }
end

local function words(size: Vector3, at: Vector3, colour: Color3, text: string, ink: Color3?): Box
	return {
		Size = size,
		At = at,
		Colour = colour,
		Material = Material.SmoothPlastic,
		Words = text,
		Ink = ink,
	}
end

-- The front of a piece looks to -Z. What stands has its zero point in the middle of its
-- foot, and what hangs in the middle of its back.
const LOOKS: { [string]: { Box } } = {
	kitchen_bench = {
		box(v(7.9, 2.4, 1.7), v(0, 1.2, 0.15), SAGE),
		box(v(1.75, 1.9, 0.08), v(-2.88, 1.25, -0.72), PALE_SAGE),
		box(v(1.75, 1.9, 0.08), v(-0.96, 1.25, -0.72), PALE_SAGE),
		box(v(1.75, 1.9, 0.08), v(0.96, 1.25, -0.72), PALE_SAGE),
		box(v(1.75, 1.9, 0.08), v(2.88, 1.25, -0.72), PALE_SAGE),
		box(v(8, 0.25, 2), v(0, 2.5, 0), PINE),
		box(v(2.2, 0.06, 1.3), v(0, 2.64, -0.1), WHITE, Material.SmoothPlastic),
	},
	fridge = {
		box(v(2.4, 5.4, 2), v(0, 2.7, 0.15), CREAM, Material.SmoothPlastic),
		box(v(2.3, 3.5, 0.2), v(0, 1.95, -0.95), WHITE, Material.SmoothPlastic),
		box(v(2.3, 1.4, 0.2), v(0, 4.6, -0.95), WHITE, Material.SmoothPlastic),
		box(v(0.12, 0.9, 0.1), v(-0.9, 3.1, -1.1), STEEL, Material.Metal),
		box(v(0.12, 0.6, 0.1), v(-0.9, 4.4, -1.1), STEEL, Material.Metal),
	},
	dresser = {
		box(v(4.2, 2.7, 1.4), v(0, 1.35, 0.05), SAGE),
		box(v(1.9, 2.1, 0.08), v(-1, 1.35, -0.69), PALE_SAGE),
		box(v(1.9, 2.1, 0.08), v(1, 1.35, -0.69), PALE_SAGE),
		box(v(4.2, 3.7, 0.1), v(0, 4.55, 0.7), PALE_SAGE),
		box(v(0.15, 3.7, 0.9), v(-2.02, 4.55, 0.2), SAGE),
		box(v(0.15, 3.7, 0.9), v(2.02, 4.55, 0.2), SAGE),
		box(v(4.2, 0.2, 1), v(0, 6.5, 0.2), SAGE),
		box(v(3.9, 0.12, 0.9), v(0, 3.95, 0.2), PINE),
		box(v(3.9, 0.12, 0.9), v(0, 5.2, 0.2), PINE),
		-- Four mugs and three plates
		box(v(0.4, 0.45, 0.4), v(-1.35, 4.24, 0.1), RED, Material.SmoothPlastic),
		box(v(0.4, 0.45, 0.4), v(-0.45, 4.24, 0.1), BLUE, Material.SmoothPlastic),
		box(v(0.4, 0.45, 0.4), v(0.45, 4.24, 0.1), GREEN, Material.SmoothPlastic),
		box(v(0.4, 0.45, 0.4), v(1.35, 4.24, 0.1), YELLOW, Material.SmoothPlastic),
		box(v(0.9, 0.9, 0.1), v(-1.2, 5.71, 0.5), WHITE, Material.SmoothPlastic),
		box(v(0.9, 0.9, 0.1), v(0, 5.71, 0.5), WHITE, Material.SmoothPlastic),
		box(v(0.9, 0.9, 0.1), v(1.2, 5.71, 0.5), WHITE, Material.SmoothPlastic),
	},
	kitchen_shelf = {
		box(v(3.6, 0.15, 0.8), v(0, 0.2, -0.4), OAK),
		box(v(3.6, 0.2, 0.08), v(0, -0.2, -0.04), DARK_OAK),
		box(v(0.45, 0.6, 0.45), v(-1.2, 0.57, -0.4), CREAM, Material.SmoothPlastic),
		box(v(0.45, 0.6, 0.45), v(-0.6, 0.57, -0.4), RED, Material.SmoothPlastic),
		box(v(0.45, 0.6, 0.45), v(0.1, 0.57, -0.4), SAGE, Material.SmoothPlastic),
		box(v(0.8, 0.8, 0.14), v(-0.9, -0.6, -0.15), IRON, Material.Metal),
		box(v(0.7, 0.7, 0.14), v(0.5, -0.65, -0.15), IRON, Material.Metal),
	},
	boots = {
		box(v(5, 0.1, 1.1), v(0, 0.05, 0), DARK_OAK),
		box(v(0.36, 0.9, 0.85), v(-2.02, 0.55, 0), RED, Material.Fabric),
		box(v(0.36, 0.9, 0.85), v(-1.58, 0.55, 0), RED, Material.Fabric),
		box(v(0.36, 0.9, 0.85), v(-0.82, 0.55, 0), BLUE, Material.Fabric),
		box(v(0.36, 0.9, 0.85), v(-0.38, 0.55, 0), BLUE, Material.Fabric),
		box(v(0.36, 0.9, 0.85), v(0.38, 0.55, 0), GREEN, Material.Fabric),
		box(v(0.36, 0.9, 0.85), v(0.82, 0.55, 0), GREEN, Material.Fabric),
		box(v(0.36, 0.9, 0.85), v(1.58, 0.55, 0), YELLOW, Material.Fabric),
		box(v(0.36, 0.9, 0.85), v(2.02, 0.55, 0), YELLOW, Material.Fabric),
	},
	house_phone = {
		box(v(0.9, 1.2, 0.3), v(0, -0.2, -0.15), IRON, Material.SmoothPlastic),
		box(v(0.6, 0.6, 0.06), v(0, -0.3, -0.33), CREAM, Material.SmoothPlastic),
		box(v(1, 0.3, 0.3), v(0, 0.6, -0.4), IRON, Material.SmoothPlastic),
	},
	calendar_1995 = {
		box(v(1.4, 2, 0.06), v(0, 0, -0.03), WHITE, Material.SmoothPlastic),
		box(v(1.2, 0.9, 0.03), v(0, 0.45, -0.075), SKY, Material.SmoothPlastic),
		words(v(1.2, 0.8, 0.03), v(0, -0.5, -0.075), WHITE, "1995"),
	},
	sofa = {
		box(v(6.4, 1.1, 2.8), v(0, 0.55, 0), CORD, Material.Fabric),
		box(v(6.4, 1.9, 0.8), v(0, 2.05, 1), CORD, Material.Fabric),
		box(v(0.8, 1, 2), v(-2.8, 1.6, -0.4), CORD, Material.Fabric),
		box(v(0.8, 1, 2), v(2.8, 1.6, -0.4), CORD, Material.Fabric),
		box(v(2.35, 0.4, 1.9), v(-1.2, 1.3, -0.4), PALE_CORD, Material.Fabric),
		box(v(2.35, 0.4, 1.9), v(1.2, 1.3, -0.4), PALE_CORD, Material.Fabric),
		box(v(1, 0.9, 0.4), v(-1.85, 1.95, 0.4), YELLOW, Material.Fabric),
		-- A blanket over one arm
		box(v(0.86, 0.08, 1.7), v(2.76, 2.14, -0.4), RED, Material.Fabric),
	},
	photo_crew = {
		box(v(3, 2.2, 0.08), v(0, 0, -0.04), DARK_OAK),
		words(v(2.6, 1.8, 0.04), v(0, 0, -0.1), PAPER, "My crew and the Kettu.\nIce Cup, 1979"),
	},
	photo_kettu = {
		box(v(2.4, 1.8, 0.08), v(0, 0, -0.04), DARK_OAK),
		words(v(2, 1.4, 0.04), v(0, 0, -0.1), PAPER, "The Kettu, winter 1979"),
	},
	ice_cup_pennant = {
		words(v(2.8, 1.5, 0.1), v(0, 0, -0.05), RED, "ICE CUP\nFROSTVIK 1979", CREAM),
	},
	-- One shelf stays empty: Halvor still has the cup of 1979.
	bookshelf = {
		box(v(0.2, 5.6, 1.2), v(-2.1, 2.8, 0), OAK),
		box(v(0.2, 5.6, 1.2), v(2.1, 2.8, 0), OAK),
		box(v(4, 5.4, 0.1), v(0, 2.8, 0.55), DARK_OAK),
		box(v(4, 0.2, 1.1), v(0, 0.2, 0), OAK),
		box(v(4, 0.2, 1.1), v(0, 2, 0), OAK),
		box(v(4, 0.2, 1.1), v(0, 3.8, 0), OAK),
		box(v(4, 0.2, 1.1), v(0, 5.5, 0), OAK),
		box(v(1.6, 1.1, 0.8), v(-1.1, 0.85, 0.1), RED, Material.SmoothPlastic),
		box(v(1.1, 1.3, 0.8), v(0.35, 0.95, 0.1), BLUE, Material.SmoothPlastic),
		box(v(0.7, 1, 0.8), v(1.35, 0.8, 0.1), YELLOW, Material.SmoothPlastic),
		box(v(1.1, 1.1, 0.8), v(-1.35, 4.45, 0.1), GREEN, Material.SmoothPlastic),
		box(v(1, 1.2, 0.8), v(-0.25, 4.5, 0.1), CREAM, Material.SmoothPlastic),
		-- A small Kettu
		box(v(1.1, 0.25, 0.5), v(1.2, 4.1, -0.1), ORANGE, Material.SmoothPlastic),
		box(v(0.55, 0.22, 0.45), v(1.2, 4.33, -0.1), ORANGE, Material.SmoothPlastic),
	},
	sideboard = {
		box(v(4.6, 0.3, 1.2), v(0, 0.15, 0.1), DARK_OAK),
		box(v(4.8, 2.2, 1.4), v(0, 1.4, 0.05), OAK),
		box(v(1.45, 0.7, 0.08), v(-1.55, 1.95, -0.69), PINE),
		box(v(1.45, 0.7, 0.08), v(0, 1.95, -0.69), PINE),
		box(v(1.45, 0.7, 0.08), v(1.55, 1.95, -0.69), PINE),
		box(v(5, 0.2, 1.5), v(0, 2.6, 0), DARK_OAK),
	},
	house_radio = {
		box(v(1.7, 1.2, 0.7), v(0, 0.6, 0.05), DARK_OAK),
		box(v(0.9, 0.8, 0.06), v(0.3, 0.62, -0.32), CREAM, Material.Fabric),
		box(v(0.45, 0.35, 0.06), v(-0.5, 0.8, -0.32), YELLOW, Material.SmoothPlastic),
		box(v(0.16, 0.16, 0.1), v(-0.62, 0.35, -0.34), BRASS, Material.Metal),
		box(v(0.16, 0.16, 0.1), v(-0.36, 0.35, -0.34), BRASS, Material.Metal),
	},
	bedside = {
		box(v(1.3, 1.55, 1.2), v(0, 0.78, 0.05), OAK),
		box(v(1.1, 0.5, 0.08), v(0, 1.15, -0.59), PINE),
		box(v(1.4, 0.15, 1.3), v(0, 1.62, 0), DARK_OAK),
	},
	wardrobe = {
		box(v(3.8, 6.6, 1.5), v(0, 3.3, 0.05), PAINT),
		box(v(1.7, 5.8, 0.08), v(-0.92, 3.4, -0.74), PALE_PAINT),
		box(v(1.7, 5.8, 0.08), v(0.92, 3.4, -0.74), PALE_PAINT),
		box(v(0.14, 0.5, 0.06), v(-0.22, 3.3, -0.77), BRASS, Material.Metal),
		box(v(0.14, 0.5, 0.06), v(0.22, 3.3, -0.77), BRASS, Material.Metal),
	},
	writing_desk = {
		box(v(4.4, 0.2, 1.8), v(0, 2.6, 0.7), PINE),
		box(v(1.2, 2.5, 1.6), v(1.5, 1.25, 0.75), OAK),
		box(v(0.2, 2.5, 1.6), v(-2, 1.25, 0.75), OAK),
		box(v(0.9, 0.04, 0.7), v(-0.4, 2.72, 0.6), WHITE, Material.SmoothPlastic),
		-- Its chair
		box(v(1.5, 0.2, 1.4), v(-0.4, 1.6, -0.75), OAK),
		box(v(1.5, 1.7, 0.15), v(-0.4, 2.55, -1.5), OAK),
		box(v(0.15, 1.5, 1.4), v(-1.05, 0.75, -0.75), OAK),
		box(v(0.15, 1.5, 1.4), v(0.25, 0.75, -0.75), OAK),
	},
	small_rug = {
		box(v(0.7, 0.06, 3.4), v(-2.45, 0.03, 0), RED, Material.Fabric),
		box(v(1.1, 0.06, 3.4), v(-1.55, 0.03, 0), CREAM, Material.Fabric),
		box(v(2, 0.06, 3.4), v(0, 0.03, 0), BLUE, Material.Fabric),
		box(v(1.1, 0.06, 3.4), v(1.55, 0.03, 0), CREAM, Material.Fabric),
		box(v(0.7, 0.06, 3.4), v(2.45, 0.03, 0), RED, Material.Fabric),
	},
}

-- Finished models that take the place of another one until it is there. Two tables of
-- Mirja's café side by side have four chairs, as the kitchen table will have.
const BORROWED: { [string]: { Name: string, At: { CFrame } } } = {
	kitchen_table = {
		Name = "cafe_table",
		At = { CFrame.new(0, 0, -1.6), CFrame.new(0, 0, 1.6) },
	},
}

--[[
	What the furniture of a house looks like until its finished models are in the game. A
	piece whose model is there needs none of this, so the file can go once all of them are.
]]
local Module = {}

local function borrow(block: BasePart, name: string, at: CFrame): boolean
	local other = BORROWED[name]
	if other == nil then
		return false
	end
	for _, place in other.At do
		if Finished.put({ Name = other.Name, At = at * place, Parent = block }) == nil then
			return false
		end
	end
	return true
end

local function show(block: BasePart, name: string, at: CFrame): boolean
	local look = LOOKS[name]
	if look == nil then
		return false
	end
	for _, info in look do
		local part = Shapes.box(
			block,
			"Look",
			info.Size,
			at * CFrame.new(info.At),
			info.Colour,
			info.Material
		)
		part.CanCollide = false
		part.CanQuery = false
		part.CastShadow = false
		if info.Words then
			writeByHand(part, info.Words, info.Ink)
		end
	end
	return true
end

--[[
	Shows the piece name in the place of its plain block, which stays there unseen. at is
	the piece's zero point. A piece without a stand-in shows its block.
]]
function Module.dress(block: BasePart, name: string, at: CFrame)
	if borrow(block, name, at) or show(block, name, at) then
		block.Transparency = 1
		block.CastShadow = false
	end
end

return Module
