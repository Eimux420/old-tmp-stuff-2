--!strict

const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const MapSharedService = require("./MapSharedService")
const Rooms = require("./Rooms")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const Shapes = require("./Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

const WHITE = rgb(238, 236, 228)
const SNOW = rgb(240, 245, 251)
const STONE = rgb(122, 120, 116)
const ROOF = rgb(70, 66, 68)
const WINDOW_LIGHT = rgb(255, 206, 130)
const WINDOW_RANGE = 24

const ROOF_THICKNESS = 0.6
const SNOW_THICKNESS = 1.1
const OVERHANG = 1.4

export type House = {
	Size: Vector3,
	-- How much higher the ridge is than the walls
	Rise: number,
	Colour: Color3,
	-- Whether a wide gate takes the place of the door and the windows
	HasGate: boolean?,
	-- The id of its door. A house with one has a room that players can go into,
	-- and one without is solid.
	DoorId: string?,
	-- The finished models that take its place as soon as their files are there
	Look: Look?,
}

export type Look = {
	-- Its snow has the same name with _snow behind it.
	Model: string,
	-- Its zero point, from the place of the house
	At: CFrame?,
	Door: string?,
	-- The zero point of the door, from the middle of the leaf it was made for
	DoorAt: CFrame?,
	-- The two windows beside the door of a house with a room, if they are bigger than
	-- the plain ones
	FrontWindows: Rooms.Window?,
}

--[[
	Houses made of plain shapes. The snow on each roof is a model of its own, so
	a house stays the same thing all year.
]]
local Module = {}

-- One slab for each side of a roof, lift studs above its slope.
local function coverRoof(
	parent: Instance,
	name: string,
	house: House,
	place: CFrame,
	lift: number,
	thickness: number,
	colour: Color3,
	material: Enum.Material
)
	local size = house.Size
	local tilt = math.atan2(house.Rise, size.Z / 2)
	local length = size.Z / 2 / math.cos(tilt) + OVERHANG
	for side = 0, 1 do
		Shapes.box(
			parent,
			name,
			Vector3.new(size.X + 2 * OVERHANG, thickness, length),
			place
				* CFrame.Angles(0, side * math.pi, 0)
				* CFrame.new(0, size.Y + house.Rise / 2, -size.Z / 4)
				* CFrame.Angles(-tilt, 0, 0)
				* CFrame.new(0, lift + thickness / 2, -OVERHANG / 2),
			colour,
			material
		)
	end
end

-- The clock lights it at dusk (_WindowsViewSetup). One with a light shines on the
-- snow before it then.
local function buildWindow(model: Model, at: CFrame, hasLight: boolean)
	Shapes.box(model, "Frame", Vector3.new(4.4, 4.4, 0.2), at, WHITE)
	local size, place = Vector3.new(3.6, 3.6, 0.2), at * CFrame.new(0, 0, -0.1)
	local pane = Shapes.box(model, "Window", size, place, MapSharedService.DarkGlass)
	pane.CastShadow = false
	if hasLight then
		local light = Instance.new("SpotLight")
		light.Enabled = false
		light.Face = Enum.NormalId.Front
		light.Angle = 120
		light.Range = WINDOW_RANGE
		light.Brightness = 2
		light.Color = WINDOW_LIGHT
		light.Parent = pane
	end
	pane:AddTag(MapSharedService.WindowTag)
end

-- The boards of a finished house get their colour from here.
const PAINTED: { [string]: boolean? } = { Church = true, House = true, Tower = true }
-- What stays of the plain room: its lamps
const STAYS: { [string]: boolean? } = { Cord = true, Lamp = true }
const FINISHED_WINDOWS = "GlowWindows"
const GLASS = "Glass"
-- The shop has clear glass, and lights up these small panes under its roof.
const ATTIC = "GlowAttic"
-- The finished doors were made for a plain leaf of this size.
const MADE_FOR = Vector3.new(4.8, 7.4, 0.3)

-- All windows of a finished house are one mesh, so they light up together. One
-- light in the middle of the house shines out at the front, through its walls.
local function lightWindows(windows: BasePart)
	local light = Instance.new("SpotLight")
	light.Enabled = false
	-- The front of the house, because Roblox turned the mesh half around.
	light.Face = Enum.NormalId.Back
	light.Angle = 120
	light.Range = WINDOW_RANGE + windows.Size.Z / 2
	light.Brightness = 2
	light.Color = WINDOW_LIGHT
	light.Parent = windows
	windows:AddTag(MapSharedService.WindowTag)
end

--[[
	Hangs a finished door on the plain leaf, which swings. It is stretched to the
	size of the leaf, so it fills the doorway as well as the leaf does.
]]
local function hangDoor(model: Model, leaf: BasePart, name: string, doorAt: CFrame)
	local stretch = leaf.Size / MADE_FOR
	local at = leaf.CFrame * (doorAt.Rotation + doorAt.Position * stretch)
	local door = FinishedBody.new(name, at)
	-- Its own welds go first, or a piece that moves would take the others along.
	for _, weld in door:GetDescendants() do
		if weld:IsA("WeldConstraint") then
			weld:Destroy()
		end
	end
	for _, piece in door:GetDescendants() do
		if piece:IsA("BasePart") then
			local place = at:ToObjectSpace(piece.CFrame)
			-- Roblox turned the mesh, so its own x may be the door's z.
			piece.Size *= place:VectorToObjectSpace(stretch):Abs()
			piece.CFrame = at * (place.Rotation + place.Position * stretch)
			if piece.Name ~= GLASS then
				-- Painted wood. With a mesh's smooth face it would mirror the room's lamp.
				piece.Material = Material.Fabric
			end
			if piece ~= door.PrimaryPart then
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = leaf
				weld.Part1 = piece
				weld.Parent = piece
			end
		end
	end
	FinishedBody.join(door, leaf, model)
end

--[[
	Puts the finished house over the plain one, if its files are there. The plain
	blocks still collide.
]]
function Module.dress(model: Model, house: House, place: CFrame)
	local look = house.Look
	if look == nil or not FinishedBody.has(look.Model) then
		return
	end
	local plain, leaf = {}, nil
	for _, piece in model:GetChildren() do
		if piece:IsA("BasePart") and not STAYS[piece.Name] then
			table.insert(plain, piece)
			piece:RemoveTag(MapSharedService.WindowTag)
			for _, light in piece:GetChildren() do
				if light:IsA("Light") then
					light:Destroy()
				end
			end
			if piece.Name == "DoorLeaf" then
				leaf = piece
			end
		end
	end
	FinishedBody.cover(plain)
	if house.DoorId then
		Rooms.keepSkyOut(model, house.Size, place, look.FrontWindows)
	end
	local finished = FinishedBody.stand(look.Model, place * (look.At or CFrame.identity), model)
	for _, piece in finished:GetChildren() do
		if piece:IsA("BasePart") and PAINTED[piece.Name] then
			piece.Color = house.Colour
		elseif piece:IsA("BasePart") and piece.Name == FINISHED_WINDOWS then
			piece.Color = MapSharedService.DarkGlass
			lightWindows(piece)
		elseif piece:IsA("BasePart") and piece.Name == ATTIC then
			piece.Color = MapSharedService.DarkGlass
			piece:AddTag(MapSharedService.WindowTag)
		end
	end
	if leaf and look.Door and FinishedBody.has(look.Door) then
		hangDoor(model, leaf, look.Door, look.DoorAt or CFrame.identity)
	end
end

--[[
	Puts finished snow where a finished thing stands. It leaves in summer, like the
	snow of the plain houses.
]]
function Module.addSnow(parent: Instance, name: string, at: CFrame)
	if FinishedBody.has(name) then
		FinishedBody.stand(name, at, parent):AddTag(SeasonSharedService.Tags.Winter.Far)
	end
end

local function buildFront(model: Model, house: House, place: CFrame)
	local size = house.Size
	local front = -size.Z / 2 - 0.15
	if house.HasGate then
		local gate = Vector3.new(math.min(size.X * 0.5, 14), size.Y * 0.8, 0.3)
		local at = place * CFrame.new(0, gate.Y / 2, front)
		Shapes.box(model, "Gate", gate, at, rgb(92, 34, 28), Material.WoodPlanks)
		return
	end
	if not house.DoorId then
		local door = place * CFrame.new(0, 3.6, front)
		Shapes.box(model, "Door", Vector3.new(3.4, 7, 0.3), door, rgb(72, 54, 42), Material.Wood)
	end
	Shapes.box(
		model,
		"Step",
		Vector3.new(5, 0.6, 3),
		place * CFrame.new(0, 0.3, front - 1.4),
		STONE,
		Material.Concrete
	)
	for _, side in { -1, 1 } do
		for _, face in { 0, math.pi } do
			local at = place
				* CFrame.Angles(0, face, 0)
				* CFrame.new(side * size.X * 0.31, size.Y * 0.52, front)
			buildWindow(model, at, face == 0)
		end
	end
end

-- The ends of a house look along the street, so whoever drives into the village sees
-- these from far away.
local function buildEnds(model: Model, house: House, place: CFrame)
	local size = house.Size
	for _, turn in { -math.pi / 2, math.pi / 2 } do
		for _, side in { -1, 1 } do
			local at = place
				* CFrame.Angles(0, turn, 0)
				* CFrame.new(side * size.Z * 0.24, size.Y * 0.52, -size.X / 2 - 0.15)
			buildWindow(model, at, false)
		end
	end
end

--[[
	Builds a house with its door to the front of place, on the ground there.
	The snow on its roof goes next to it, as a model that leaves in summer.
]]
function Module.build(parent: Instance, name: string, house: House, place: CFrame): Model
	local model = Instance.new("Model")
	model.Name = name
	-- A player must never stand in half a house.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local size = house.Size
	Shapes.box(
		model,
		"Foundation",
		Vector3.new(size.X + 0.6, 3, size.Z + 0.6),
		place * CFrame.new(0, -1.2, 0),
		STONE,
		Material.Concrete
	)
	model.PrimaryPart = if house.DoorId
		then Rooms.build(model, size, house.Colour, place, house.DoorId)
		else Shapes.box(
			model,
			"Walls",
			size,
			place * CFrame.new(0, size.Y / 2, 0),
			house.Colour,
			Material.WoodPlanks
		)
	for side = 0, 1 do
		Shapes.wedge(
			model,
			"Gable",
			Vector3.new(size.X, house.Rise, size.Z / 2),
			place
				* CFrame.Angles(0, side * math.pi, 0)
				* CFrame.new(0, size.Y + house.Rise / 2, -size.Z / 4),
			house.Colour,
			Material.WoodPlanks
		)
	end
	for _, east in { -1, 1 } do
		for _, south in { -1, 1 } do
			Shapes.box(
				model,
				"Corner",
				Vector3.new(0.9, size.Y, 0.9),
				place * CFrame.new(east * size.X / 2, size.Y / 2, south * size.Z / 2),
				WHITE,
				Material.Wood
			)
		end
	end
	coverRoof(model, "Roof", house, place, 0, ROOF_THICKNESS, ROOF, Material.Slate)
	buildFront(model, house, place)
	if not house.HasGate then
		buildEnds(model, house, place)
	end

	local chimney = place * CFrame.new(size.X * 0.22, size.Y + house.Rise + 0.6, size.Z * 0.08)
	Shapes.box(
		model,
		"Chimney",
		Vector3.new(2.2, 5, 2.2),
		chimney,
		rgb(116, 70, 58),
		Material.Brick
	)
	Module.dress(model, house, place)
	model.Parent = parent

	local look = house.Look
	if look and FinishedBody.has(look.Model) then
		Module.addSnow(parent, `{look.Model}_snow`, place * (look.At or CFrame.identity))
		return model
	end
	local snow = Instance.new("Model")
	snow.Name = `SnowOn{name}`
	coverRoof(snow, "Snow", house, place, ROOF_THICKNESS, SNOW_THICKNESS, SNOW, Material.Snow)
	Shapes.box(
		snow,
		"Snow",
		Vector3.new(2.6, 0.8, 2.6),
		chimney * CFrame.new(0, 2.8, 0),
		SNOW,
		Material.Snow
	)
	snow:AddTag(SeasonSharedService.Tags.Winter.Far)
	snow.Parent = parent
	return model
end

return Module
