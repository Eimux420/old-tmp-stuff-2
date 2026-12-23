--!strict

const Players = game:GetService("Players")

const IdsDrawer = require("./IdsDrawer")
const SaveKeeper = require("./SaveKeeper")
const SaveTypes = require("./SaveTypes")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

type Drawer<T> = SaveTypes.Drawer<T>
type Save = SaveTypes.Save

const NO_LONGER_OPEN = "Your farm is not open on this server any more. Please rejoin."

-- A save that is open on this server. For now everybody plays on their main
-- farm.
type Open = {
	Owner: Player,
	FarmId: string,
	Save: Save,
}

--[[
	Holds a record for every player on this server and one for every farm. Each
	record has a drawer for each system.

	A system hands its drawer over with AddDrawer in its Init, and connects to
	the signals below in its Init or Start. This service has the lowest
	LoaderPriority, so its own Start, which opens the first farm, comes after
	all others. A drawer that PlayerDrawer or FarmDrawer gives is the
	live one: the system changes it in place, and it is saved with the rest.
	It asks again every time and keeps no drawer, because the player may leave.
]]
local Module = {
	-- A farm is there, with all its drawers. Now each system puts out what
	-- belongs to it. A listener must not wait, because the farm may close
	-- meanwhile and even open again. What takes longer goes in a thread that
	-- FarmClosed cancels.
	FarmOpened = Signal.new() :: Signal.Signal<string, Player>,
	-- A farm is about to be saved. A system writes into its drawer what only
	-- the world knows, such as where a loose part lies. It must not wait.
	FarmSaving = Signal.new() :: Signal.Signal<string>,
	-- A farm is gone from this server, though its last write may still be on its
	-- way. Now each system takes away what belongs to it.
	FarmClosed = Signal.new() :: Signal.Signal<string>,
	-- The save of a player who is here can't be written, with true, or it can be
	-- again, with false.
	SavingFailed = Signal.new() :: Signal.Signal<Player, boolean>,
}

local store: SaveTypes.Store? = nil
local schema: SaveTypes.Schema? = nil
local mayWrite: (() -> boolean)? = nil
-- Made with the first save that opens. From then on no drawer may come.
local keeper: SaveKeeper.SaveKeeper? = nil

local opens: { [string]: Open? } = {}
local openOfFarm: { [string]: Open? } = {}
-- The newest player who asked for each save.
local visitors: { [string]: Player? } = {}

local function keyOf(player: Player): string
	return `User_{player.UserId}`
end

local function forget(key: string, open: Open)
	opens[key] = nil
	openOfFarm[open.FarmId] = nil
	Module.FarmClosed:Fire(open.FarmId)
end

local function keeperOf(): SaveKeeper.SaveKeeper
	if keeper then
		return keeper
	end
	assert(store and schema, "SaveServerService:Use comes before the first player")
	local new = SaveKeeper.new({
		Store = store,
		Schema = schema,
		BeforeWrite = function(key: string)
			local open = opens[key]
			if open then
				Module.FarmSaving:Fire(open.FarmId)
			end
		end,
		OnLost = function(key: string)
			local open = opens[key]
			if open then
				forget(key, open)
				open.Owner:Kick(NO_LONGER_OPEN)
			end
		end,
		OnTrouble = function(key: string, isInTrouble: boolean)
			local open = opens[key]
			if open then
				Module.SavingFailed:Fire(open.Owner, isInTrouble)
			end
		end,
		MayWrite = function(): boolean
			return mayWrite == nil or mayWrite()
		end,
	})
	keeper = new
	return new
end

--[[
	Sets where the saves are kept, and the schema with the save system's own
	drawers.
]]
function Module:Use(newStore: SaveTypes.Store, newSchema: SaveTypes.Schema)
	store = newStore
	local drawers = if schema then schema.Drawers else {}
	schema = {
		Current = newSchema.Current,
		Steps = newSchema.Steps,
		Drawers = drawers,
		MustHave = newSchema.MustHave,
	}
	for _, drawer in newSchema.Drawers do
		self:AddDrawer(drawer)
	end
end

--[[
	Sets who says whether saves may be written at all. It is asked before every
	write, and must not wait.
]]
function Module:SetSwitch(isOn: () -> boolean)
	mayWrite = isOn
end

--[[
	Gives a system a drawer in every player's or every farm's record.
]]
function Module:AddDrawer<T>(drawer: Drawer<T>)
	assert(keeper == nil, `the drawer {drawer.Name} came after the first save was opened`)
	local current: SaveTypes.Schema = schema or { Current = 1, Steps = {}, Drawers = {} }
	schema = current
	for _, other in current.Drawers do
		assert(
			other.Record ~= drawer.Record or other.Name ~= drawer.Name,
			`two systems have a drawer named {drawer.Name}`
		)
	end
	table.insert(current.Drawers, drawer :: any)
end

--[[
	Opens a player's save, or sends the player out with a reason. It waits for
	the store. A second call in one visit does nothing.
]]
function Module:OpenAsync(player: Player)
	local key = keyOf(player)
	if visitors[key] == player then
		return
	end
	visitors[key] = player
	local save, refusal = keeperOf():Open(key)
	if save == nil then
		if player.Parent then
			player:Kick(refusal)
		end
		return
	end
	local open: Open = {
		Owner = player,
		FarmId = ThingId.farmOfPlayer(player.UserId),
		Save = save,
	}
	opens[key] = open
	openOfFarm[open.FarmId] = open
	Module.FarmOpened:Fire(open.FarmId, player)
	keeperOf():CheckSwitch(key)
end

--[[
	Writes every save on this server now, instead of within the next minute.
]]
function Module:WriteAll()
	for key in opens do
		keeperOf():Write(key)
	end
end

--[[
	Saves a player and their farm a last time and lets go of them, when the
	player leaves.
]]
function Module:Close(player: Player)
	local key = keyOf(player)
	local open = opens[key]
	-- The same player may be back already, and that visit goes on.
	if open and open.Owner == player then
		keeperOf():Close(key)
		forget(key, open)
	elseif open == nil and visitors[key] == player then
		keeperOf():Close(key)
	end
	if visitors[key] == player then
		visitors[key] = nil
	end
end

--[[
	A player's drawer, or nil while their save isn't open.
]]
function Module:PlayerDrawer<T>(player: Player, drawer: Drawer<T>): T?
	assert(drawer.Record == "Player", `{drawer.Name} is no drawer of a player`)
	local open = opens[keyOf(player)]
	return if open then open.Save.player[drawer.Name] else nil
end

--[[
	A farm's drawer, or nil while the farm isn't on this server.
]]
function Module:FarmDrawer<T>(farmId: string, drawer: Drawer<T>): T?
	assert(drawer.Record == "Farm", `{drawer.Name} is no drawer of a farm`)
	local open = openOfFarm[farmId]
	return if open then open.Save.farms.main[drawer.Name] else nil
end

--[[
	An id for a new thing of a farm that is open. No thing had it before, on
	this farm or on another.
]]
function Module:NewId(farmId: string): string
	local open = openOfFarm[farmId]
	assert(open, `the farm {farmId} is not open`)
	local ids: IdsDrawer.Ids = open.Save.farms.main[IdsDrawer.Name]
	ids.made += 1
	return ThingId.make(farmId, ids.made)
end

function Module:Start()
	Players.PlayerRemoving:Connect(function(player: Player)
		self:Close(player)
	end)
	Players.PlayerAdded:Connect(function(player: Player)
		self:OpenAsync(player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(function()
			self:OpenAsync(player)
		end)
	end
end

return Module
