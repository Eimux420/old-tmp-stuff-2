--!strict

const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const wallPieces = require("./wallPieces")

const Material = Enum.Material
const rgb = Color3.fromRGB

const WHITE = rgb(238, 236, 228)
const SNOW = rgb(240, 245, 251)
const STONE = rgb(122, 120, 116)
const ROOF = rgb(70, 66, 68)
const PANE = rgb(214, 226, 232)

const WALL = 0.8
const LINING = 0.05
const FLOOR = 0.2
const FOUNDATION = 3
const ROOF_THICKNESS = 0.6
const SNOW_THICKNESS = 1.1
const OVERHANG = 1.4
const FRAME = 0.4
-- How far inside a wall its light shell stays, so that nobody sees it
const SHELL_SLACK = 0.1
const SHELL_COLOUR = rgb(40, 36, 34)

export type Side = "Front" | "Back" | "Left" | "Right"
export type Kind = "Door" | "Window"

export type Opening = {
	Side: Side,
	Kind: Kind,
	-- Counted from the middle of the wall, to the right for somebody who looks
	-- at it from outside
	At: number,
	Width: number,
	Bottom: number,
	Top: number,
}

export type Hall = {
	-- Width, height of the walls, depth
	Size: Vector3,
	-- How much higher the ridge is than the walls
	Rise: number,
	Colour: Color3,
	Floor: Color3,
	-- The walls inside, or nil for bare planks
	Inside: Color3?,
	Openings: { Opening },
	-- The light of its lamps at night on what they don't shine at, or nil for none
	Light: Color3?,
	-- The name of the finished model that hides all this, such as "house". The snow
	-- on its roof is "house_snow".
	Finished: string?,
}

type Wall = { Side: Side, Turn: number }

const WALLS: { Wall } = {
	{ Side = "Front", Turn = 0 },
	{ Side = "Left", Turn = math.pi / 2 },
	{ Side = "Back", Turn = math.pi },
	{ Side = "Right", Turn = -math.pi / 2 },
}

-- One slab for each side of a roof, lift studs above its slope.
local function coverRoof(
	parent: Instance,
	name: string,
	hall: Hall,
	place: CFrame,
	lift: number,
	thickness: number,
	colour: Color3,
	material: Enum.Material
)
	local size = hall.Size
	local tilt = math.atan2(hall.Rise, size.Z / 2)
	local length = size.Z / 2 / math.cos(tilt) + OVERHANG
	for side = 0, 1 do
		Shapes.box(
			parent,
			name,
			Vector3.new(size.X + 2 * OVERHANG, thickness, length),
			place
				* CFrame.Angles(0, side * math.pi, 0)
				* CFrame.new(0, size.Y + hall.Rise / 2, -size.Z / 4)
				* CFrame.Angles(-tilt, 0, 0)
				* CFrame.new(0, lift + thickness / 2, -OVERHANG / 2),
			colour,
			material
		)
	end
end

-- The white boards around an opening. A door has none at its foot.
local function buildFrame(model: Model, wall: CFrame, opening: Opening)
	local middle = wall * CFrame.new(-opening.At, (opening.Bottom + opening.Top) / 2, 0)
	local height = opening.Top - opening.Bottom
	local depth = WALL + 0.2
	for _, side in { -1, 1 } do
		Shapes.box(
			model,
			"Frame",
			Vector3.new(FRAME, height, depth),
			middle * CFrame.new(side * (opening.Width + FRAME) / 2, 0, 0),
			WHITE,
			Material.Wood
		)
	end
	local across: { number } = if opening.Kind == "Window" then { -1, 1 } else { 1 }
	for _, up in across do
		Shapes.box(
			model,
			"Frame",
			Vector3.new(opening.Width + 2 * FRAME, FRAME, depth),
			middle * CFrame.new(0, up * (height + FRAME) / 2, 0),
			WHITE,
			Material.Wood
		)
	end
	if opening.Kind == "Window" then
		local size = Vector3.new(opening.Width, height, 0.1)
		local pane = Shapes.box(model, "Pane", size, middle, PANE, Material.Glass)
		pane.Transparency = 0.6
		pane.CastShadow = false
		Shapes.box(model, "Bar", Vector3.new(0.2, height, 0.2), middle, WHITE, Material.Wood)
	end
end

