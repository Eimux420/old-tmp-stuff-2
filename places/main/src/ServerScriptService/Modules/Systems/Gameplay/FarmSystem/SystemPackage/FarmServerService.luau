--!strict

const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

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
	-- A farm is no longer there.
	Gone = Signal.new() :: Signal.Signal<string>,
	-- The farm, the door ("House" or "Barn") and whether it is open now
	DoorMoved = Signal.new() :: Signal.Signal<string, string, boolean>,
}

local farms: { [string]: Farm? } = {}

--[[
	Says that a farm stands. The farm system calls it.
]]
function Module:Add(farm: Farm)
	assert(farms[farm.Id] == nil, `the farm {farm.Id} stands already`)
	farms[farm.Id] = farm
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
	The model of this name on a farm: House, Barn, Stove, Woodbox, Bed,
	EngineStand, WorkLamp, BoxMotor, BoxBody or BoxSeats.
]]
function Module:Find(farmId: string, name: string): Model?
	local farm = farms[farmId]
	local found = if farm then farm.Model:FindFirstChild(name, true) else nil
	return if found and found:IsA("Model") then found else nil
end

return Module
