--!strict

const Arrival = require("./Arrival")
const DoorColours = require("./DoorColours")
const FarmLayout = require("../FarmLayout")
const FarmServerService = require("../../SystemPackage/FarmServerService")
const FarmKettu = require("./FarmKettu")
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const StartKit = require("../StartKit")
const PartsDrawer =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/PartsDrawer")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const VehiclesDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/VehiclesDrawer"
)
const addDoor = require("./addDoor")
const bringHome = require("./bringHome")
const buildBarn = require("../buildBarn")
const buildEngine = require("../buildEngine")
const buildHouse = require("../buildHouse")

type VehicleRecord = Types.VehicleRecord

const VAN = "Valko"
const WHEEL = "wheel_steel"

--[[
	The one place that puts a farm into the world and takes it out again. The
	buildings come first, then the van, the things that lie there and the Kettu,
	which takes the things that are fitted on it. Ready is last. A farm
	goes the other way round, so everything still finds what it stands on.
]]
local Module = {}

-- What of each farm is in the world so far, also when building it went wrong
type Standing = { Model: Folder, VanId: string?, StandId: string? }

const standing: { [string]: Standing? } = {}

local function find(vehicles: { VehicleRecord }, kind: string): VehicleRecord?
	for _, vehicle in vehicles do
		if vehicle.k == kind then
			return vehicle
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
local function readVehicles(farmId: string, barn: CFrame): (VehicleRecord, VehicleRecord)
	local vehicles: { VehicleRecord }? = SaveServerService:FarmDrawer(farmId, VehiclesDrawer)
	assert(vehicles, `the farm {farmId} is not open`)
	local kettu, van = find(vehicles, "kettu"), find(vehicles, "van")
	if van == nil then
		local new: VehicleRecord = { v = SaveServerService:NewId(farmId), k = "van", x = {} }
		table.insert(vehicles, new)
		van = new
	end
	if kettu == nil then
		local new: VehicleRecord =
			{ v = SaveServerService:NewId(farmId), k = "kettu", x = { blk = 1 } }
		local things = StartKit.getThings(farmId, new.v, barn)
		table.insert(vehicles, new)
		kettu = new
		for _, thing in things do
			-- The kit comes only once in a farm's life, so one broken thing
			-- must not cost the others.
			local isAdded, problem = pcall(function()
				ItemServerService:Add(farmId, thing)
			end)
			if not isAdded then
				warn(`[Farm] A thing of the start kit is missing: {problem}`)
			end
		end
	end
	return kettu :: VehicleRecord, van :: VehicleRecord
end

local function buildHouses(
	farmId: string,
	model: Folder,
	house: CFrame,
	barn: CFrame,
	rest: () -> ()
): Model
	addDoor(buildHouse.build(model, house), house, {
		FarmId = farmId,
		Name = "House",
		Leaves = { buildHouse.Leaf },
		Colour = DoorColours.House,
	})
	rest()
	local barnModel = buildBarn.build(model, barn)
	addDoor(barnModel, barn, {
		FarmId = farmId,
		Name = "Barn",
		Leaves = buildBarn.Leaves,
		Colour = DoorColours.Barn,
		-- A barn door is for work and for cars, so it stays as somebody left it.
		ShutAfter = math.huge,
	})
	return barnModel
end

--[[
	Builds an open farm on a plot from its record. The land has to be there. It
	calls rest between its steps, which may wait. takeAway cleans up after a farm
	that was only built in part, once the thread that builds it has ended.
]]
function Module.build(farmId: string, plot: MapCatalog.Plot, parent: Instance, rest: () -> ())
	assert(standing[farmId] == nil, `the farm {farmId} stands already`)
	local model = Instance.new("Folder")
	model.Name = plot.Id
	model.Parent = parent
	local now: Standing = { Model = model, VanId = nil }
	standing[farmId] = now

	local frame = FarmLayout.getFrame(plot)
	local barn = frame * FarmLayout.Barn
	local barnModel = buildHouses(farmId, model, frame * FarmLayout.House, barn, rest)
	rest()

	local kettu, van = readVehicles(farmId, barn)
	now.VanId = van.v
	VehicleServerService:Put(VAN, van.v, Arrival.makeRoomForVan(frame, van.v))
	rest()

	local yard = FarmLayout.getYard(plot)
	yard.Return = Arrival.standOnGround(frame, FarmLayout.Return).Position
	local turned: { ItemServerService.TurnedPlace } = {}
	for _, place in FarmLayout.Wheels do
		table.insert(turned, { Type = WHEEL, At = barn * place })
	end
	yard.Turned = turned
	local saved: { Types.PartRecord }? = SaveServerService:FarmDrawer(farmId, PartsDrawer)
	if saved then
		bringHome(saved, yard)
	end
	ItemServerService:PutBack(farmId, yard)
	rest()
	for _, box in FarmLayout.Boxes do
		if box.Nailed == nil then
			ItemServerService:AddBox({
				Id = FarmLayout.getHolderId(farmId, box.Id),
				At = buildBarn.findBox(barnModel, box.Id),
				Title = box.Text,
			})
		end
	end
	if filledSlots(farmId, "stand").block then
		local standId = FarmLayout.getHolderId(farmId, FarmLayout.StandId)
		now.StandId = standId
		local stand = buildEngine.build(model, barn * FarmLayout.EngineStand)
		PartServerService:AddStand(standId, stand, { "block" })
		rest()
	end
	FarmKettu.put({
		FarmId = farmId,
		Record = kettu,
		Place = barn * FarmLayout.Kettu,
		Fitted = filledSlots(farmId, "car"),
		Parent = model,
	})

	FarmServerService:Add({
		Id = farmId,
		PlotId = plot.Id,
		Frame = frame,
		Model = model,
		KettuId = kettu.v,
		VanId = van.v,
		StandId = now.StandId,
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
	-- Whatever goes wrong with the things, the van and the buildings have to go, or
	-- the plot is never free again.
	local isAway, problem = pcall(function()
		ItemServerService:TakeAway(farmId)
	end)
	if not isAway then
		warn(`[Farm] The things of {farmId} did not go away: {problem}`)
	end
	FarmKettu.takeAway(farmId)
	if now.StandId then
		PartServerService:RemoveCar(now.StandId)
	end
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
	if farm == nil then
		return false
	end
	return VehicleServerService:Move(farm.VanId, Arrival.makeRoomForVan(farm.Frame, farm.VanId))
end

return Module
