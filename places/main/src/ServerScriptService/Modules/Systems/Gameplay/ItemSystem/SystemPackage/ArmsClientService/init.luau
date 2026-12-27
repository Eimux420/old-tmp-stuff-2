--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)

const Arms = require("@self/_Arms")
const ItemSharedService = require("./ItemSharedService")
const OwnView = require("@self/_OwnView")

--[[
	Puts the hands of everybody on what they carry. Each device does it for all the
	players around it, from what the server says that they hold. The server itself
	knows nothing of arms.
]]
local Module = {}

-- Times a second the device looks who carries what.
const LOOK_HZ = 10
const IN_HANDS = "hands"

local armsOf: { [Player]: Arms.Arms } = {}

local function holderOf(thing: Instance): Player?
	local at = thing:GetAttribute("At")
	-- Most things lie around, so they don't need the whole of read.
	if typeof(at) ~= "string" or string.sub(at, 1, #IN_HANDS) ~= IN_HANDS then
		return nil
	end
	local place = Places.read(at)
	local userId = if place and place.Kind == IN_HANDS then tonumber(place.Holder) else nil
	return if userId then Players:GetPlayerByUserId(userId) else nil
end

local function letGo(player: Player)
	local arms = armsOf[player]
	if arms then
		armsOf[player] = nil
		if player == Players.LocalPlayer then
			OwnView:Watch(nil)
		end
		arms:Destroy()
	end
end

local function hold(player: Player, thing: Model)
	local character = player.Character
	local arms = armsOf[player]
	if arms and character and arms:Holds(character, thing) then
		return
	end
	letGo(player)
	local new = if character then Arms.new(character, thing) else nil
	if new then
		armsOf[player] = new
		if player == Players.LocalPlayer then
			OwnView:Watch(new)
		else
			new:BringNear()
		end
	end
end

local function look()
	debug.profilebegin("ArmsLook")
	local carrying: { [Player]: boolean? } = {}
	for _, thing in CollectionService:GetTagged(ItemSharedService.Tag) do
		local player = holderOf(thing)
		if player and thing:IsA("Model") and thing:IsDescendantOf(workspace) then
			carrying[player] = true
			hold(player, thing)
		end
	end
	for player in armsOf do
		if not carrying[player] then
			letGo(player)
		end
	end
	debug.profileend()
end

function Module:Start()
	SchedulerSharedService:Every("ArmsLook", LOOK_HZ, look)
end

return Module
