--!strict

const CollectionService = game:GetService("CollectionService")

const DirtCodec = require("./DirtCodec")
const DirtNetwork = require("./DirtNetwork")
const DirtSharedService = require("./DirtSharedService")
const DirtTypes = require("./DirtTypes")

-- Studs between a surface and the splat's center, so splats never sink into
-- the surface they sit on.
const SURFACE_OFFSET = 0.04

type Cell = DirtTypes.Cell
type DirtKind = DirtTypes.DirtKind

--[[
	The dirt the server last sent for one vehicle. Splats exist only while the
	vehicle's model is on this client.
]]
type ClientVehicle = {
	Cells: { Cell },
	Kinds: { DirtKind },
	Amounts: { number },
	Folder: Folder?,
	Decals: { Decal },
}

local Module = setmetatable({}, DirtSharedService)

local vehiclesById: { [number]: ClientVehicle? } = {}

local function findVehicleModel(vehicleId: number): Model?
	for _, instance in CollectionService:GetTagged(Module:GetVehicleTag()) do
		if
			instance:IsA("Model")
			and instance:GetAttribute(Module.VehicleIdAttribute) == vehicleId
		then
			return instance
		end
	end
	return nil
end

local function paintSplats(vehicle: ClientVehicle)
	local settings = Module:GetSettings()
	for cellId, decal in vehicle.Decals do
		decal.Color3 = if vehicle.Kinds[cellId] == "Mud"
			then settings.Mud.Color
			else settings.Dust.Color
		decal.Transparency = 1 - vehicle.Amounts[cellId]
	end
end

local function destroySplats(vehicle: ClientVehicle)
	if vehicle.Folder then
		vehicle.Folder:Destroy()
	end
	vehicle.Folder = nil
	vehicle.Decals = {}
end

--[[
	Places one splat per cell, positioned from the model's pivot, which
	replicates with the model even before its parts stream in.
]]
local function buildSplats(vehicleId: number, vehicle: ClientVehicle, model: Model)
	debug.profilebegin("DirtClientService:BuildSplats")
	local settings = Module:GetSettings()
	local splatWidth = settings.CellSize * settings.SplatScale
	local pivot = model:GetPivot()
	-- The same seed gives every rebuild the same splat rotations.
	local spin = Random.new(vehicleId)

	local folder = Instance.new("Folder")
	folder.Name = `DirtSplats{vehicleId}`

	local decals = table.create(#vehicle.Cells)
	for cellId, cell in vehicle.Cells do
		local normal = pivot:VectorToWorldSpace(cell.Normal)
		local position = pivot:PointToWorldSpace(cell.Position) + normal * SURFACE_OFFSET
		local reference = if math.abs(normal.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
		local tangent = normal:Cross(reference).Unit

		local splat = DirtTypes.DirtSplat:Clone()
		splat.Size = Vector3.new(splatWidth, splat.Size.Y, splatWidth)
		splat.CFrame = CFrame.fromMatrix(position, tangent, normal)
			* CFrame.Angles(0, spin:NextNumber(0, 2 * math.pi), 0)
		splat.Parent = folder
		decals[cellId] = splat:FindFirstChildOfClass("Decal") :: Decal
	end

	vehicle.Folder = folder
	vehicle.Decals = decals
	paintSplats(vehicle)
	folder.Parent = workspace
	debug.profileend()
end

local function tryBuildSplats(vehicleId: number)
	local vehicle = vehiclesById[vehicleId]
	if not vehicle or vehicle.Folder then
		return
	end

	local model = findVehicleModel(vehicleId)
	if model then
		buildSplats(vehicleId, vehicle, model)
	end
end

local function onSnapshot(layoutData: buffer?, stateData: buffer)
	local vehicleId, kinds, amounts = DirtCodec.decodeState(stateData)
	local vehicle = vehiclesById[vehicleId]

	if layoutData then
		if vehicle then
			destroySplats(vehicle)
		end
		local _, cells = DirtCodec.decodeLayout(layoutData)
		vehiclesById[vehicleId] = {
			Cells = cells,
			Kinds = kinds,
			Amounts = amounts,
			Folder = nil,
			Decals = {},
		}
		tryBuildSplats(vehicleId)
		return
	end

	if vehicle then
		vehicle.Kinds = kinds
		vehicle.Amounts = amounts
		paintSplats(vehicle)
	end
end

local function onChanges(data: buffer)
	local vehicleId, changes = DirtCodec.decodeChanges(data)
	local vehicle = vehiclesById[vehicleId]
	if not vehicle then
		return
	end

	for cellId, amount in changes do
		vehicle.Amounts[cellId] = amount
		local decal = vehicle.Decals[cellId]
		if decal then
			decal.Transparency = 1 - amount
		end
	end
end

local function onVehicleAdded(instance: Instance)
	local vehicleId = instance:GetAttribute(Module.VehicleIdAttribute)
	if typeof(vehicleId) == "number" then
		tryBuildSplats(vehicleId)
	end
end

local function onVehicleRemoved(instance: Instance)
	local vehicleId = instance:GetAttribute(Module.VehicleIdAttribute)
	local vehicle = if typeof(vehicleId) == "number" then vehiclesById[vehicleId] else nil
	if vehicle then
		destroySplats(vehicle)
	end
end

function Module:Start()
	local tag = Module:GetVehicleTag()
	CollectionService:GetInstanceAddedSignal(tag):Connect(onVehicleAdded)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(onVehicleRemoved)

	DirtNetwork.DirtSnapshot.OnClientEvent:Connect(onSnapshot)
	DirtNetwork.DirtChanges.OnClientEvent:Connect(onChanges)
	DirtNetwork.RequestDirt:FireServer()
end

return Module
