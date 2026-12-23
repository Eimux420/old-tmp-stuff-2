--!strict

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const VehicleServerService = require("../SystemPackage/VehicleServerService")

--[[
	The bell on a post at every farm's gate that brings the farm's van home. It
	only has its button while the van is away. Later Bengt brings the van with his
	tow truck.
]]
local Module = {}

-- On the farm's frame, beside the place where players start
const PLACE = Vector3.new(-9, 0, 133)
const POST_SIZE = Vector3.new(0.6, 5, 0.6)
const SIGN_SIZE = Vector3.new(2.6, 1.2, 0.25)
const WOOD = Color3.fromRGB(92, 70, 52)
const SIGN = Color3.fromRGB(196, 152, 52)
-- Studs from the bell from which on the van is away. The whole yard is nearer.
const AWAY = 260
const LOOKS_HZ = 1
const FREE = "Bring the van home"
const TAKEN = "Somebody sits in it"
const ID = "van-home-"
const SEARCH = 60

type Bell = { FarmId: string, Model: Model, Sign: Part, IsOn: boolean }

const bells: { [string]: Bell? } = {}

local function newPart(
	model: Model,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = frame
	part.Color = colour
	part.Material = Enum.Material.Wood
	part.Anchored = true
	part.Parent = model
	return part
end

local function findGround(place: Vector3): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }
	local hit =
		workspace:Raycast(place + SEARCH * Vector3.yAxis, -2 * SEARCH * Vector3.yAxis, params)
	return if hit then hit.Position else place
end

local function addBell(farmId: string)
	local farm = FarmServerService:GetFarm(farmId)
	if farm == nil or bells[farmId] then
		return
	end
	local ground = findGround(farm.Frame:PointToWorldSpace(PLACE))
	-- The sign looks at whoever comes in through the gate.
	local foot = farm.Frame.Rotation + ground
	local model = Instance.new("Model")
	model.Name = "VanBell"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local height = POST_SIZE.Y / 2
	newPart(model, "Post", POST_SIZE, foot * CFrame.new(0, height, 0), WOOD)
	local sign = newPart(model, "Sign", SIGN_SIZE, foot * CFrame.new(0, 4.2, 0.4), SIGN)
	model.Parent = workspace
	bells[farmId] = { FarmId = farmId, Model = model, Sign = sign, IsOn = false }
end

local function removeBell(farmId: string)
	local bell = bells[farmId]
	if bell then
		bells[farmId] = nil
		UseServerService:Remove(ID .. farmId)
		bell.Model:Destroy()
	end
end

local function findVan(farmId: string): Model?
	local farm = FarmServerService:GetFarm(farmId)
	return if farm then VehicleServerService:Find(farm.VanId) else nil
end

local function isTaken(van: Model): boolean
	for _, seat in van:GetChildren() do
		if seat:IsA("Seat") and seat.Occupant then
			return true
		end
	end
	return false
end

local function lookAt(bell: Bell)
	local van = findVan(bell.FarmId)
	local isAway = van ~= nil and (van:GetPivot().Position - bell.Sign.Position).Magnitude > AWAY
	local id = ID .. bell.FarmId
	if isAway and not bell.IsOn then
		UseServerService:Add({
			Id = id,
			At = bell.Sign,
			Text = FREE,
			FarmId = bell.FarmId,
			OnUse = function()
				if FarmServerService:BringVanHome(bell.FarmId) then
					lookAt(bell)
				end
			end,
		})
	elseif not isAway and bell.IsOn then
		UseServerService:Remove(id)
	end
	bell.IsOn = isAway
	if isAway and van then
		UseServerService:SetText(id, FREE, if isTaken(van) then TAKEN else nil)
	end
end

function Module:Init()
	FarmServerService.Ready:Connect(addBell)
	FarmServerService.Gone:Connect(removeBell)
end

function Module:Start()
	SchedulerSharedService:Every("VanBells", LOOKS_HZ, function()
		for _, bell in bells :: { [string]: Bell } do
			lookAt(bell)
		end
	end)
end

return Module
