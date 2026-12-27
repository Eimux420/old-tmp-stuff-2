--!strict

const CarDoorClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/CarDoorClientService"
)
const CarDoors = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/CarDoors"
)
const DoorClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorClientService"
)
const DoorLeaf =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorLeaf")
const SoundClientService = require("../SystemPackage/SoundClientService")
const UseSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
)
const followTag = require("./followTag")

--[[
	The doors of the buildings, the bell on the shop's door, the door of the Kettu
	and those of the van.
]]
local Module = {}

const USE = UseSharedService.UseAttributes
const SHOP_DOOR = "shop-door"
-- What the ids of the Kettus' doors begin with
const CAR_DOOR = "^door:"
const SHUT_CAR_DOOR = "Open door"
-- Seconds until a car's door falls into its lock
const CAR_SWING = 0.4

local function onLeaf(leaf: BasePart, isOpening: boolean)
	if isOpening then
		SoundClientService:Play("DoorOpen", { At = leaf.Position })
		if leaf:GetAttribute(USE.Id) == SHOP_DOOR then
			SoundClientService:Play("ShopBell", { At = leaf.Position })
		end
		return
	end
	task.delay(DoorLeaf.SwingTime, function()
		-- Somebody may have opened it again, or it is gone.
		if leaf.Parent and DoorLeaf.getGoal(leaf) == 0 then
			SoundClientService:Play("DoorShut", { At = leaf.Position })
		end
	end)
end

-- For a car's door that begins to open or to shut.
local function onCarDoor(door: BasePart, isShut: () -> boolean)
	if not isShut() then
		SoundClientService:Play("CarDoorOpen", { At = door.Position })
		return
	end
	task.delay(CAR_SWING, function()
		-- Somebody may have opened it again.
		if isShut() then
			SoundClientService:Play("CarDoorShut", { At = door.Position })
		end
	end)
end

-- The words on the button of the Kettu's door say what the door is.
local function followKettuDoor(part: BasePart): (() -> ())?
	local id = part:GetAttribute(USE.Id)
	if not (typeof(id) == "string" and id:find(CAR_DOOR)) then
		return nil
	end
	local function isShut(): boolean
		return part:GetAttribute(USE.Text) == SHUT_CAR_DOOR
	end
	local wasShut = isShut()
	local listener = part:GetAttributeChangedSignal(USE.Text):Connect(function()
		if isShut() ~= wasShut then
			wasShut = isShut()
			onCarDoor(part, isShut)
		end
	end)
	return function()
		listener:Disconnect()
	end
end

function Module:Start()
	DoorClientService.Moved:Connect(onLeaf)
	followTag(UseSharedService.Tag, followKettuDoor)
	CarDoorClientService.Moved:Connect(function(door: Motor6D)
		local leaf = door.Part1
		if leaf then
			onCarDoor(leaf, function()
				return not CarDoors.isOpen(door)
			end)
		end
	end)
end

return Module
