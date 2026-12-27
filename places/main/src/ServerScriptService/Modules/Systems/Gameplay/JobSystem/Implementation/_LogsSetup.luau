--!strict

const Players = game:GetService("Players")

const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

const JobDays = require("../SystemPackage/JobDays")
const JobServerService = require("../SystemPackage/JobServerService")
const JobSharedService = require("../SystemPackage/JobSharedService")
const LogModel = require("./LogModel")
const LogRack = require("./LogRack")
const LogsPaper = require("./LogsPaper")
const LogsRules = require("../SystemPackage/LogsRules")
const LogsServerService = require("../SystemPackage/LogsServerService")

--[[
	Hangs the logs on the job board, and opens the woodpile and the rack for them. The rack
	shows what everybody on this server brought since the morning.
]]
local Module = {}

-- The things are wide, and you stand in front of them.
const REACH = 9
-- From the middle of the pile's lower block to where a new log is until it is in the hands
const BESIDE_PILE = Vector3.new(0, 1.8, -3.5)
-- How far the marks are over the middle of that block and of the rack's bed
const OVER_PILE, OVER_RACK = 5.4, 6

-- The bed of the rack, once the map stands
local rack: BasePart? = nil
local onRack = 0
-- The moment on the clock when Mirja has taken them in
local emptyAt: number? = nil

local function middleOf(model: Instance): BasePart
	assert(model:IsA("Model") and model.PrimaryPart, `{model.Name} has a PrimaryPart`)
	return model.PrimaryPart
end

-- It is in the Terrain, so every device has it, however far away the place is.
local function addMark(place: string, position: Vector3)
	local mark = Instance.new("Attachment")
	mark.Name = `Logs{place}`
	mark:SetAttribute(JobSharedService.PlaceAttribute, place)
	mark:AddTag(JobSharedService.LogsPlaceTag)
	mark.Parent = workspace.Terrain
	mark.WorldPosition = position
end

local function setOnRack(count: number)
	onRack = count
	if rack then
		LogRack.show(rack, count)
	end
end

local function onPaid(_player: Player, jobId: string)
	if jobId == JobSharedService.Logs then
		emptyAt = emptyAt or JobDays.nextMorning()
		setOnRack(onRack + 1)
	end
end

local function openBoard(village: Instance)
	UseServerService:Add({
		Id = JobSharedService.LogsUse,
		At = LogsPaper.hang(middleOf(village:WaitForChild("JobBoard"))),
		Text = `Bring {LogsRules.Count} logs`,
		Note = `{LogsRules.Pay} D each`,
		Reach = REACH,
		WithFullHands = true,
		OnUse = function(player: Player)
			LogsServerService:TakeJob(player, os.time())
		end,
	})
end

local function openPile(map: Instance)
	local heart = middleOf(map:WaitForChild("Woodpile"))
	addMark("Pile", heart.Position + OVER_PILE * Vector3.yAxis)
	UseServerService:Add({
		Id = JobSharedService.PileUse,
		At = heart,
		Text = "Take log",
		Reach = REACH,
		OnUse = function(player: Player)
			LogsServerService:Fetch(player, heart.CFrame * CFrame.new(BESIDE_PILE), os.time())
		end,
	})
end

local function openRack(village: Instance)
	local bed = middleOf(village:WaitForChild("LogRack"))
	rack = bed
	setOnRack(onRack)
	addMark("Rack", bed.Position + OVER_RACK * Vector3.yAxis)
	UseServerService:Add({
		Id = JobSharedService.RackUse,
		At = bed,
		Text = "Put log on the rack",
		Note = `{LogsRules.Pay} D`,
		Reach = REACH,
		WithFullHands = true,
		OnUse = function(player: Player)
			LogsServerService:Bring(player, os.time())
		end,
	})
end

function Module:Init()
	LogsServerService:SetModel(LogModel.new)
	SaveServerService.FarmOpened:Connect(function(_farmId: string, owner: Player)
		LogsServerService:AddPlayer(owner, os.time())
	end)
	SaveServerService.FarmClosed:Connect(function(farmId: string)
		LogsServerService:CloseFarm(farmId)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		LogsServerService:RemovePlayer(player)
	end)
	ItemServerService.Moved:Connect(function(uid: string, _at: string, player: Player?)
		LogsServerService:SeeMoved(uid, player, os.time())
	end)
	JobServerService.Paid:Connect(onPaid)
end

function Module:Start()
	SchedulerSharedService:Every("Logs", 1, function()
		LogsServerService:Update(os.time())
		if emptyAt and ClockSharedService:GetMoment() >= emptyAt then
			emptyAt = nil
			setOnRack(0)
		end
	end)
	task.spawn(function()
		-- The map builds these a moment after the start.
		local map = workspace:WaitForChild("Map")
		local village = map:WaitForChild("Village")
		openBoard(village)
		openRack(village)
		openPile(map)
	end)
end

return Module
