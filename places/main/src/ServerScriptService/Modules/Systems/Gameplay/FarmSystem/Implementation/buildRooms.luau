--!strict

const FarmLayout = require("./FarmLayout")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const wallPieces =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/wallPieces")

const Material = Enum.Material
const rgb = Color3.fromRGB

const WHITE = rgb(238, 236, 228)
const LINING = rgb(222, 210, 184)

const WALL = 0.4
const FRAME = 0.4
-- How far the frame of a doorway stands out of the wall, on each side
const RELIEF = 0.1
-- The wall ends this far behind the edge of a frame, or the two would flicker into
-- each other.
const BEHIND = 0.05

-- The walls of the finished house are covered with strips out of one picture, and each
-- repeats along the wall (assets/models/scripts/hall.py). These two are the ones in its
-- room: the panels with the wallpaper that begins over them, and the wallpaper up to
-- the ceiling.
const PICTURE = "rbxassetid://112361406144929"
const PICTURE_PIXELS = 1024
const STRIP_LENGTH, STRIP_HEIGHT = 20, 5
const STRIPS: { Strip } = { { Top = 204, Pixels = 192 }, { Top = 404, Pixels = 182 } }

type Strip = {
	-- Its first pixel from above, and how many it has
	Top: number,
	Pixels: number,
}

export type Size = {
	-- How high the floor and the ceiling are over the ground
	Floor: number,
	Ceiling: number,
	-- The width of a doorway, and how high it ends over the ground
	Doorway: Vector2,
}

-- A wall's own frame has its zero point in the middle of its foot, on the floor.
type Wall = { At: CFrame, Length: number }

--[[
	Hangs a strip on one side of a piece of wall. top is how high the piece ends over the
	floor. Next to it the pattern goes on where it ends here.
]]
local function paper(wall: Wall, piece: Part, face: Enum.NormalId, across: number, top: number)
	local number = math.ceil(top / STRIP_HEIGHT)
	local strip = STRIPS[number]
	-- Whoever looks at the front has the wall's +X on their left.
	local side = if face == Enum.NormalId.Front then -1 else 1
	local studsPerPixel = STRIP_HEIGHT / strip.Pixels
	local texture = Instance.new("Texture")
	texture.Name = "Wallpaper"
	texture.Face = face
	texture.Texture = PICTURE
	texture.StudsPerTileU = STRIP_LENGTH
	texture.StudsPerTileV = PICTURE_PIXELS * studsPerPixel
	texture.OffsetStudsU = (side * across - piece.Size.X / 2 + wall.Length / 2) % STRIP_LENGTH
	texture.OffsetStudsV = strip.Top * studsPerPixel + number * STRIP_HEIGHT - top
	texture.Parent = piece
end

-- One rectangle of the wall, from one height to another. It shows only one strip.
local function buildPiece(model: Model, wall: Wall, across: number, width: number, rows: Vector2)
	local piece = Shapes.box(
		model,
		"InnerWall",
		Vector3.new(width, rows.Y - rows.X, WALL),
		wall.At * CFrame.new(across, (rows.X + rows.Y) / 2, 0),
		LINING,
		Material.WoodPlanks
	)
	if Models:Has("house") then
		piece.Material = Material.SmoothPlastic
		paper(wall, piece, Enum.NormalId.Front, across, rows.Y)
		paper(wall, piece, Enum.NormalId.Back, across, rows.Y)
	end
end

-- The white boards around a doorway
local function buildFrame(model: Model, foot: CFrame, doorway: Vector2)
	local depth = WALL + 2 * RELIEF
	-- The trims of the finished house are painted smooth.
	local material = if Models:Has("house") then Material.SmoothPlastic else Material.Wood
	for _, side in { -1, 1 } do
		Shapes.box(
			model,
			"InnerFrame",
			Vector3.new(FRAME, doorway.Y, depth),
			foot * CFrame.new(side * (doorway.X + FRAME) / 2, doorway.Y / 2, 0),
			WHITE,
			material
		)
	end
	Shapes.box(
		model,
		"InnerFrame",
		Vector3.new(doorway.X + 2 * FRAME, FRAME, depth),
		foot * CFrame.new(0, doorway.Y + FRAME / 2, 0),
		WHITE,
		material
	)
end

--[[
	Builds the walls between the rooms of a house, with open doorways. They are solid and
	never see-through, because Roblox's camera behind a player stops only at such a wall.
]]
local function buildRooms(model: Model, place: CFrame, size: Size)
	local height = size.Ceiling - size.Floor
	local doorway = size.Doorway - Vector2.new(0, size.Floor)
	for _, info in FarmLayout.InnerWalls do
		local wall: Wall = {
			At = place * info.Middle * CFrame.new(0, size.Floor, 0),
			Length = info.Length,
		}
		local cuts: { wallPieces.Opening } = {}
		for _, at in info.Doorways do
			table.insert(cuts, {
				At = at,
				Width = doorway.X + 2 * BEHIND,
				Bottom = 0,
				Top = doorway.Y + BEHIND,
			})
			buildFrame(model, wall.At * CFrame.new(at, 0, 0), doorway)
		end
		for _, piece in wallPieces(wall.Length, height, cuts) do
			local bottom = piece.Middle.Y - piece.Size.Y / 2
			local top = piece.Middle.Y + piece.Size.Y / 2
			for number in STRIPS do
				local from = math.max(bottom, (number - 1) * STRIP_HEIGHT)
				local to = math.min(top, number * STRIP_HEIGHT)
				if from < to then
					buildPiece(model, wall, piece.Middle.X, piece.Size.X, Vector2.new(from, to))
				end
			end
		end
	end
end

return buildRooms
