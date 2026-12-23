--!strict

const TweenService = game:GetService("TweenService")

const FarmServerService = require("../../SystemPackage/FarmServerService")
const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const buildKettu = require("../buildKettu")

--[[
	A farm's own Kettu in the barn: it stands on its blocks until its four wheels
	are tight and somebody lets it down. Its record says which of the two it is.
]]
local Module = {}

export type Spec = {
	FarmId: string,
	Record: Types.VehicleRecord,
	-- On the floor under its middle
	Place: CFrame,
	-- The slots that have a part on the day it is built
	Fitted: { [string]: boolean },
	Parent: Instance,
}

type Kettu = {
	Spec: Spec,
	Model: Model,
	Root: BasePart,
	-- What the button to let it down floats over
	Handle: Attachment,
	CanLower: boolean,
	StopListening: () -> (),
}

const WHEELS = { "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr" }
-- Saved: 1 on its blocks, 0 once it is down (Shared/Data/PartValues)
const ON_BLOCKS = "blk"
-- In front of the car's nose, seen from its PrimaryPart
const HANDLE = Vector3.new(0, 1.6, -7.2)
const DOWN = TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

const kettus: { [string]: Kettu? } = {}

local function useId(kettu: Kettu): string
	return `lower:{kettu.Spec.Record.v}`
end

local function isOnBlocks(record: Types.VehicleRecord): boolean
	return record.x[ON_BLOCKS] ~= 0
end

local function canLower(kettu: Kettu): boolean
	if not isOnBlocks(kettu.Spec.Record) then
		return false
	end
	for _, slotId in WHEELS do
		if not PartServerService:IsTight(kettu.Spec.Record.v, slotId) then
			return false
		end
	end
	return true
end

local function lower(kettu: Kettu)
	if not canLower(kettu) then
		return
	end
	local spec = kettu.Spec
	spec.Record.x[ON_BLOCKS] = 0
	kettu.CanLower = false
	UseServerService:Remove(useId(kettu))
	PartServerService:HoldParts(spec.Record.v, WHEELS)
	local blocks = kettu.Model:FindFirstChild(buildKettu.Blocks)
	if blocks then
		blocks:Destroy()
	end
	-- Everything on the car follows its PrimaryPart. It happens once in a farm's
	-- life, so the server may move it.
	local goal = { CFrame = buildKettu.rootAt(spec.Place, false) }
	TweenService:Create(kettu.Root, DOWN, goal):Play()
	FarmServerService.KettuLowered:Fire(spec.FarmId)
end

-- Has the button there exactly while the car can come down.
local function update(kettu: Kettu)
	local can = canLower(kettu)
	if can == kettu.CanLower then
		return
	end
	kettu.CanLower = can
	if can then
		UseServerService:Add({
			Id = useId(kettu),
			At = kettu.Handle,
			Text = "Lower the car",
			FarmId = kettu.Spec.FarmId,
			OnUse = function()
				lower(kettu)
			end,
		})
	else
		UseServerService:Remove(useId(kettu))
	end
end

--[[
	Builds the Kettu of a farm, with the parts that are fitted on it.
]]
function Module.put(spec: Spec)
	local builtIn: { string } = {}
	for slotId in spec.Fitted do
		if not buildKettu.hasPlaceFor(slotId) then
			table.insert(builtIn, slotId)
		end
	end
	local carUid, onBlocks = spec.Record.v, isOnBlocks(spec.Record)
	local model = buildKettu.build(spec.Place, builtIn, onBlocks)
	local root = model.PrimaryPart :: BasePart
	local handle = Instance.new("Attachment")
	handle.Name = "Handle"
	handle.Position = HANDLE
	handle.Parent = root
	model.Parent = spec.Parent
	PartServerService:AddCar(carUid, model, builtIn)
	if not onBlocks then
		PartServerService:HoldParts(carUid, WHEELS)
	end

	local kettu: Kettu
	kettu = {
		Spec = spec,
		Model = model,
		Root = root,
		Handle = handle,
		CanLower = false,
		StopListening = PartServerService.SlotChanged:Connect(function(changedUid: string)
			if changedUid == carUid then
				update(kettu)
			end
		end),
	}
	kettus[spec.FarmId] = kettu
	update(kettu)
end

--[[
	Takes the Kettu of a farm out of the world, and forgets it. The things on it
	are ItemSystem's, and go first.
]]
function Module.takeAway(farmId: string)
	local kettu = kettus[farmId]
	if kettu == nil then
		return
	end
	kettus[farmId] = nil
	kettu.StopListening()
	UseServerService:Remove(useId(kettu))
	PartServerService:RemoveCar(kettu.Spec.Record.v)
	kettu.Model:Destroy()
end

return Module
