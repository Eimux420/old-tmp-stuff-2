--!strict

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
	The doors of the buildings, the bell on the shop's door, and the door of the
	Kettu.
]]
local Module = {}

const USE = UseSharedService.UseAttributes
const SHOP_DOOR = "shop-door"
-- What the ids of the Kettus' doors begin with
const CAR_DOOR = "^door:"
const SHUT_CAR_DOOR = "Open door"
-- Seconds until the Kettu's door falls into its lock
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

-- The words on the door's button say what the door is.
local function followCarDoor(part: BasePart): (() -> ())?
	local id = part:GetAttribute(USE.Id)
	if not (typeof(id) == "string" and id:find(CAR_DOOR)) then
		return nil
	end
	local wasShut = part:GetAttribute(USE.Text) == SHUT_CAR_DOOR
	local listener = part:GetAttributeChangedSignal(USE.Text):Connect(function()
		local isShut = part:GetAttribute(USE.Text) == SHUT_CAR_DOOR
		if isShut == wasShut then
			return
		end
		wasShut = isShut
		if isShut then
			task.delay(CAR_SWING, function()
				SoundClientService:Play("CarDoorShut", { At = part.Position })
			end)
		else
			SoundClientService:Play("CarDoorOpen", { At = part.Position })
		end
	end)
	return function()
		listener:Disconnect()
	end
end

function Module:Start()
	DoorClientService.Moved:Connect(onLeaf)
	followTag(UseSharedService.Tag, followCarDoor)
end

return Module
