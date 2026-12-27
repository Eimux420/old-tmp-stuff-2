--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const SoundClientService = require("../SystemPackage/SoundClientService")
const SoundList = require("./SoundList")

--[[
	A button on the test panel that plays the sounds of the list one after the
	other, and a line that says what is heard now.
]]
local Module = {}

const LOOP = "sound-test"
-- Seconds that one plays which would go on and on
const LOOP_TIME = 5
-- Studs in front of the camera
const AWAY = 5

const ids: { string } = {}
for id, sound in SoundList.Sounds do
	if #sound.Clips > 0 then
		table.insert(ids, id)
	end
end
table.sort(ids)

local index = 0
local presses = 0

local function playNext()
	index = index % #ids + 1
	presses += 1
	local id, press = ids[index], presses
	local camera = workspace.CurrentCamera
	local at = if camera then camera.CFrame * Vector3.new(0, 0, -AWAY) else nil
	SoundClientService:StopLoop(LOOP)
	if SoundList.Sounds[id].Seam then
		SoundClientService:SetLoop(LOOP, id, { At = at, Volume = 1 })
		task.delay(LOOP_TIME, function()
			if press == presses then
				SoundClientService:StopLoop(LOOP)
			end
		end)
	else
		SoundClientService:Play(id, { At = at })
	end
end

local function getLine(): string
	local playing = SoundClientService:GetPlaying()
	local words = if #playing > 0 then table.concat(playing, ", ") else "none"
	return if index > 0
		then `Sounds now: {words}. Sound {index} of {#ids}: {ids[index]}`
		else `Sounds now: {words}`
end

function Module:Init()
	DevToolsClientService:AddLine(getLine)
	DevToolsClientService:AddButton({ Group = "Sound", Text = "Next sound", OnTap = playNext })
end

return Module
