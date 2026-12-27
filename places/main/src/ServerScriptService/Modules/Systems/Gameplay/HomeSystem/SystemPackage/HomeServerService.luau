--!strict

const ClockRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockRules"
)
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const HouseRules = require("./HouseRules")
const BarnRules = require("./BarnRules")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

--[[
	The air, the stove and the woodbox of every farm that stands. Nothing of it
	is saved: a farm that comes back is cold, and its woodbox is full.
]]
local Module = {}

-- Somebody lit a stove that was out: the farm, and who did it.
Module.StoveLit = Signal.new() :: Signal.Signal<string, Player>
-- The fire or the woodbox of a farm is different from before.
Module.Changed = Signal.new() :: Signal.Signal<string>

type Doors = { IsHouseOpen: () -> boolean, IsBarnOpen: () -> boolean }
type Home = { House: HouseRules.House, Barn: number, Doors: Doors }

-- When the new logs are there
const MORNING = 6

const homes: { [string]: Home? } = {}
local morning = 0

-- Counts the mornings since the server opened.
local function countMornings(): number
	local now = ClockRules.read(ClockSharedService:GetMoment())
	return if now.Hour >= MORNING then now.Day else now.Day - 1
end

local function setHouse(farmId: string, home: Home, house: HouseRules.House)
	local old = home.House
	home.House = house
	if house.Logs ~= old.Logs or HouseRules.isBurning(house) ~= HouseRules.isBurning(old) then
		Module.Changed:Fire(farmId)
	end
end

--[[
	Takes the house and the barn of a farm into use, cold. The doors say whether
	they are open now.
]]
function Module:Open(farmId: string, doors: Doors)
	homes[farmId] = {
		House = HouseRules.new(),
		Barn = BarnRules.new(ClockSharedService:GetAir()),
		Doors = doors,
	}
end

function Module:Close(farmId: string)
	homes[farmId] = nil
end

--[[
	The room of a farm's house, or nil for a farm that isn't there.
]]
function Module:GetHouse(farmId: string): HouseRules.House?
	local home = homes[farmId]
	return if home then home.House else nil
end

-- °C in a farm's barn
function Module:GetBarn(farmId: string): number?
	local home = homes[farmId]
	return if home then home.Barn else nil
end

--[[
	Puts one log from the woodbox into the stove, which lights it. It answers
	why not, in words for the player, or nil when the log is in.
]]
function Module:AddLog(player: Player, farmId: string): string?
	local home = homes[farmId]
	if home == nil then
		return "There is no stove here."
	end
	local wasBurning = HouseRules.isBurning(home.House)
	local answer = HouseRules.addLog(home.House)
	if answer.House then
		setHouse(farmId, home, answer.House)
		if not wasBurning then
			Module.StoveLit:Fire(farmId, player)
		end
	end
	return answer.No
end

-- outside is how warm the air is there, in °C.
local function step(outside: number, seconds: number)
	for farmId, home in homes :: { [string]: Home } do
		local doors = home.Doors
		setHouse(farmId, home, HouseRules.step(home.House, outside, doors.IsHouseOpen(), seconds))
		home.Barn = BarnRules.step(home.Barn, outside, doors.IsBarnOpen(), seconds)
	end
end

--[[
	Moves every farm by so many seconds.
]]
function Module:Update(seconds: number)
	step(ClockSharedService:GetAir(), seconds)
	local mornings = countMornings()
	if mornings > morning then
		for farmId, home in homes :: { [string]: Home } do
			setHouse(farmId, home, HouseRules.refill(home.House))
		end
	end
	morning = mornings
end

--[[
	Moves every farm at once from one moment to another, such as through a night that
	everybody slept. It answers how warm each house was, in °C, second by second. The new
	logs come with the next Update, once the clock shows the morning.
]]
function Module:PassTime(from: number, to: number): { [string]: { number } }
	local airs: { [string]: { number } } = {}
	for farmId in homes do
		airs[farmId] = {}
	end
	for second = 1, ClockRules.secondsBetween(from, to) // 1 do
		step(ClockRules.airAt(ClockRules.after(from, second)), 1)
		for farmId, home in homes :: { [string]: Home } do
			table.insert(airs[farmId], home.House.Air)
		end
	end
	return airs
end

function Module:Init()
	morning = countMornings()
	SchedulerSharedService:Every("Homes", 1, function(dt: number)
		Module:Update(dt)
	end)
end

return Module
