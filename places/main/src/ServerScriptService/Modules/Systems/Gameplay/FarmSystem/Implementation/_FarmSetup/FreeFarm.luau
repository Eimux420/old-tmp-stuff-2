--!strict

const Players = game:GetService("Players")

const Arrival = require("./Arrival")
const ArrivalSigns = require(
	"@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/SystemPackage/ArrivalSigns"
)
const DoorColours = require("./DoorColours")
const FarmLayout = require("../FarmLayout")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Rooms =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/Implementation/Rooms")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const bringPlayerAsync = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/bringPlayerAsync"
)
const buildBarn = require("../buildBarn")
const buildHouse = require("../buildHouse")
const buildLeaf = require("./buildLeaf")

const PLANK = Color3.fromRGB(147, 131, 110)
const DARK = Color3.fromRGB(48, 46, 44)

-- Beside the lane, inside the gate, and turned to whoever comes along the lane
const SIGN = CFrame.new(-8.5, 0, 137) * CFrame.Angles(0, math.rad(194), 0)
const SIGN_SIZE = Vector2.new(7, 2.9)
-- From the floor to the middle of a standing body
const STANDING = 3

type Boards = {
	-- The finished model
	Name: string,
	Size: Vector2,
	-- The middle of each window on the outside of its wall, seen from the building.
	-- They look away from it.
	Windows: { CFrame },
}

local function window(x: number, y: number, z: number, turn: number): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn), 0)
end

const HOUSE_BOARDS: Boards = {
	Name = "boards_house",
	Size = Vector2.new(5.6, 3.8),
	Windows = {
		window(-12, 5.2, -15, 0),
		window(12, 5.2, -15, 0),
		window(-20, 5.2, 0, 90),
		window(20, 5.2, 0, -90),
		window(0, 5.2, 15, 180),
	},
}
const BARN_BOARDS: Boards = {
	Name = "boards_barn",
	Size = Vector2.new(7.6, 4.8),
	Windows = { window(-30, 8, 0, 90), window(30, 8, 0, -90) },
}

--[[
	A farm where nobody lives: the same house and barn as on every farm, dark, with
	boards over the windows and doors that nobody can open, and the sign FREE FARM
	at the gate. It belongs to a plot and to no farm, so it has no van, no Kettu and
	no things, and no system knows of it.
]]
local Module = {}

const standing: { [string]: Folder? } = {}

local function nailShut(building: Model, place: CFrame, boards: Boards)
	for _, at in boards.Windows do
		local middle = place * at
		local size = Vector3.new(boards.Size.X, boards.Size.Y, 0.125)
		local plank = Shapes.box(
			building,
			"Boards",
			size,
			middle * CFrame.new(0, 0, -0.18),
			PLANK,
			Enum.Material.WoodPlanks
		)
		Finished.put({
			Name = boards.Name,
			At = middle,
			Parent = building,
			Blocks = { plank } :: { Instance },
		})
	end
end

local function putLightsOut(model: Instance)
	for _, thing in model:GetDescendants() do
		if thing:IsA("Light") then
			thing:Destroy()
		elseif thing:IsA("BasePart") and thing.Material == Enum.Material.Neon then
			thing.Material = Enum.Material.SmoothPlastic
			thing.Color = DARK
		end
	end
end

local function putSign(parent: Instance, place: CFrame)
	local model = Instance.new("Model")
	model.Name = "FreeFarmSign"
	Shapes.sign(model, "FREE FARM", place, SIGN_SIZE)
	model.Parent = parent
	Finished.put({
		Name = "sign_free_farm",
		At = place,
		Parent = model,
		Blocks = { model } :: { Instance },
	})
end

-- Whoever is still in there comes out to the gate, before the doors shut.
local function clear(buildings: { Model }, frame: CFrame)
	local gate = Arrival.standOnGround(frame, FarmLayout.Spawn) + STANDING * Vector3.yAxis
	for _, player in Players:GetPlayers() do
		local character = player.Character
		-- Without the attribute they are about to get a new body somewhere else.
		if character == nil or player:GetAttribute(ArrivalSigns.Place) == nil then
			continue
		end
		local body = character:GetPivot().Position
		for _, building in buildings do
			if Rooms.isInside(building, body) then
				-- It fails for a player who leaves meanwhile.
				task.spawn(pcall, bringPlayerAsync, player, gate)
				break
			end
		end
	end
end

--[[
	Builds a free farm on a plot, unless one stands there. The land has to be
	there.
]]
function Module.put(plot: MapCatalog.Plot, parent: Instance)
	if standing[plot.Id] then
		return
	end
	local model = Instance.new("Folder")
	model.Name = `Free{plot.Id}`
	standing[plot.Id] = model
	local frame = FarmLayout.getFrame(plot)
	local house, barn = frame * FarmLayout.House, frame * FarmLayout.Barn
	local houseModel = buildHouse.build(model, house)
	local barnModel = buildBarn.build(model, barn)
	buildLeaf(houseModel, house, buildHouse.Leaf, DoorColours.House)
	for _, leaf in buildBarn.Leaves do
		buildLeaf(barnModel, barn, leaf, DoorColours.Barn)
	end
	nailShut(houseModel, house, HOUSE_BOARDS)
	nailShut(barnModel, barn, BARN_BOARDS)
	putLightsOut(model)
	putSign(model, Arrival.standOnGround(frame, SIGN))
	model.Parent = parent
	clear({ houseModel, barnModel }, frame)
end

--[[
	Takes the free farm on a plot away, before somebody's own farm is built there.
]]
function Module.takeAway(plotId: string)
	local model = standing[plotId]
	if model then
		standing[plotId] = nil
		model:Destroy()
	end
end

return Module
