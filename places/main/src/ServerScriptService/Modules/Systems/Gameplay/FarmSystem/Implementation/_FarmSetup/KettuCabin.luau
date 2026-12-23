--!strict

const Players = game:GetService("Players")

const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const KettuSeatSharedService = require("../../SystemPackage/KettuSeatSharedService")
const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const UseSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
)
const buildKettu = require("../buildKettu")

--[[
	The inside of a farm's Kettu: the left door, the seat to sit in, and the
	dashboard that glows once a good battery is tight.
]]
local Module = {}

const SEAT, BATTERY = "seat_d", "battery"
const CHARGE = "chg"
-- Seconds until a loose seat is gone, for a slow device to hear of it
const GET_UP_TIME = 2
-- A press so soon after the door moved comes from somebody who saw it as it was
-- before, such as a second player who wanted to open it too.
const SETTLE = 0.5

export type Cabin = {
	FarmId: string,
	CarUid: string,
	Model: Model,
	-- Nil on a car without its left door
	Door: BasePart?,
	IsDoorOpen: boolean,
	-- When the door last moved, by os.clock
	MovedAt: number,
	-- Whether the door has a button. It has none while it must stay open.
	HasDoorButton: boolean,
	Seat: Seat?,
	-- Who the server let sit down last. A player's device can sit down by itself
	-- in any seat of the map.
	Guest: Humanoid?,
}

local function doorId(cabin: Cabin): string
	return `door:{cabin.CarUid}`
end

local function seatId(cabin: Cabin): string
	return `sit:{cabin.CarUid}`
end

local function setDoor(cabin: Cabin, isOpen: boolean)
	if cabin.IsDoorOpen ~= isOpen then
		cabin.IsDoorOpen = isOpen
		cabin.MovedAt = os.clock()
		buildKettu.turnDoor(cabin.Model, isOpen)
	end
	UseServerService:SetText(doorId(cabin), if isOpen then "Close door" else "Open door")
	PartServerService:Cover(cabin.CarUid, SEAT, cabin.Door ~= nil and not isOpen)
end

local function addDoorButton(cabin: Cabin, door: BasePart)
	cabin.HasDoorButton = true
	UseServerService:Add({
		Id = doorId(cabin),
		At = door,
		Text = if cabin.IsDoorOpen then "Close door" else "Open door",
		WithFullHands = true,
		FarmId = cabin.FarmId,
		OnUse = function()
			if os.clock() - cabin.MovedAt >= SETTLE then
				setDoor(cabin, not cabin.IsDoorOpen)
			end
		end,
	})
end

-- The bolts of the seat are behind the door, so a loose seat keeps it open.
local function updateDoor(cabin: Cabin)
	local door = cabin.Door
	if door == nil then
		return
	end
	local isSeatLoose = PartServerService:PartIn(cabin.CarUid, SEAT) ~= nil
		and not PartServerService:IsTight(cabin.CarUid, SEAT)
	if isSeatLoose then
		cabin.HasDoorButton = false
		UseServerService:Remove(doorId(cabin))
		setDoor(cabin, true)
	elseif not cabin.HasDoorButton then
		addDoorButton(cabin, door)
	end
end

local function sitDown(cabin: Cabin, player: Player, seat: Seat)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if
		humanoid
		and humanoid.Health > 0
		and not humanoid.Sit
		and seat.Occupant == nil
		and not PartServerService:IsCarrying(player)
	then
		cabin.Guest = humanoid
		seat:Sit(humanoid)
	end
end

-- A character without a player is the server's own, so nobody has to let it in.
local function isLetIn(cabin: Cabin, occupant: Humanoid): boolean
	local character = occupant:FindFirstAncestorOfClass("Model")
	return cabin.Guest == occupant
		or character == nil
		or Players:GetPlayerFromCharacter(character) == nil
end

-- A seat that loses somebody in the same step in which they sat down never takes
-- anybody again, so this waits for the next one.
local function throwOut(seat: Seat, occupant: Humanoid)
	task.delay(0, function()
		local hold = seat:FindFirstChild("SeatWeld")
		if hold and seat.Occupant == occupant then
			hold:Destroy()
		end
	end)
end

local function addSeatButton(cabin: Cabin, seat: Seat)
	UseServerService:Add({
		Id = seatId(cabin),
		At = seat,
		Text = "Sit down",
		FarmId = cabin.FarmId,
		OnUse = function(player: Player)
			sitDown(cabin, player, seat)
		end,
	})
end

-- The seat has no button while somebody sits in it, and keeps nobody whom the
-- server did not let in.
local function onOccupant(cabin: Cabin, seat: Seat)
	-- A seat that got loose, or that went with its car, has no button any more.
	if cabin.Seat ~= seat or not seat:IsDescendantOf(workspace) then
		return
	end
	local occupant = seat.Occupant
	if occupant == nil then
		cabin.Guest = nil
		if not seat:HasTag(UseSharedService.Tag) then
			addSeatButton(cabin, seat)
		end
	elseif isLetIn(cabin, occupant) then
		UseServerService:Remove(seatId(cabin))
	else
		throwOut(seat, occupant)
	end
end

-- Takes a seat away. Whoever sits in it gets up first: their device puts them
-- beside the car, and needs the seat to know which car.
local function getUp(seat: Seat)
	local hold = seat:FindFirstChild("SeatWeld")
	if hold then
		hold:Destroy()
	end
	task.delay(GET_UP_TIME, function()
		seat:Destroy()
	end)
end

local function updateSeat(cabin: Cabin)
	local isTight = PartServerService:IsTight(cabin.CarUid, SEAT)
	local old = cabin.Seat
	if old and not isTight then
		cabin.Seat = nil
		UseServerService:Remove(seatId(cabin))
		getUp(old)
	elseif isTight and old == nil then
		local seat = buildKettu.addSeat(cabin.Model)
		seat:AddTag(KettuSeatSharedService.Tag)
		cabin.Seat = seat
		addSeatButton(cabin, seat)
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			onOccupant(cabin, seat)
		end)
	end
end

-- Whether the battery in the car gives any current.
local function hasPower(cabin: Cabin): boolean
	local uid = PartServerService:PartIn(cabin.CarUid, BATTERY)
	local record = if uid then ItemServerService:Read(uid) else nil
	if record == nil or not PartServerService:IsTight(cabin.CarUid, BATTERY) then
		return false
	end
	local ofType = PartValues.ByType[record.t]
	local value = if ofType then ofType[CHARGE] else nil
	local saved = if record.x then record.x[CHARGE] else nil
	local charge = saved or (if value then value.Default else nil) or 0
	return record.c > 0 and charge > 0
end

--[[
	Brings the cabin up to date with the parts that are in the car.
]]
function Module.update(cabin: Cabin)
	updateDoor(cabin)
	updateSeat(cabin)
	buildKettu.setGlow(cabin.Model, hasPower(cabin))
end

--[[
	Takes the cabin of a car into use that PartServerService knows already.
]]
function Module.put(farmId: string, carUid: string, model: Model): Cabin
	local door = model:FindFirstChild(buildKettu.Door)
	local cabin: Cabin = {
		FarmId = farmId,
		CarUid = carUid,
		Model = model,
		Door = if door and door:IsA("BasePart") then door else nil,
		IsDoorOpen = false,
		MovedAt = -math.huge,
		HasDoorButton = false,
		Seat = nil,
		Guest = nil,
	}
	setDoor(cabin, false)
	Module.update(cabin)
	return cabin
end

return Module
