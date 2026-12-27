--!strict

const FarmLayout = require("./FarmLayout")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const buildFurniture = require("./buildFurniture")
const buildHall = require("./buildHall")
const buildPapers = require("./buildPapers")
const buildRooms = require("./buildRooms")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")

const Material = Enum.Material
const rgb = Color3.fromRGB

const HEIGHT = 10
const FLOOR = 0.2
const LOGS = 10
const LOG_SIZE = Vector2.new(2, 0.5)
const BLANKETS = { rgb(142, 52, 44), rgb(52, 84, 124), rgb(86, 110, 70), rgb(176, 132, 62) }

const WOOD = rgb(150, 112, 74)
const IRON = rgb(44, 44, 48)
const LINEN = rgb(228, 224, 214)
const BARK = rgb(112, 82, 58)
const BULB = rgb(255, 214, 150)
-- What the walls throw back of it. Roblox also lights the snow outside with every
-- colour of this that is brighter than the winter night's own (72, 88, 128), so with
-- more red the snow behind the window would turn violet.
const LAMPLIGHT = rgb(88, 78, 50)

-- Foot is the lower end of its hinge, seen from the building.
export type Leaf = {
	Foot: Vector3,
	Size: Vector3,
	-- The name of its finished model
	Finished: string,
}

local Module = {}

-- The front doorway, for the hall and for the leaf in it. The doorways between the
-- rooms are as big.
const DOORWAY = { At = 0, Width = 4.4, Top = 7.6 }

Module.Leaf = {
	Foot = Vector3.new(-DOORWAY.Width / 2, FLOOR, -FarmLayout.HouseSize.Y / 2 + 0.4),
	Size = Vector3.new(DOORWAY.Width, DOORWAY.Top - FLOOR, 0.3),
	Finished = "house_door",
} :: Leaf

local function put(parent: Instance, name: string, model: Model, place: CFrame): Model
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	model.Name = name
	model:PivotTo(place * CFrame.new(0, FLOOR, 0))
	model.Parent = parent
	return model
end

local function buildLamp(model: Model, place: CFrame, lamp: FarmLayout.HouseLamp)
	local ceiling = place * CFrame.new(lamp.At) * CFrame.new(0, HEIGHT, 0)
	local cord = Shapes.post(model, "Cord", 2, 0.1, ceiling * CFrame.new(0, -2, 0), IRON)
	local bulb =
		Shapes.ball(model, "Lamp", Vector3.one * 0.9, ceiling * CFrame.new(0, -2.3, 0), BULB)
	bulb.Material = Material.Neon
	bulb.CanCollide = false
	local light = Instance.new("PointLight")
	light.Color = BULB
	light.Range = lamp.Range
	light.Brightness = lamp.Brightness
	-- They cost a phone too much for more than the big one.
	light.Shadows = lamp.HasShadows == true
	light.Parent = bulb
	local finished = Finished.put({
		Name = "house_lamp",
		At = ceiling,
		Parent = model,
		Blocks = { cord, bulb } :: { Instance },
	})
	Finished.paint(finished, "GlowHouse", BULB)
	local shade = if finished then finished:FindFirstChild("ShadeHouse") else nil
	if shade and shade:IsA("BasePart") then
		-- The bulb hangs right under it, and the ceiling would lie in its shadow.
		shade.CastShadow = false
	end
end

local function buildWoodbox(parent: Instance, place: CFrame)
	local box = Instance.new("Model")
	box.Name = "Woodbox"
	local foot = place * CFrame.new(0, FLOOR, 0)
	box.PrimaryPart = Shapes.box(
		box,
		"Bottom",
		Vector3.new(5, 0.3, 2.6),
		foot * CFrame.new(0, 0.15, 0),
		WOOD,
		Material.Wood
	)
	for _, side in { -1, 1 } do
		local long = foot * CFrame.new(0, 1, side * 1.2)
		Shapes.box(box, "Side", Vector3.new(5, 2, 0.2), long, WOOD, Material.Wood)
		local short = foot * CFrame.new(side * 2.4, 1, 0)
		Shapes.box(box, "Side", Vector3.new(0.2, 2, 2.2), short, WOOD, Material.Wood)
	end
	Finished.put({ Name = "woodbox", At = foot, Parent = box, Blocks = { box } :: { Instance } })
	for index = 0, LOGS - 1 do
		local column, row = index % 5, index // 5
		local at = foot
			* CFrame.new(-1.8 + column * 0.9, 0.7 + row * LOG_SIZE.Y, 0)
			* CFrame.Angles(0, math.pi / 2, 0)
		local log = Shapes.bar(box, "Log", LOG_SIZE.X, 0.75, at, BARK, Material.Wood)
		Finished.put({ Name = "log", At = at, Parent = log, Blocks = { log } :: { Instance } })
	end
	box.Parent = parent
