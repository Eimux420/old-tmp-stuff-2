--!strict

const TweenService = game:GetService("TweenService")

const FarmServerService = require("../../SystemPackage/FarmServerService")
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const KettuCabin = require("./KettuCabin")
const Permissions = require("@game/ServerScriptService/Modules/Utilities/Permissions")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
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
	Cabin: KettuCabin.Cabin,
	-- What the button to let it down floats over, while it can come down
	Handle: Attachment?,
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

-- A wheel of another farm goes home with that farm, so the car can't stand on it.
local function canLower(kettu: Kettu): boolean
	local spec = kettu.Spec
	if not isOnBlocks(spec.Record) then
		return false
	end
	for _, slotId in WHEELS do
		local uid = PartServerService:PartIn(spec.Record.v, slotId)
		if
			uid == nil
			or ThingId.farmOf(uid) ~= spec.FarmId
			or not PartServerService:IsTight(spec.Record.v, slotId)
		then
			return false
		end
	end
	return true
end

local function hideButton(kettu: Kettu)
	local handle = kettu.Handle
	if handle then
		kettu.Handle = nil
		FarmServerService:SetReadyToLower(kettu.Spec.FarmId, false)
		UseServerService:Remove(useId(kettu))
		handle:Destroy()
	end
end

local function lower(kettu: Kettu)
	if not canLower(kettu) then
		return
	end
	local spec = kettu.Spec
	spec.Record.x[ON_BLOCKS] = 0
	hideButton(kettu)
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
	if not canLower(kettu) then
		hideButton(kettu)
		return
	elseif kettu.Handle then
		return
	end
	local farmId = kettu.Spec.FarmId
	local handle = Instance.new("Attachment")
	handle.Name = "Handle"
	handle.Position = HANDLE
	handle.Parent = kettu.Root
	kettu.Handle = handle
	FarmServerService:SetReadyToLower(farmId, true)
	UseServerService:Add({
		Id = useId(kettu),
		At = handle,
		Text = "Lower the car",
		-- Seconds, because it can't be taken back.
		Hold = 3,
		FarmId = farmId,
		OnUse = function(player: Player)
			-- For the same reason it needs more than the right to use things.
			local isAllowed, why = Permissions:May(player, "Fit", farmId)
			if isAllowed then
				lower(kettu)
			elseif why then
				HudServerService:Refuse(player, why)
			end
		end,
	})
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
	for _, slotId in WHEELS do
		-- A wheel that is gone for any reason leaves the car without a leg.
		if not spec.Fitted[slotId] then
			spec.Record.x[ON_BLOCKS] = 1
		end
	end
	local carUid, onBlocks = spec.Record.v, isOnBlocks(spec.Record)
	local model = buildKettu.build(spec.Place, builtIn, onBlocks)
	local root = model.PrimaryPart :: BasePart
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
		Cabin = KettuCabin.put(spec.FarmId, carUid, model),
		StopListening = PartServerService.SlotChanged:Connect(function(changedUid: string)
			if changedUid == carUid then
				update(kettu)
				KettuCabin.update(kettu.Cabin)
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
	hideButton(kettu)
	PartServerService:RemoveCar(kettu.Spec.Record.v)
	kettu.Model:Destroy()
end

return Module
