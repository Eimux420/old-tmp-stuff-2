--!strict

const ProfileStore = require("@game/ServerScriptService/Packages/ProfileStore")

const SaveTypes = require("./SaveTypes")

type Holder = SaveTypes.Holder
type RawSave = SaveTypes.RawSave
type Session = SaveTypes.Session

export type Options = {
	-- The name of the data store.
	Name: string,
	-- Keeps the saves in this server's memory, for specs.
	IsMock: boolean?,
}

-- One store of ProfileStore's, real or mock.
type Profiles = {
	Name: string,
	StartSessionAsync: (self: any, key: string, params: { Cancel: () -> boolean }) -> any,
}

-- File 04, section 9.1.
const AUTOSAVE_SECONDS = 60
-- Where the originals of migrated saves go (file 04, section 9.4).
const ORIGINALS = "PreMigration"
-- Seconds until putting an original away gives up.
const LONGEST_COPY = 30

--[[
	Roblox's data stores as a Store. ProfileStore does the work: a save belongs
	to one server at a time, is written by itself every minute, and is written
	a last time when the server closes.

	Keep it out of what runs in Studio against a place with saves in it. As
	soon as Studio requires ProfileStore, it writes a key of its own to find
	out whether it may use the data stores.
]]
local Module = {}

ProfileStore.SetConstant("AUTO_SAVE_PERIOD", AUTOSAVE_SECONDS)

-- ProfileStore puts an empty profile over a key that held something else.
-- These are the keys it did that to, until their claim is through.
const overwritten: { [string]: boolean? } = {}
ProfileStore.OnOverwrite:Connect(function(storeName: string, key: string)
	overwritten[`{storeName}/{key}`] = true
end)

-- The player whose save is under a key, or nil. SaveServerService makes the keys.
local function ownerOf(key: string): number?
	return tonumber(string.match(key, "^User_(%d+)$"))
end

-- Who has a save, by the store's name and the key, until its last write is
-- through. ProfileStore only says for a key that it could not write it.
const holders: { [string]: Holder? } = {}
ProfileStore.OnError:Connect(function(_message: string, storeName: string, key: string)
	local holder = holders[`{storeName}/{key}`]
	if holder and holder.Failed then
		holder.Failed()
	end
end)

local function claim(profiles: Profiles, key: string, holder: Holder): (Session?, RawSave?)
	local profile = profiles:StartSessionAsync(key, {
		Cancel = function()
			return not holder.IsWanted()
		end,
	})
	if profile == nil then
		return nil, nil
	end
	local fullKey = `{profiles.Name}/{key}`
	holders[fullKey] = holder
	if overwritten[fullKey] then
		overwritten[fullKey] = nil
		-- An empty save is a new player's. No schema can read this one, now or
		-- the next time.
		profile.Data = { overwritten = true }
	end

	-- Roblox shows it beside the key, so a player's data is found when they ask to
	-- have it deleted.
	local owner = ownerOf(key)
	if owner then
		profile:AddUserId(owner)
	end

	-- ProfileStore says when a write is through, but not which one. So each
	-- write carries a stamp in the key's metadata: its session and a number.
	local newest, seen = 0, 0
	local last: number? = nil
	local hasLetGo, isOver = false, false

	local function stamp()
		newest += 1
		profile.RobloxMetaData = { Session = profile.SessionLoadCount, Write = newest }
	end

	local function finish()
		if not isOver then
			isOver = true
			if holders[fullKey] == holder then
				holders[fullKey] = nil
			end
			holder.Over()
		end
	end

	profile.OnSave:Connect(function()
		stamp()
		local packed = holder.Pack()
		if packed then
			profile.Data = packed
		end
	end)
	profile.OnLastSave:Connect(function()
		last = newest
	end)
	profile.OnSessionEnd:Connect(function()
		if not hasLetGo then
			holder.Lost()
		end
		if last == nil then
			-- Another server has the save already, so no last write follows.
			finish()
		end
	end)
	profile.OnAfterSave:Connect(function()
		local stored = profile.KeyInfo:GetMetadata()
		local isNew = stored.Session == profile.SessionLoadCount and stored.Write > seen
		if isNew then
			seen = stored.Write
			if holder.Written then
				holder.Written()
			end
		end
		if last == nil then
			-- A write that waits for its turn takes the stamp it finds then, so
			-- it must not find the one that was just used.
			stamp()
		elseif not isNew or seen == last then
			-- Another new stamp is an earlier write's, and the last one is still
			-- to come. No new stamp means that nothing was written: another
			-- session has the save.
			finish()
		end
	end)

	local session: Session = {
		Write = function()
			profile:Save()
		end,
		Release = function()
			hasLetGo = true
			profile:EndSession()
		end,
	}
	return session, profile.Data
end

local function keepOriginal(originals: Profiles, key: string, original: RawSave): boolean
	local start = os.clock()
	local isThere = false
	local function isWanted(): boolean
		return not isThere and os.clock() - start < LONGEST_COPY
	end
	local session = claim(originals, key, {
		IsWanted = isWanted,
		Pack = function()
			return original
		end,
		Lost = function() end,
		Over = function()
			isThere = true
		end,
	})
	if session == nil then
		return false
	end
	session.Release()
	while isWanted() do
		task.wait()
	end
	return isThere
end

function Module.new(options: Options): SaveTypes.Store
	local function open(name: string): Profiles
		local profiles = ProfileStore.New(name) :: any
		return if options.IsMock then profiles.Mock else profiles
	end

	local saves, originals = open(options.Name), open(ORIGINALS)
	return {
		Claim = function(key: string, holder: Holder): (Session?, RawSave?)
			return claim(saves, key, holder)
		end,
		KeepOriginal = function(key: string, original: RawSave): boolean
			return keepOriginal(originals, key, original)
		end,
	}
end

return Module
