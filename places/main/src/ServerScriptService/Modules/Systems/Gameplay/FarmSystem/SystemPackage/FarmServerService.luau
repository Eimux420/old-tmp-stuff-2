--!strict

const PlotServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

export type Farm = {
	Id: string,
	-- The plot it stands on, from MapCatalog
	PlotId: string,
	-- On the ground in the middle of the plot. It looks the way somebody does who
	-- comes in through the gate.
	Frame: CFrame,
	Model: Instance,
	-- Its vehicles, as in the drawer "vehicles"
	KettuId: string,
	VanId: string,
	-- The engine stand to the part system, where the block is in it
	StandId: string?,
}

--[[
	The farms that stand on this server: where each one is and what is in it.

		FarmServerService.Ready:Connect(function(farmId: string)
			local stove = FarmServerService:Find(farmId, "Stove")
		end)
]]
local Module = {
	-- A farm stands, with its cars and all its things.
	Ready = Signal.new() :: Signal.Signal<string>,
	-- A farm goes. Its buildings, cars and things go right after this, so whoever
	-- put something of their own on the farm takes that away now. SaveServerService
	-- fired FarmSaving before it.
	Gone = Signal.new() :: Signal.Signal<string>,
	-- Somebody let the farm's Kettu down from its blocks, onto its own wheels.
	KettuLowered = Signal.new() :: Signal.Signal<string>,
	-- SetReadyToLower changed something on this farm.
	ReadyToLowerChanged = Signal.new() :: Signal.Signal<string>,
	-- This player got out of the farm's Kettu while its dashboard glowed. It is not
	-- said of somebody who fainted or left the game in the seat.
	LeftGlowingKettu = Signal.new() :: Signal.Signal<string, Player>,
}

-- The game supplies what builds the farms.
export type Keeper = {
	ComeBack: (farmId: string) -> (),
	BringVanHome: (farmId: string) -> boolean,
}

local farms: { [string]: Farm? } = {}
-- The farms whose Kettu stands on its blocks with all four wheels tight
local readyToLower: { [string]: boolean? } = {}
local keeper: Keeper? = nil

function Module:SetKeeper(newKeeper: Keeper)
	keeper = newKeeper
end

--[[
	Takes a farm that stands out of the world and builds it again from its
	record, as if its player had left and come back.
]]
function Module:ComeBack(farmId: string)
	assert(keeper, "FarmServerService:SetKeeper comes before the first farm")
	keeper.ComeBack(farmId)
end

--[[
	Sets the van of a farm back to the farm's gate, with its load. Answers whether
	it could. It stays where it is while somebody sits in it.
]]
function Module:BringVanHome(farmId: string): boolean
	assert(keeper, "FarmServerService:SetKeeper comes before the first farm")
	return keeper.BringVanHome(farmId)
end

--[[
	Says whether a farm's Kettu can come down from its blocks now. The farm system
	calls it.
]]
function Module:SetReadyToLower(farmId: string, isReady: boolean)
	if Module:IsReadyToLower(farmId) ~= isReady then
		readyToLower[farmId] = if isReady then true else nil
		Module.ReadyToLowerChanged:Fire(farmId)
	end
end

function Module:IsReadyToLower(farmId: string): boolean
	return readyToLower[farmId] == true
end

--[[
	Says that a farm stands. The farm system calls it.
]]
function Module:Add(farm: Farm)
	assert(farms[farm.Id] == nil, `the farm {farm.Id} stands already`)
	farms[farm.Id] = farm
	PlotServerService:Build(farm.Id)
	Module.Ready:Fire(farm.Id)
end

--[[
	Says that a farm is gone. The farm system calls it.
]]
function Module:Remove(farmId: string)
	if farms[farmId] then
		farms[farmId] = nil
		Module.Gone:Fire(farmId)
	end
end

function Module:GetFarm(farmId: string): Farm?
	return farms[farmId]
end

function Module:GetFarms(): { Farm }
	local list: { Farm } = {}
	for _, farm in farms :: { [string]: Farm } do
		table.insert(list, farm)
	end
	return list
end

--[[
	The farm that a player plays on: their own, or the one where they are a guest
	(PlotServerService). Its goal is theirs, and what they buy belongs to it. Nil
	while it doesn't stand.
]]
function Module:GetFarmOf(player: Player): Farm?
	return farms[PlotServerService:HomeOf(player)]
end

--[[
	The farm whose save keeps what a player buys or earns for a farm: the one they
	play on. It is their own while that one doesn't stand, and once its owner has
	gone, because nobody saves that farm any more.
]]
function Module:GetKeeperOf(player: Player): string
	local farm = Module:GetFarmOf(player)
	return if farm and not SaveServerService:HasLeft(farm.Id)
		then farm.Id
		else ThingId.farmOfPlayer(player.UserId)
end

--[[
	The model of this name on a farm: House, Barn, Stove, Woodbox, Bed,
	EngineStand, WorkLamp, BoxMotor, BoxBody or BoxSeats.
]]
function Module:Find(farmId: string, name: string): Model?
	local farm = farms[farmId]
	local found = if farm then farm.Model:FindFirstChild(name, true) else nil
	return if found and found:IsA("Model") then found else nil
end

return Module