end

local function buildBed(parent: Instance, place: CFrame, blanket: Color3)
	local bed = Instance.new("Model")
	bed.Name = "Bed"
	local foot = place * CFrame.new(0, FLOOR, 0)
	bed.PrimaryPart = Shapes.box(
		bed,
		"Frame",
		Vector3.new(3.6, 1, 7),
		foot * CFrame.new(0, 0.7, 0),
		WOOD,
		Material.Wood
	)
	Shapes.box(
		bed,
		"Head",
		Vector3.new(3.6, 2.6, 0.3),
		foot * CFrame.new(0, 1.3, 3.5),
		WOOD,
		Material.Wood
	)
	Shapes.box(
		bed,
		"Mattress",
		Vector3.new(3.3, 0.5, 6.6),
		foot * CFrame.new(0, 1.4, 0),
		LINEN,
		Material.Fabric
	)
	Shapes.box(
		bed,
		"Blanket",
		Vector3.new(3.5, 0.3, 4.4),
		foot * CFrame.new(0, 1.7, -1.1),
		blanket,
		Material.Fabric
	)
	Shapes.box(
		bed,
		"Pillow",
		Vector3.new(2.4, 0.4, 1.3),
		foot * CFrame.new(0, 1.8, 2.5),
		LINEN,
		Material.Fabric
	)
	local finished =
		Finished.put({ Name = "bed", At = foot, Parent = bed, Blocks = { bed } :: { Instance } })
	Finished.paint(finished, "Blanket", blanket)
	bed.Parent = parent
end

--[[
	Builds the house of a farm with what stands in it. The models Stove, Woodbox
	and Bed have the names that other systems look for.
]]
function Module.build(parent: Instance, place: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "House"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model.Parent = parent
	local size = FarmLayout.HouseSize
	local function window(side: buildHall.Side, at: number): buildHall.Opening
		return { Side = side, Kind = "Window", At = at, Width = 4, Bottom = 3.4, Top = 7 }
	end
	buildHall(model, {
		Size = Vector3.new(size.X, HEIGHT, size.Y),
		Rise = 9,
		Colour = rgb(148, 58, 46),
		Floor = rgb(168, 132, 92),
		Inside = rgb(222, 210, 184),
		Light = LAMPLIGHT,
		Openings = {
			{
				Side = "Front",
				Kind = "Door",
				At = DOORWAY.At,
				Width = DOORWAY.Width,
				Bottom = 0,
				Top = DOORWAY.Top,
			},
			window("Front", -12),
			window("Front", 12),
			window("Back", 0),
			window("Left", 0),
			window("Right", 0),
		},
		Finished = "house",
	}, place)
	buildRooms(model, place, {
		Floor = FLOOR,
		Ceiling = HEIGHT,
		Doorway = Vector2.new(DOORWAY.Width, DOORWAY.Top),
	})

	local stove = Models.block(Vector3.new(3, 4, 3), IRON)
	put(model, "Stove", stove, place * FarmLayout.Stove)
	local above = place * FarmLayout.Stove * CFrame.new(0, 4, 0.8)
	local pipe = Shapes.post(model, "Pipe", HEIGHT - 4, 0.7, above, IRON, Material.Metal)
	Finished.put({
		Name = "stove",
		At = stove:GetPivot(),
		Parent = stove,
		Blocks = { stove, pipe } :: { Instance },
	})
	local chimney = Shapes.box(
		model,
		"Chimney",
		-- It begins above the ceiling, or the two would flicker into each other.
		Vector3.new(2.2, 8.5, 2.2),
		place * FarmLayout.Stove * CFrame.new(0, HEIGHT + 4.75, 0.8),
		rgb(116, 70, 58),
		Material.Brick
	)
	if Models:Has("house") then
		-- The finished house has one of its own, and it is higher.
		chimney:Destroy()
	end
	Finished.put({ Name = "home", At = place, Parent = model })
	buildWoodbox(model, place * FarmLayout.Woodbox)
	for index, bed in FarmLayout.Beds do
		buildBed(model, place * bed, BLANKETS[index])
	end
	local floor = place * CFrame.new(0, FLOOR, 0)
	buildFurniture(model, floor)
	buildPapers(model, floor)
	for _, lamp in FarmLayout.HouseLamps do
		buildLamp(model, place, lamp)
	end
	return model
end

return Module
