--!strict

const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)

const SENT_OUT = "Sorry, your farm could not be set up. Please join again."

--[[
	Builds a farm. When that goes wrong, its owner has to leave: a farm that never
	gets ready would keep everybody on this server waiting, and the plot with it.
	Once the owner is gone, the farm closes at once, without the time that others
	stay, and the next one gets the plot.

	What the farm keeps is safe. What was not put out yet stays in its record.
]]
return function(farmId: string, owner: Player?, build: () -> ())
	local isBuilt, problem = pcall(build :: () -> ...any)
	if isBuilt then
		return
	end
	warn(`[Farm] The farm {farmId} could not be built: {problem}`)
	SaveServerService:SkipStay(farmId)
	if owner then
		owner:Kick(SENT_OUT)
	end
end
