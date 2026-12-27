--!strict

const Migration = require("./Migration")
const SaveRules = require("./SaveRules")
const SaveTypes = require("./SaveTypes")

type RawSave = SaveTypes.RawSave
type Save = SaveTypes.Save
type Session = SaveTypes.Session

export type Setup = {
	Store: SaveTypes.Store,
	Schema: SaveTypes.Schema,
	-- Runs right before every write, on the live save, to copy in what only the
	-- world knows, such as where a car stands. It must not wait. After an error
	-- in it, the save is written all the same.
	BeforeWrite: ((key: string, save: Save) -> ())?,
	-- Another server has taken this save over, or this one is closing. What
	-- happens to it from now on is not saved.
	OnLost: ((key: string) -> ())?,
	-- An open save can't be written, or it can be again.
	OnTrouble: ((key: string, isInTrouble: boolean) -> ())?,
	-- The one switch that stops all writing (file 04, section 9.5). While it says
	-- no, what is stored stays as it is, also when a player leaves.
	MayWrite: (() -> boolean)?,
	-- Seconds until an opening gives up.
	LongestWait: number?,
	-- Seconds until a write that failed is tried again, the first time.
	RetryAfter: number?,
}

-- One save on this server, from the start of its opening until its last write
-- is through.
type Entry = {
	Session: Session?,
	-- The live save. nil while it opens, and once it closes.
	Save: Save?,
	IsLost: boolean,
	-- Why the last write was skipped.
	Problem: string?,
	-- How many writes in a row the store could not do
	Failures: number,
	-- Whether a failed write is about to be tried again
	IsRetryComing: boolean,
	-- What OnTrouble said last
	IsInTrouble: boolean,
}

type Opening = {
	-- When it began, by os.clock.
	Start: number,
}

-- What the player reads when they are sent out. File 04, section 12.2 gives
-- the first one.
const COULD_NOT_LOAD = "Your save could not load, please rejoin."
const IS_NEWER = "The game was just updated. Please rejoin to get your farm."
const IS_NOT_OPEN = "it is not open on this server"
const IS_SWITCHED_OFF = "saving is switched off"
-- A failed write is tried again within seconds, so a single failure is no
-- trouble yet.
const TROUBLE_AFTER = 2
-- The wait before the next try doubles with every failure, up to four times
-- this. Roblox wants about 6 seconds between two writes of one key.
const DEFAULT_RETRY_AFTER = 8
const MOST_DOUBLINGS = 2
-- As long as ProfileStore tries by itself. To take a save over from a crashed
-- server, it needs about 45 seconds.
const DEFAULT_LONGEST_WAIT = 120

--[[
	Opens saves, writes them and lets go of them, for one server. What Open
	gives is the live save: the game changes it in place, and every write
	stores a checked copy.

	A save that can't be read is never replaced by a new one. Open then gives
	no save at all, and what is stored stays as it is.
]]
local Module = {}
Module.__index = Module

export type SaveKeeper = typeof(setmetatable(
	{} :: {
		Setup: Setup,
		Entries: { [string]: Entry? },
		-- The newest opening of each save, until the save is open or its player
		-- leaves.
		Openings: { [string]: Opening? },
	},
	Module
))

function Module.new(setup: Setup): SaveKeeper
	return setmetatable({ Setup = setup, Entries = {}, Openings = {} }, Module)
end

-- Says so when an open save gets into trouble, or out of it.
local function tellTrouble(self: SaveKeeper, key: string, entry: Entry)
	local isInTrouble = entry.Problem ~= nil or entry.Failures >= TROUBLE_AFTER
	if entry.Save == nil or isInTrouble == entry.IsInTrouble then
		return
	end
	entry.IsInTrouble = isInTrouble
	if self.Setup.OnTrouble then
		-- In a thread of its own, as in lose
		task.spawn(self.Setup.OnTrouble, key, isInTrouble)
	end
end

-- Tries a failed write again soon. The store itself would wait for its next
-- write of the minute: it only repeats the last one of a session.
local function tryAgain(self: SaveKeeper, entry: Entry)
	if entry.IsRetryComing or entry.Save == nil then
		return
	end
	entry.IsRetryComing = true
	local first = self.Setup.RetryAfter or DEFAULT_RETRY_AFTER
	task.delay(first * 2 ^ math.min(entry.Failures - 1, MOST_DOUBLINGS), function()
		entry.IsRetryComing = false
		-- Meanwhile a write may have come through, or the save was closed.
		if entry.Failures > 0 and entry.Save and entry.Session then
			entry.Session.Write()
		end
	end)
end

-- Whether saving is switched off. An open save is in trouble then.
local function isSwitchedOff(self: SaveKeeper, key: string, entry: Entry): boolean
	if self.Setup.MayWrite == nil or self.Setup.MayWrite() then
		return false
	end
	entry.Problem = IS_SWITCHED_OFF
	tellTrouble(self, key, entry)
	return true
end

-- What the store writes: a checked copy of the live save, or nil to keep the
-- last good one.
local function pack(self: SaveKeeper, key: string, entry: Entry): RawSave?
	local save = entry.Save
	if save == nil then
		return nil
	end
	if isSwitchedOff(self, key, entry) then
		return nil
	end
	local beforeWrite: any = self.Setup.BeforeWrite
	if beforeWrite then
		local isTouched, reason = pcall(beforeWrite, key, save)
		if not isTouched then
			warn(`[Save] {key} is saved without its last touch: {reason}`)
		end
	end
	local isDone, packed, problem = pcall(SaveRules.pack, save, self.Setup.Schema.Drawers)
	-- An error is a mistake the rules have no words for.
	entry.Problem = if isDone then problem else tostring(packed)
	tellTrouble(self, key, entry)
	if entry.Problem then
		warn(`[Save] {key} was not saved: {entry.Problem}`)
		return nil
	end
	return packed :: any
