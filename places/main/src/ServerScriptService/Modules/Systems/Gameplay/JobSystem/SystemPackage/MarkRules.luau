--!strict

const JobSharedService = require("./JobSharedService")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")

--[[
	Until when a mailbox has its yellow mark. Where that stands is up to Shared/Look/MarkPlace.
]]
local Module = {}

--[[
	What a mailbox shows to somebody this many studs away: the button to post, or
	else its mark. The button only works for what is ahead of the camera. In a seat
	a note says that they have to get out.
]]
function Module.shows(
	studs: number,
	isAhead: boolean,
	state: StateRules.State
): "Button" | "Mark" | "GetOut"
	if studs > JobSharedService.Reach then
		return "Mark"
	elseif state == "Sitting" then
		return "GetOut"
	end
	return if isAhead and StateRules.allows(state, true) then "Button" else "Mark"
end

return Module
