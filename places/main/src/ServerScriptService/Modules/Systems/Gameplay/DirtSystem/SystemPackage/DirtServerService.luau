--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const RateLimiter = require("@game/ServerScriptService/Modules/Utilities/RateLimiter")

const DirtCodec = require("./DirtCodec")
const DirtField = require("./DirtField")
const DirtLayout = require("./DirtLayout")
const DirtNetwork = require("./DirtNetwork")
const DirtSharedService = require("./DirtSharedService")

-- A player may ask for the full dirt state once every this many seconds.
const SNAPSHOT_REQUEST_INTERVAL = 2

const DirtTypes = require("./DirtTypes")
type Vehicle = {
	Id: number,
	Model: Model,
	Field: DirtField.DirtField,
	Layout: buffer,
}

local Module = setmetatable({}, DirtSharedService)

local vehiclesById: { [number]: Vehicle } = {}
local vehiclesByModel: { [Model]: Vehicle } = {}
local nextVehicleId = 1
local requestLimiters: { [Player]: RateLimiter.RateLimiter } = {}
local washedCallbacks: { (Model) -> () } = {}
local random = Random.new()
local flushElapsed = 0

local function encodeState(vehicle: Vehicle): buffer
	return DirtCodec.encodeState(vehicle.Id, vehicle.Field.Kinds, vehicle.Field.Amounts)
end

local function getDirtyParts(model: Model): { BasePart }
	local parts = {}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") and descendant.CanQuery and descendant.Transparency < 1 then
			table.insert(parts, descendant)
		end
	end
	return parts
end

local function addVehicle(instance: Instance)
	if not instance:IsA("Model") or vehiclesByModel[instance] then
		return
	end

	local settings = Module:GetSettings()
	local pivot = instance:GetPivot()
	local cells = DirtLayout.build(getDirtyParts(instance), pivot, settings.CellSize)
	local localCells = table.create(#cells)
	for cellId, cell in cells do
		localCells[cellId] = {
			Position = pivot:PointToObjectSpace(cell.Position),
			Normal = pivot:VectorToObjectSpace(cell.Normal),
		}
	end

	local field = DirtField.new(cells, settings)
	field:Dirty(random)

	local id = nextVehicleId
	nextVehicleId += 1
	local vehicle = {
		Id = id,
		Model = instance,
		Field = field,
		Layout = DirtCodec.encodeLayout(id, localCells),
	}
	vehiclesById[id] = vehicle
	vehiclesByModel[instance] = vehicle
	instance:SetAttribute(Module.VehicleIdAttribute, id)

	DirtNetwork.DirtSnapshot:FireAllClients(vehicle.Layout, encodeState(vehicle))
end

local function removeVehicle(instance: Instance)
	local vehicle: Vehicle? = if instance:IsA("Model") then vehiclesByModel[instance] else nil
	if not vehicle then
		return
	end

	vehiclesById[vehicle.Id] = nil
	vehiclesByModel[vehicle.Model] = nil
end

local function findVehicle(part: BasePart): Vehicle?
	local ancestor = part.Parent
	while ancestor do
		local vehicle: Vehicle? = if ancestor:IsA("Model") then vehiclesByModel[ancestor] else nil
		if vehicle then
			return vehicle
		end
		ancestor = ancestor.Parent
	end
	return nil
end

local function onWashed(vehicle: Vehicle)
	for _, callback in washedCallbacks do
		task.spawn(callback, vehicle.Model)
	end

	task.delay(Module:GetSettings().ResetDelay, function()
		-- The vehicle may have been removed while it waited.
		if vehiclesById[vehicle.Id] ~= vehicle then
			return
		end

		vehicle.Field:Dirty(random)
		DirtNetwork.DirtSnapshot:FireAllClients(nil, encodeState(vehicle))
	end)
end

local function flushChanges()
	debug.profilebegin("DirtServerService:FlushChanges")
	for _, vehicle in vehiclesById do
		local changes = vehicle.Field:TakeChanges()
		if next(changes) then
			DirtNetwork.DirtChanges:FireAllClients(DirtCodec.encodeChanges(vehicle.Id, changes))
		end
	end
	debug.profileend()
end

local function onHeartbeat(deltaTime: number)
	flushElapsed += deltaTime
	if flushElapsed >= 1 / Module:GetSettings().UpdatesPerSecond then
		flushElapsed = 0
		flushChanges()
	end
end

local function onRequestDirt(player: Player)
	local limiter = requestLimiters[player] or RateLimiter.new(1 / SNAPSHOT_REQUEST_INTERVAL, 1)
	requestLimiters[player] = limiter
	if not limiter:TryConsume(os.clock()) then
		return
	end

	for _, vehicle in vehiclesById do
		DirtNetwork.DirtSnapshot:FireClient(player, vehicle.Layout, encodeState(vehicle))
	end
end

--[[
	Cleans the vehicle that part belongs to with one tick of spray. Does
	nothing when part isn't on a vehicle.
]]
function Module:ApplySpray(part: BasePart, spray: DirtTypes.Spray, deltaTime: number)
	local vehicle: Vehicle? = findVehicle(part)
	if not vehicle then
		return
	end

	if vehicle.Field:Clean(spray, deltaTime) then
		onWashed(vehicle)
	end
end

--[[
	Calls callback with the vehicle's model each time a vehicle gets washed.
	The vehicle gets dirty again ResetDelay seconds later.
]]
function Module:OnVehicleWashed(callback: (Model) -> ())
	table.insert(washedCallbacks, callback)
end

--[[
	Returns the fraction of a vehicle's starting dirt that has been removed, or
	nil when the model isn't a dirt vehicle.
]]
function Module:GetCleanFraction(model: Model): number?
	local vehicle: Vehicle? = vehiclesByModel[model]
	return if vehicle then vehicle.Field:GetCleanFraction() else nil
end

function Module:Start()
	local tag = Module:GetVehicleTag()
	CollectionService:GetInstanceAddedSignal(tag):Connect(addVehicle)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(removeVehicle)
	for _, instance in CollectionService:GetTagged(tag) do
		addVehicle(instance)
	end

	DirtNetwork.RequestDirt.OnServerEvent:Connect(onRequestDirt)
	Players.PlayerRemoving:Connect(function(player)
		requestLimiters[player] = nil
	end)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return Module
