--!strict

const Players = game:GetService("Players")

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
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

const JobServerService = require("../SystemPackage/JobServerService")
const JobSharedService = require("../SystemPackage/JobSharedService")
const JobTest = require("./JobTest")
const JobsDrawer = require("./JobsDrawer")
const LettersRules = require("../SystemPackage/LettersRules")

--[[
	Hangs the letters on the job board beside Mirja's door, and finds the village's
	mailboxes.
]]
local Module = {}

-- The board is wide, and you stand in front of it.
const BOARD_REACH = 9

local function middleOf(model: Instance): BasePart
	assert(model:IsA("Model") and model.PrimaryPart, `{model.Name} has a PrimaryPart`)
	return model.PrimaryPart
end

local function addMailbox(house: number, position: Vector3)
	JobServerService:AddMailbox(house, position)
	local mark = Instance.new("Attachment")
	mark.Name = `Mailbox{house}`
	mark:SetAttribute(JobSharedService.HouseAttribute, house)
	mark:AddTag(JobSharedService.MailboxTag)
	mark.Parent = workspace.Terrain
	mark.WorldPosition = position
end

function Module:Init()
	JobServerService:Use(JobsDrawer)
	NetServerService:On("Job", function(player: Player, jobId: string, action: string)
		local house = JobSharedService.houseOf(action)
		if jobId == JobSharedService.Letters and house then
			JobServerService:Post(player, house, os.time())
		end
	end)
	DevToolsServerService:On(JobTest.NewWork.Command, function(player: Player)
		JobServerService:BringBack(player)
	end)
	DevToolsServerService:On(JobTest.LettersDone.Command, function(player: Player)
		JobServerService:FinishLetters(player, os.time())
	end)
	SaveServerService.FarmOpened:Connect(function(_farmId: string, owner: Player)
		JobServerService:AddPlayer(owner, os.time())
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		JobServerService:RemovePlayer(player)
	end)
end

function Module:Start()
	SchedulerSharedService:Every("Jobs", 1, function()
		JobServerService:Update(os.time())
	end)
	task.spawn(function()
		-- The map builds the village a moment after the start.
		local village = workspace:WaitForChild("Map"):WaitForChild("Village")
		for house = 1, Jobs.Starter.Letters do
			addMailbox(house, middleOf(village:WaitForChild(`Mailbox{house}`)).Position)
		end
		UseServerService:Add({
			Id = JobSharedService.BoardUse,
			At = middleOf(village:WaitForChild("JobBoard")),
			Text = `Take {Jobs.Starter.Letters} letters`,
			Note = `{LettersRules.Pay} D`,
			Reach = BOARD_REACH,
			WithFullHands = true,
			OnUse = function(player: Player)
				JobServerService:TakeLetters(player, os.time())
			end,
		})
	end)
end

return Module
