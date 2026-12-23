--!strict

const Arrival = require("./Arrival")
const FarmLayout = require("../FarmLayout")
const FarmServerService = require("../../SystemPackage/FarmServerService")
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const StartKit = require("../StartKit")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const VehiclesDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/VehiclesDrawer"
)
const addDoor = require("./addDoor")
const buildBarn = require("../buildBarn")
const buildHouse = require("../buildHouse")
const buildKettuShell = require("../buildKettuShell")

type VehicleRecord = Types.VehicleRecord

const VAN = "Valko"
const HOUSE_DOOR = Color3.fromRGB(74, 92, 84)
const BARN_DOOR = Color3.fromRGB(104, 38, 32)

--[[
	The one place that puts a farm into the world and takes it out again. It
	always goes in this order: the buildings, the vehicles, the things that lie
	on them or are part of them, and then FarmServerService.Ready. Taking away
	goes the other way round, so everything still finds what it stands on.
]]
local Module = {}

-- What of each farm is in the world so far, also when building it went wrong
type Standing = { Model: Folder, VanId: string? }

const standing: { [string]: Standing? } = {}

local function idOf(vehicles: { VehicleRecord }, kind: string): string?
	for _, vehicle in vehicles do
		if vehicle.k == kind then
			return vehicle.v
		end
	end
	return nil
end

-- What is fitted on a car or on the engine stand, by its slot
local function filledSlots(farmId: string, kind: "car" | "stand"): { [string]: boolean }
	local slots: { [string]: boolean } = {}
	for _, record in ItemServerService:List(farmId) do
		local place = Places.read(record.at)
		if place and place.Kind == kind and place.Spot then
			slots[place.Spot] = true
		end
	end
	return slots
end

-- The two vehicles of a farm. A new one gets them now, and with them all that
-- lies in its barn.
local function readVehicles(farmId: string, barn: CFrame): (string, string)
	local vehicles: { VehicleRecord }? = SaveServerService:FarmDrawer(farmId, VehiclesDrawer)
	assert(vehicles, `the farm {farmId} is not open`)
	local kettuId, vanId = idOf(vehicles, "kettu"), idOf(vehicles, "van")
	if vanId == nil then
		local new = SaveServerService:NewId(farmId)
		table.insert(vehicles, { v = new, k = "van", x = {} })
		vanId = new
	end
	if kettuId == nil then
		local new = SaveServerService:NewId(farmId)
		local things = StartKit.getThings(farmId, new, barn)
		table.insert(vehicles, { v = new, k = "kettu", x = {} })
		kettuId = new
		for _, thing in things do
			ItemServerService:Add(farmId, thing)
		end
	end
	return kettuId :: string, vanId :: string
end

local function buildHouses(farmId: string, model: Folder, house: CFrame, barn: CFrame): Model
	addDoor(buildHouse.build(model, house), house, {
		FarmId = farmId,
		Name = "House",
		Leaves = { buildHouse.Leaf },
		Colour = HOUSE_DOOR,
	})
	local barnModel = buildBarn.build(model, barn)
	addDoor(barnModel, barn, {
		FarmId = farmId,
		Name = "Barn",
		Leaves = buildBarn.Leaves,
		Colour = BARN_DOOR,
		-- A barn door is for work and for cars, so it stays as somebody left it.
		ShutAfter = math.huge,
	})
	return barnModel
end

--[[
	Builds an open farm on a plot from its record. The land has to be there.
]]
function Module.build(farmId: string, plot: MapCatalog.Plot, parent: Instance)
	assert(standing[farmId] == nil, `the farm {farmId} stands already`)
	local model = Instance.new("Folder")
	model.Name = plot.Id
	model.Parent = parent
	local now: Standing = { Model = model, VanId = nil }
	standing[farmId] = now

	local frame = FarmLayout.getFrame(plot)
	local barn = frame * FarmLayout.Barn
	local barnModel = buildHouses(farmId, model, frame * FarmLayout.House, barn)

	local kettuId, vanId = readVehicles(farmId, barn)
	now.VanId = vanId
	VehicleServerService:Put(VAN, vanId, Arrival.standOnGround(frame, FarmLayout.Van))

	ItemServerService:PutBack(farmId, FarmLayout.getYard(plot))
	if filledSlots(farmId, "stand").block then
		buildBarn.addBlock(barnModel, barn)
	end
	buildKettuShell(model, barn * FarmLayout.Kettu, filledSlots(farmId, "car"))

	FarmServerService:Add({
		Id = farmId,
		PlotId = plot.Id,
		Frame = frame,
		Model = model,
		KettuId = kettuId,
		VanId = vanId,
	})
end

--[[
	Takes all that build brought out of the world. The things go into the farm's
	drawer first, if it is still open.
]]
function Module.takeAway(farmId: string)
	local now = standing[farmId]
	if now == nil then
		return
	end
	standing[farmId] = nil
	FarmServerService:Remove(farmId)
	ItemServerService:TakeAway(farmId)
	if now.VanId then
		VehicleServerService:TakeAway(now.VanId)
	end
	now.Model:Destroy()
end

--[[
	Sets the van of a farm back to its gate, with its load. Answers whether it
	could: nobody may sit in it.
]]
function Module.bringVanHome(farmId: string): boolean
	local farm = FarmServerService:GetFarm(farmId)
	return farm ~= nil
		and VehicleServerService:Move(farm.VanId, Arrival.standOnGround(farm.Frame, FarmLayout.Van))
end

return Module