end

-- Turns what the store had into a save to play with, or says why not.
local function read(self: SaveKeeper, key: string, raw: RawSave): (Save?, string?)
	local store, schema = self.Setup.Store, self.Setup.Schema
	if next(raw) == nil then
		return SaveRules.blank(schema), nil
	end
	local result = Migration.run(raw, schema)
	if result.Status == "Newer" then
		return nil, IS_NEWER
	elseif result.Status == "Broken" then
		error(result.Reason, 0)
	end
	if result.IsOlder and not store.KeepOriginal(key, raw) then
		error(`its copy of schema {raw.schema} could not be put away`, 0)
	end
	local save = result.Save :: any
	for _, note in SaveRules.mend(save, schema.Drawers) do
		warn(`[Save] {key}: {note}`)
	end
	local problem = SaveRules.problem(save, schema.Drawers)
	if problem then
		error(problem, 0)
	end
	return save, nil
end

-- The store took the save away. A player who already has it hears about it.
local function lose(self: SaveKeeper, key: string, entry: Entry)
	local wasOpen = entry.Save ~= nil
	entry.IsLost = true
	entry.Save = nil
	if wasOpen and self.Setup.OnLost then
		-- In a thread of its own: an error in it would stop the store halfway.
		task.spawn(self.Setup.OnLost, key)
	end
end

--[[
	Opens the save under a key, and gives it, or nil and the words for the
	player. It waits for the store.

	It also waits for this server's own last write of the same save. A player
	who is back at once would otherwise get the save from before that write,
	and the write would be lost (docs/specs/save-test.md, "The quick rejoin").
]]
function Module.Open(self: SaveKeeper, key: string): (Save?, string?)
	local missing = SaveRules.missingDrawer(self.Setup.Schema)
	if missing then
		warn(`[Save] {key} did not open: no system brought the drawer {missing}`)
		return nil, COULD_NOT_LOAD
	end
	local opening = { Start = os.clock() }
	self.Openings[key] = opening
	local longest = self.Setup.LongestWait or DEFAULT_LONGEST_WAIT
	local function isWanted(): boolean
		return self.Openings[key] == opening and os.clock() - opening.Start < longest
	end

	while self.Entries[key] and isWanted() do
		task.wait()
	end
	if not isWanted() then
		warn(`[Save] {key} did not open: this server is not done with it, or the player left`)
		return nil, COULD_NOT_LOAD
	end
	local entry: Entry = {
		IsLost = false,
		Failures = 0,
		IsRetryComing = false,
		IsInTrouble = false,
	}
	self.Entries[key] = entry
	local isClaimed, session, raw = pcall(self.Setup.Store.Claim, key, {
		IsWanted = isWanted,
		Pack = function()
			return pack(self, key, entry)
		end,
		Lost = function()
			lose(self, key, entry)
		end,
		Over = function()
			self.Entries[key] = nil
		end,
		Written = function()
			entry.Failures = 0
			tellTrouble(self, key, entry)
		end,
		Failed = function()
			entry.Failures += 1
			tellTrouble(self, key, entry)
			tryAgain(self, entry)
		end,
	})
	if not isClaimed or session == nil or raw == nil then
		self.Entries[key] = nil
		local reason = if isClaimed
			then "the store did not answer, or the player left"
			else tostring(session)
		warn(`[Save] {key} did not open: {reason}`)
		return nil, COULD_NOT_LOAD
	end
	entry.Session = session

	local isRead, save, refusal = pcall(read, self, key, raw)
	if not isRead then
		warn(`[Save] {key} did not open: {save}`)
		save, refusal = nil :: any, COULD_NOT_LOAD
	end
	if entry.IsLost then
		return nil, COULD_NOT_LOAD
	elseif save == nil or self.Openings[key] ~= opening then
		-- entry.Save is still nil, so this leaves what is stored as it is.
		session.Release()
		return nil, refusal or COULD_NOT_LOAD
	end
	entry.Save = save :: any
	self.Openings[key] = nil
	return entry.Save, nil
end

--[[
	Says at once that a save is in trouble when saving is switched off, and not
	only with its first write. For a save that has just opened, once whoever
	hears OnTrouble knows it.
]]
function Module.CheckSwitch(self: SaveKeeper, key: string)
	local entry = self.Entries[key]
	if entry and entry.Save then
		isSwitchedOff(self, key, entry)
	end
end

--[[
	Writes an open save now, and says why it was skipped when it was. The
	store also writes it by itself every minute.
]]
function Module.Write(self: SaveKeeper, key: string): string?
	local entry = self.Entries[key]
	if entry == nil or entry.Session == nil or entry.Save == nil then
		return IS_NOT_OPEN
	end
	entry.Session.Write()
	return entry.Problem
end

--[[
	Writes a save a last time and lets go of it, when its player leaves. It
	does not wait for the write. When the save is still opening, that is given
	up, and Open gives nil.
]]
function Module.Close(self: SaveKeeper, key: string)
	local entry = self.Entries[key]
	if entry and entry.Session and entry.Save then
		entry.Session.Release()
		entry.Save = nil
	else
		self.Openings[key] = nil
	end
end

return Module