local function buildWall(model: Model, hall: Hall, place: CFrame, which: Wall)
	local size, side = hall.Size, which.Side
	local isLong = side == "Front" or side == "Back"
	local length = if isLong then size.X else size.Z - 2 * WALL
	local away = if isLong then size.Z / 2 else size.X / 2
	local wall = place * CFrame.Angles(0, which.Turn, 0) * CFrame.new(0, 0, -away + WALL / 2)
	local cuts: { wallPieces.Opening } = {}
	for _, opening in hall.Openings do
		if opening.Side == side then
			-- From outside, a wall's right end is at its -X.
			table.insert(cuts, {
				At = -opening.At,
				Width = opening.Width,
				Bottom = opening.Bottom,
				Top = opening.Top,
			})
			buildFrame(model, wall, opening)
		end
	end
	for _, piece in wallPieces(length, size.Y, cuts) do
		Shapes.box(
			model,
			"Wall",
			Vector3.new(piece.Size.X, piece.Size.Y, WALL),
			wall * CFrame.new(piece.Middle.X, piece.Middle.Y, 0),
			hall.Colour,
			Material.WoodPlanks
		)
		if hall.Inside then
			Shapes.box(
				model,
				"Lining",
				Vector3.new(piece.Size.X, piece.Size.Y, LINING),
				wall * CFrame.new(piece.Middle.X, piece.Middle.Y, (WALL + LINING) / 2),
				hall.Inside,
				Material.WoodPlanks
			).CanCollide =
				false
		end
	end
end

-- Nobody sees or feels it. It keeps the rain and the snow out, and says how light it
-- is in there at night.
local function fillRoom(model: Model, hall: Hall, place: CFrame)
	local size = hall.Size
	local room =
		Shapes.box(model, "Room", size, place * CFrame.new(0, size.Y / 2, 0), Color3.new(1, 1, 1))
	room.Transparency = 1
	room.CanCollide = false
	room.CanTouch = false
	room.CanQuery = false
	room.CastShadow = false
	room:SetAttribute(SeasonSharedService.RoomLightAttribute, hall.Light)
	room:AddTag(SeasonSharedService.RoomTag)
end

-- A finished building is one thin skin, and Roblox lights its rooms as if they stood
-- under the open sky. Only blocks that it draws keep that light out. So these lie
-- inside the walls and over the ceiling.
local function buildLightShell(model: Model, hall: Hall, place: CFrame)
	local function add(size: Vector3, at: CFrame)
		local block = Shapes.box(model, "LightShell", size, at, SHELL_COLOUR)
		block.CanCollide = false
		block.CanTouch = false
		block.CanQuery = false
	end
	local slack = 2 * SHELL_SLACK * Vector3.one
	for _, wall in model:GetChildren() do
		if wall:IsA("BasePart") and wall.Name == "Wall" then
			add(wall.Size - slack, wall.CFrame)
		end
	end
	local size, thickness = hall.Size, WALL - 2 * SHELL_SLACK
	add(
		-- Less deep than the room, because the roof comes down to the ceiling at the eaves.
		Vector3.new(size.X - 1, thickness, size.Z - 2),
		place * CFrame.new(0, size.Y + SHELL_SLACK + thickness / 2, 0)
	)
end

--[[
	Builds a building with one big room into model, with its front (-Z) and its
	zero point on the ground at place. The gables are whole, so their lower side
	is the room's ceiling. The snow on the roof is a model of its own beside it,
	so summer can take it away.
]]
local function buildHall(model: Model, hall: Hall, place: CFrame)
	local size = hall.Size
	model.PrimaryPart = Shapes.box(
		model,
		"Floor",
		Vector3.new(size.X, FLOOR, size.Z),
		place * CFrame.new(0, FLOOR / 2, 0),
		hall.Floor,
		Material.WoodPlanks
	)
	Shapes.box(
		model,
		"Foundation",
		Vector3.new(size.X + 0.6, FOUNDATION, size.Z + 0.6),
		place * CFrame.new(0, -FOUNDATION / 2 + 0.05, 0),
		STONE,
		Material.Concrete
	)
	for _, wall in WALLS do
		buildWall(model, hall, place, wall)
	end
	for side = 0, 1 do
		Shapes.wedge(
			model,
			"Gable",
			Vector3.new(size.X, hall.Rise, size.Z / 2),
			place
				* CFrame.Angles(0, side * math.pi, 0)
				* CFrame.new(0, size.Y + hall.Rise / 2, -size.Z / 4),
			hall.Colour,
			Material.WoodPlanks
		)
	end
	fillRoom(model, hall, place)
	coverRoof(model, "Roof", hall, place, 0, ROOF_THICKNESS, ROOF, Material.Slate)

	local snow = Instance.new("Model")
	snow.Name = `SnowOn{model.Name}`
	coverRoof(snow, "Snow", hall, place, ROOF_THICKNESS, SNOW_THICKNESS, SNOW, Material.Snow)
	if hall.Finished then
		local finished = Finished.put({
			Name = hall.Finished,
			At = place,
			Parent = model,
			Blocks = { model } :: { Instance },
		})
		if finished and hall.Light then
			buildLightShell(model, hall, place)
		end
		Finished.put({
			Name = `{hall.Finished}_snow`,
			At = place,
			Parent = snow,
			Blocks = { snow } :: { Instance },
		})
	end
	snow.Parent = model.Parent
end

return buildHall
