--!strict

const Players = game:GetService("Players")

const NoteRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteRules"
)
const SoundClientService = require("../SystemPackage/SoundClientService")
const StorySharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/StorySharedService"
)

--[[
	A short tune when a goal is done, which is when Halvor's next note comes. It
	is ours: four notes that go up, all from one recording of one bell.
]]
local Module = {}

-- When each note comes, in seconds, and how many half tones it is above the
-- first
const TUNE = {
	{ At = 0, Up = 0 },
	{ At = 0.16, Up = 5 },
	{ At = 0.32, Up = 9 },
	{ At = 0.56, Up = 12 },
}

local function play()
	for _, note in TUNE do
		task.delay(note.At, function()
			SoundClientService:Play("GoalNote", { Pitch = 2 ^ (note.Up / 12) })
		end)
	end
end

local function indexNow(): number?
	local id = Players.LocalPlayer:GetAttribute(StorySharedService.NoteAttribute)
	return if typeof(id) == "string" then NoteRules.indexOf(id) else nil
end

function Module:Start()
	local last = indexNow()
	Players.LocalPlayer
		:GetAttributeChangedSignal(StorySharedService.NoteAttribute)
		:Connect(function()
			local now = indexNow()
			-- The first note comes with the farm, and is nobody's work.
			if last and now and now > last then
				play()
			end
			last = now
		end)
end

return Module
