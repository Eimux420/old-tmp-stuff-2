--!strict

const NoteCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteCatalog"
)
const NoteRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteRules"
)

const SHOP = "shop"

--[[
	Whether a farm that drives to the village now goes to the shop for the first
	time. Halvor's notes tell it, so nothing more has to be saved.
]]
local function isFirstDrive(story: NoteRules.Story): boolean
	local note, shop = NoteRules.indexOf(story.note), NoteRules.indexOf(SHOP)
	return note ~= nil
		and shop ~= nil
		and note <= shop
		and not story.facts[NoteCatalog.Food]
		and not story.facts[NoteCatalog.bought("battery_std")]
end

return isFirstDrive
