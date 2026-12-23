--!strict

const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

const PartSharedService = require("../PartSharedService")

--[[
	How often each player has fitted each part type (file 01, section 5.4). An
	attribute on the player shows it to every device, and a drawer of their
	record keeps it.
]]
local Module = {}

export type Fits = { [string]: number }

-- The same part counts again after this many hours of the game.
const HOURS_BETWEEN = 1

local drawer: SaveTypes.Drawer<Fits>? = nil
-- When a part last counted for a player, by the part's id
const counted: { [Player]: { [string]: number }? } = {}
-- Whose record this module has read. Somebody who comes back at once can still
-- have the one of their last visit open, and nothing goes into that.
const opened: { [Player]: boolean? } = {}

local function savedOf(player: Player): Fits?
	return if drawer and opened[player] then SaveServerService:PlayerDrawer(player, drawer) else nil
end

local function set(player: Player, partType: string, fits: number)
	player:SetAttribute(PartSharedService:FitsAttribute(partType), fits)
	local saved = savedOf(player)
	if saved then
		saved[partType] = fits
	end
end

function Module:Use(newDrawer: SaveTypes.Drawer<Fits>)
	SaveServerService:AddDrawer(newDrawer)
	drawer = newDrawer
end

--[[
	Shows what is in a player's record, now that it is open. What they learned
	before that comes on top.
]]
function Module:Open(player: Player)
	opened[player] = true
	local saved = savedOf(player) or {}
	for _, partType in Parts.TypeList do
		local fits = (saved[partType.Id] or 0) + PartSharedService:FitsOf(player, partType.Id)
		if fits > 0 then
			set(player, partType.Id, fits)
		end
	end
end

--[[
	Counts one fit of this part, unless it counted less than an hour ago.
]]
function Module:Count(player: Player, partType: string, partUid: string)
	local now = ClockSharedService:GetMoment()
	local times = counted[player] or {}
	local last = times[partUid]
	-- The test panel can turn the clock back.
	if last and now >= last and now - last < HOURS_BETWEEN then
		return
	end
	times[partUid] = now
	counted[player] = times
	set(player, partType, PartSharedService:FitsOf(player, partType) + 1)
end

function Module:Forget(player: Player)
	counted[player] = nil
	opened[player] = nil
end

return Module
