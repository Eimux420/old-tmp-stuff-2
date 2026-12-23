--!strict

const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)

const WarningRules = require("./WarningRules")

--[[
	Lets the server warn one player on their screen. HudClientService says what
	is where.
]]
local Module = {}

const REFUSAL_SECONDS = 4

local function warnPlayer(
	player: Player,
	id: string,
	kind: WarningRules.Kind,
	words: string,
	seconds: number?
)
	NetServerService:Send("Notify", player, id, kind, words, seconds)
end

--[[
	Shows a warning to this player, for so many seconds, or until EndWarning.
]]
function Module:Warn(
	player: Player,
	id: string,
	kind: WarningRules.Kind,
	words: string,
	seconds: number?
)
	warnPlayer(player, id, kind, words, seconds)
end

--[[
	Takes a warning away again.
]]
function Module:EndWarning(player: Player, id: string)
	NetServerService:Send("Notify", player, id)
end

--[[
	Tells a player why what they just tried doesn't work.
]]
function Module:Refuse(player: Player, why: string)
	warnPlayer(player, "refusal", "Refusal", why, REFUSAL_SECONDS)
end

return Module
