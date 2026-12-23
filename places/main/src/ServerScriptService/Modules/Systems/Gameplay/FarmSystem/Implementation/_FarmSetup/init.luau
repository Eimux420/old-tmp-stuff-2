--!strict

const Arrival = require("@self/Arrival")
const FarmLayout = require("./FarmLayout")
const FarmServerService = require("../SystemPackage/FarmServerService")
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const StartKit = require("./StartKit")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const VehiclesDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/VehiclesDrawer"
)
const addDoor = require("@self/addDoor")
const buildBarn = require("./buildBarn")
const buildHouse = require("./buildHouse")
const buildKettuShell = require("./buildKettuShell")

type VehicleRecord = Types.VehicleRecord

const PLOT = "Farm1"
const VAN = "Valko"
const HOUSE_DOOR = Color3.fromRGB(74, 92, 84)
const BARN_DOOR = Color3.fromRGB(104, 38, 32)

--[[
	Builds the farm of the first player on farm 1, from its record, and takes it
	away when it closes. Everybody else is a guest there. When the first one
	leaves, the next farm that is open gets the plot.
]]
local Module = {}

local folder: Folder
local plot: MapCatalog.Plot
local frame: CFrame
-- The open farms, in the order they came. The first one has the plot.
local openFarms: { string } = {}
local onPlot: string? = nil
-- Waits for the ground of the farm on the plot
local building: thread? = nil
-- What of that farm is in the world so far, also when building it went wrong
local standing: Folder? = nil
local standingVan: string? = nil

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

local function build(farmId: string)
	local model = Instance.new("Folder")
	model.Name = plot.Id
	model.Parent = folder
	standing = model

	local house, barn = frame * FarmLayout.House, frame * FarmLayout.Barn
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

	-- The things come after the floor that they lie on.
	local kettuId, vanId = readVehicles(farmId, barn)
	ItemServerService:PutBack(farmId, FarmLayout.getYard(plot))
	if filledSlots(farmId, "stand").block then
		buildBarn.addBlock(barnModel, barn)
	end
	buildKettuShell(model, barn * FarmLayout.Kettu, filledSlots(farmId, "car"))
	standingVan = vanId
	VehicleServerService:Put(VAN, vanId, Arrival.standOnGround(frame, FarmLayout.Van))

	FarmServerService:Add({
		Id = farmId,
		PlotId = plot.Id,
		Frame = frame,
		Model = model,
		KettuId = kettuId,
		VanId = vanId,
	})
end

-- Gives the plot to the farm that came first, unless it has one.
local function fillPlot()
	local farmId = openFarms[1]
	if onPlot or farmId == nil then
		return
	end
	onPlot = farmId
	building = task.spawn(function()
		Arrival.waitForGroundAsync(frame)
		build(farmId)
	end)
end

local function takeAway(farmId: string)
	local index = table.find(openFarms, farmId)
	if index then
		table.remove(openFarms, index)
	end
	if onPlot ~= farmId then
		return
	end
	-- One that never had to wait is done by now.
	if building and coroutine.status(building) == "suspended" then
		task.cancel(building)
	end
	building = nil
	if standingVan then
		VehicleServerService:TakeAway(standingVan)
		standingVan = nil
	end
	if standing then
		standing:Destroy()
		standing = nil
	end
	FarmServerService:Remove(farmId)
	onPlot = nil
	-- Later, because the other systems still take away what is theirs
	task.defer(fillPlot)
end

function Module:Init()
	folder = Instance.new("Folder")
	folder.Name = "Farms"
	folder.Parent = workspace
	for _, candidate in MapSharedService:GetPlots() do
		if candidate.Id == PLOT then
			plot = candidate
		end
	end
	frame = FarmLayout.getFrame(plot)
	Arrival.startPlayersAt(folder, frame)
	SaveServerService.FarmOpened:Connect(function(farmId: string)
		table.insert(openFarms, farmId)
		fillPlot()
	end)
	SaveServerService.FarmClosed:Connect(takeAway)
end

return Module
