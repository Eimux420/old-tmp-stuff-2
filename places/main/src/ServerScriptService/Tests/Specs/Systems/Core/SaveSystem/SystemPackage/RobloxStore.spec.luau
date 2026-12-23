--!strict

const HttpService = game:GetService("HttpService")
const RunService = game:GetService("RunService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SaveKeeper =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveKeeper")
const SaveRules =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveRules")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const TestFarm = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/_SaveTest/TestFarm"
)
const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

const OldSaves = require("../OldSaves")

type RawSave = SaveTypes.RawSave
type Save = SaveTypes.Save

const STORE_NAME = "Specs"
const ORIGINALS = "PreMigration"
const SCHEMA = OldSaves.Schema
const PLEASE_REJOIN = "Your save could not load, please rejoin."
const GAME_WAS_UPDATED = "The game was just updated. Please rejoin to get your farm."
const LONGEST_WAIT = 10

local function waitUntil(isDone: () -> boolean)
	local start = os.clock()
	while not isDone() do
		assert(os.clock() - start < LONGEST_WAIT, "it did not happen in time")
		task.wait()
	end
end

-- Everything here goes to ProfileStore's mock store, which is this server's
-- memory.
describe("RobloxStore", function()
	if RunService:IsStudio() then
		-- As soon as Studio requires ProfileStore, it writes a key to the real
		-- data stores.
		it.skip("runs in CI, not in Studio", function() end)
		return
	end

	local ProfileStore = require("@game/ServerScriptService/Packages/ProfileStore")
	local RobloxStore = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/RobloxStore"
	)

	-- ProfileStore's mock store drops the parameters of StartSessionAsync. The
	-- real one doesn't, so they are handed on here.
	local library = ProfileStore :: any
	local new, startSession = library.New, library.StartSessionAsync
	library.New = function(name: string): any
		local profiles = new(name)
		local startMock = profiles.Mock.StartSessionAsync
		local params: any
		profiles.Mock.StartSessionAsync = function(mock: any, profileKey: string, given: any): any
			params = given
			return startMock(mock, profileKey)
		end
		profiles.StartSessionAsync = function(self: any, profileKey: string): any
			return startSession(self, profileKey, params)
		end
		return profiles
	end

	-- What the mock store holds, by store name and key.
	local mockStore = (ProfileStore :: any).Test().UserMockStore
	local store = RobloxStore.new({ Name = STORE_NAME, IsMock = true })

	local entries: { [string]: any }
	-- How many of the next calls fail.
	local failures: number
	-- Every spec has a key of its own, so none meets a session of another.
	local keyNumber = 0
	local key: string

	beforeEach(function()
		keyNumber += 1
		key = `User_{keyNumber}`
		entries, failures = {}, 0
		mockStore[STORE_NAME] = setmetatable({}, {
			__index = function(_, name: string): any
				if failures > 0 then
					failures -= 1
					error("the data store is down", 0)
				end
				return entries[name]
			end,
			__newindex = function(_, name: string, entry: any)
				entries[name] = entry
			end,
		})
		mockStore[ORIGINALS] = {}
	end)

	afterEach(function()
		failures = 0
	end)

	local function newKeeper(
		onLost: ((key: string) -> ())?,
		longestWait: number?
	): SaveKeeper.SaveKeeper
		return SaveKeeper.new({
			Store = store,
			Schema = SCHEMA,
			OnLost = onLost,
			LongestWait = longestWait,
		})
	end

	local function openWith(keeper: SaveKeeper.SaveKeeper): Save
		local save, refusal = keeper:Open(key)
		expect(refusal).toBeNil()
		return save :: Save
	end

	-- The save that is stored, without what ProfileStore keeps beside it.
	local function stored(): any
		return entries[key].Data.Data
	end

	local function isLetGo(): boolean
		return entries[key].Data.MetaData.ActiveSession == nil
	end

	local function isWanted(): boolean
		return true
	end

	-- Stores a save as another version of the game would have.
	local function put(raw: RawSave)
		local session = store.Claim(key, {
			IsWanted = isWanted,
			Pack = function()
				return raw
			end,
			Lost = function() end,
			Over = function() end,
		})
		assert(session, "the mock store gave no session").Release()
		waitUntil(isLetGo)
	end

	it("gives a new player the save of a new player, and stores it", function()
		local keeper = newKeeper()

		expect(openWith(keeper)).toEqual(SaveRules.blank(SCHEMA))

		keeper:Close(key)
		waitUntil(isLetGo)
		expect(stored()).toEqual(SaveRules.blank(SCHEMA))
	end)

	it("says whose save it is, so that Roblox finds it for a player", function()
		local keeper = newKeeper()
		openWith(keeper)
		keeper:Close(key)
		waitUntil(isLetGo)

		expect(entries[key].UserIds).toEqual({ keyNumber })
	end)

	it("says when it can't write, and when it can again", function()
		local troubles: { boolean } = {}
		local keeper = SaveKeeper.new({
			Store = store,
			Schema = SCHEMA,
			OnTrouble = function(_key: string, isInTrouble: boolean)
				table.insert(troubles, isInTrouble)
			end,
		})
		openWith(keeper)
		failures = 2
		for _ = 1, 2 do
			keeper:Write(key)
			local left = failures
			waitUntil(function()
				return failures == 0 or failures < left
			end)
		end
		waitUntil(function()
			return #troubles == 1
		end)
		keeper:Write(key)
		waitUntil(function()
			return #troubles == 2
		end)

		expect(troubles).toEqual({ true, false })
		keeper:Close(key)
		waitUntil(isLetGo)
	end)

	it("brings a farm with all 55 parts back the same, field by field", function()
		local keeper = newKeeper()
		local save = openWith(keeper)
		save.player.money.cash = 1234.5
		save.farms.main = TestFarm.build(Random.new(1995))
		save.farms.hardcore = TestFarm.build(Random.new(1978))
		local saved = deepCopy(save)
		keeper:Close(key)

		local loaded = openWith(keeper)

		expect(#loaded.farms.main.parts).toBe(55)
		expect(loaded).toEqual(saved)
	end)

	it("keeps the last good save when a bad one is skipped", function()
		local keeper = newKeeper()
		local save = openWith(keeper)
		save.player.money.cash = 450
		expect(keeper:Write(key)).toBeNil()

		save.player.money.cash = -1

		expect(keeper:Write(key)).toContain("cash")
		keeper:Close(key)
		expect(openWith(keeper).player.money.cash).toBe(450)
	end)

	it("brings an older save up, and puts its original away first", function()
		local old = HttpService:JSONDecode(OldSaves.Texts[1])
		put(old)
		local keeper = newKeeper()

		expect(openWith(keeper)).toEqual(OldSaves.Expected)

		expect(mockStore[ORIGINALS][key].Data.Data).toEqual(old)
		expect(stored()).toEqual(old)
		keeper:Close(key)
		waitUntil(isLetGo)
		expect(stored()).toEqual(OldSaves.Expected)
	end)

	it("leaves a save from a newer schema as it is", function()
		local newer = { schema = SCHEMA.Current + 1, cash = 77, stable = { horses = 2 } }
		put(newer)

		local save, refusal = newKeeper():Open(key)

		expect(save).toBeNil()
		expect(refusal).toBe(GAME_WAS_UPDATED)
		waitUntil(isLetGo)
		expect(stored()).toEqual(newer)
	end)

	it("gives no farm while the data store is down, and the right one afterwards", function()
		put(HttpService:JSONDecode(OldSaves.Texts[SCHEMA.Current]))
		failures = math.huge

		local save, refusal = newKeeper(nil, 0.05):Open(key)

		expect(save).toBeNil()
		expect(refusal).toBe(PLEASE_REJOIN)
		failures = 0
		expect(openWith(newKeeper())).toEqual(OldSaves.Expected)
	end)

	it("gives no farm for a key that holds something else, also the next time", function()
		entries[key] = {
			Data = "not a save",
			CreatedTime = 0,
			UpdatedTime = 0,
			VersionId = 1,
			UserIds = {},
			MetaData = {},
		}
		local keeper = newKeeper()

		for _ = 1, 2 do
			local save, refusal = keeper:Open(key)

			expect(save).toBeNil()
			expect(refusal).toBe(PLEASE_REJOIN)
			waitUntil(isLetGo)
		end
	end)

	describe("one server at a time", function()
		it("writes a last time and lets go when another server asks for the save", function()
			local lost = {}
			local keeper = newKeeper(function(lostKey: string)
				table.insert(lost, lostKey)
			end)
			local save = openWith(keeper)
			entries[key].Data.MetaData.ForceLoadSession = { game.PlaceId, "another server" }

			keeper:Write(key)
			-- Only a write after that one can store this.
			save.player.money.cash = 450

			waitUntil(isLetGo)
			expect(lost).toEqual({ key })
			expect(stored().player.money.cash).toBe(450)
			-- This server can have the save again.
			expect(openWith(keeper).player.money.cash).toBe(450)
		end)

		it("takes nothing from another server once the player has left this one", function()
			put({ schema = SCHEMA.Current })
			local keeper = newKeeper()
			local refusal: string? = nil
			failures = 1
			task.spawn(function()
				local _, words = keeper:Open(key)
				refusal = words
			end)
			waitUntil(function()
				return failures == 0
			end)
			-- This server tries again in a second. By then the player has joined
			-- another one, which has the save.
			keeper:Close(key)
			local meta = entries[key].Data.MetaData
			meta.ActiveSession = { game.PlaceId, "another server", "its session" }
			meta.LastUpdate = os.time()

			waitUntil(function()
				return refusal ~= nil
			end)

			expect(entries[key].Data.MetaData.ActiveSession[2]).toBe("another server")
			expect(entries[key].Data.MetaData.ForceLoadSession).toBeNil()
		end)

		it("writes nothing once another server has the save", function()
			local lost = {}
			local keeper = newKeeper(function(lostKey: string)
				table.insert(lost, lostKey)
			end)
			local save = openWith(keeper)
			save.player.money.cash = 450
			keeper:Write(key)
			waitUntil(function()
				return stored().player.money.cash == 450
			end)
			local meta = entries[key].Data.MetaData
			meta.ActiveSession = { game.PlaceId, "another server", "its session" }
			meta.SessionLoadCount += 1

			save.player.money.cash = 9999
			keeper:Write(key)

			waitUntil(function()
				return #lost == 1
			end)
			expect(stored().player.money.cash).toBe(450)
			expect(keeper:Write(key)).toBe("it is not open on this server")
		end)
	end)

	describe("the last write", function()
		-- Claims the key for a save that only counts how often it was written.
		local function claimCounter(): (SaveTypes.Session, RawSave, { Packs: number, Overs: number })
			local counts = { Packs = 0, Overs = 0 }
			local session, raw = store.Claim(key, {
				IsWanted = isWanted,
				Pack = function()
					counts.Packs += 1
					return { count = counts.Packs }
				end,
				Lost = function() end,
				Over = function()
					counts.Overs += 1
				end,
			})
			return assert(session, "the mock store gave no session"), raw :: RawSave, counts
		end

		it("is over once, when the save is stored and let go of", function()
			local session, _, counts = claimCounter()

			session.Write()
			session.Release()

			expect(counts.Packs).toBe(2)
			waitUntil(function()
				return counts.Overs > 0
			end)
			expect(stored().count).toBe(2)
			expect(isLetGo()).toBe(true)
			task.wait(0.2)
			expect(counts.Overs).toBe(1)
		end)

		it("is tried again until it is through", function()
			local session, _, counts = claimCounter()
			failures = 1

			session.Release()

			task.wait(0.2)
			expect(counts.Overs).toBe(0)
			waitUntil(function()
				return counts.Overs == 1
			end)
			expect(stored().count).toBe(1)
		end)

		it("is not mistaken for one of many writes that began before it", function()
			local session, _, counts = claimCounter()
			local version = entries[key].VersionId
			for _ = 1, 3 do
				session.Write()
			end
			-- The third is stored by then, and its answer is still on the way.
			waitUntil(function()
				return entries[key].VersionId == version + 3
			end)
			failures = 1

			session.Release()

			task.wait(0.2)
			expect(counts.Overs).toBe(0)
			waitUntil(function()
				return counts.Overs == 1
			end)
			expect(stored().count).toBe(4)
		end)

		-- https://github.com/MadStudioRoblox/ProfileStore/issues/25, in 1.0.3.
		-- When this fails after an update of ProfileStore, the fault is gone, and
		-- FakeCloud should stop acting it out.
		it("is lost when the same server claims the save before it is through", function()
			local first, _, firstCounts = claimCounter()
			first.Write()
			failures = 1
			first.Release()

			local _, raw = claimCounter()

			expect(raw.count).never.toBe(2)
			waitUntil(function()
				return firstCounts.Overs == 1
			end)
			expect(stored().count).never.toBe(2)
		end)

		it("is waited for by the keeper, so a quick rejoin loses nothing", function()
			local keeper = newKeeper()
			local save = openWith(keeper)
			save.player.money.cash = 450
			failures = 1
			keeper:Close(key)

			expect(openWith(keeper).player.money.cash).toBe(450)
		end)
	end)
end)
