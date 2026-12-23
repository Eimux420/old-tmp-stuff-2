--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const Arrival = require("./Arrival")
const ArrivalSigns = require(
	"@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/SystemPackage/ArrivalSigns"
)
const DoorColours = require("./DoorColours")
const FarmLayout = require("../FarmLayout")
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Rooms =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/Implementation/Rooms")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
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
-- Where things from inside are laid down: beside the lane, in rows of so many
const THINGS = CFrame.new(-11, 0, 128)
const ROW = 5
const GAP = 3.5
-- Studs that they fall there, so none is stuck in the ground
const DROP = 0.5
const CAR_HEIGHT = 10
const CAR_TRIES = 20
const CAR_WAIT = 0.5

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

local function isInOne(buildings: { Model }, place: Vector3): boolean
	for _, building in buildings do
		if Rooms.isInside(building, place) then
			return true
		end
	end
	return false
end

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

local function clearPlayers(buildings: { Model }, frame: CFrame)
	local gate = Arrival.standOnGround(frame, FarmLayout.Spawn) + STANDING * Vector3.yAxis
	for _, player in Players:GetPlayers() do
		local character = player.Character
		-- Without the attribute they are about to get a new body somewhere else.
		if character == nil or player:GetAttribute(ArrivalSigns.Place) == nil then
			continue
		end
		if isInOne(buildings, character:GetPivot().Position) then
			-- It fails for a player who leaves meanwhile.
			task.spawn(pcall, bringPlayerAsync, player, gate)
		end
	end
end

-- What lies in there belongs to a farm that is still lived in: what was this
-- farm's own is gone already.
local function clearThings(buildings: { Model }, frame: CFrame)
	local number = 0
	for _, thing in CollectionService:GetTagged(ItemSharedService.Tag) do
		if
			not thing:IsA("Model")
			or thing.PrimaryPart == nil
			or thing:GetAttribute("At") ~= ItemSharedService.InWorld
			or not isInOne(buildings, thing:GetPivot().Position)
		then
			continue
		end
		local row = CFrame.new(-(number // ROW) * GAP, 0, -(number % ROW) * GAP)
		local place = Arrival.standOnGround(frame, THINGS * row)
		thing:PivotTo(place + (thing:GetExtentsSize().Y / 2 + DROP) * Vector3.yAxis)
		-- With no speed at all it would stay asleep and hang in the air.
		thing.PrimaryPart.AssemblyLinearVelocity = -Vector3.yAxis
		number += 1
	end
end

-- Also one that only stands in the doorway, where the door shuts now
local function isCarInOne(buildings: { Model }, car: Model): boolean
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { car }
	for _, building in buildings do
		local floor = building.PrimaryPart :: BasePart
		local size = Vector3.new(floor.Size.X, CAR_HEIGHT, floor.Size.Z)
		local middle = floor.CFrame * CFrame.new(0, CAR_HEIGHT / 2, 0)
		if #workspace:GetPartBoundsInBox(middle, size, params) > 0 then
			return true
		end
	end
	return false
end

-- Nobody can move a car that somebody sits in, and whoever does is getting up.
local function clearCarAsync(car: Model, model: Folder, buildings: { Model }, frame: CFrame)
	local uid = car:GetAttribute("Uid")
	if typeof(uid) ~= "string" then
		return
	end
	for _ = 1, CAR_TRIES do
		if model.Parent == nil or not isCarInOne(buildings, car) then
			return
		elseif VehicleServerService:Move(uid, Arrival.findVanPlace(frame, uid)) then
			return
		end
		task.wait(CAR_WAIT)
	end
	warn(`[Farm] The car {uid} is shut in on a free farm`)
end

-- Whoever and whatever is still in there comes out to the gate, or it would be
-- behind doors that nobody can open.
local function clear(model: Folder, buildings: { Model }, frame: CFrame)
	clearPlayers(buildings, frame)
	clearThings(buildings, frame)
	for _, car in VehicleServerService:GetCars() do
		if isCarInOne(buildings, car) then
			task.spawn(clearCarAsync, car, model, buildings, frame)
		end
	end
end

--[[
	Builds a free farm on a plot, unless one stands there. The land has to be
	there. It calls rest between its steps, which may wait, and gives up when
	takeAway comes meanwhile.
]]
function Module.put(plot: MapCatalog.Plot, parent: Instance, rest: () -> ())
	if standing[plot.Id] then
		return
	end
	local model = Instance.new("Folder")
	model.Name = `Free{plot.Id}`
	standing[plot.Id] = model
	local frame = FarmLayout.getFrame(plot)
	local house, barn = frame * FarmLayout.House, frame * FarmLayout.Barn
	local houseModel = buildHouse.build(model, house)
	rest()
	local barnModel = buildBarn.build(model, barn)
	rest()
	if standing[plot.Id] ~= model then
		model:Destroy()
		return
	end
	buildLeaf(houseModel, house, buildHouse.Leaf, DoorColours.House)
	for _, leaf in buildBarn.Leaves do
		buildLeaf(barnModel, barn, leaf, DoorColours.Barn)
	end
	nailShut(houseModel, house, HOUSE_BOARDS)
	nailShut(barnModel, barn, BARN_BOARDS)
	putLightsOut(model)
	putSign(model, Arrival.standOnGround(frame, SIGN))
	model.Parent = parent
	clear(model, { houseModel, barnModel }, frame)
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
