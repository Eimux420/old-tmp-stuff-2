--!strict

const HttpService = game:GetService("HttpService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const SaveKeeper =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveKeeper")
const SaveRules =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveRules")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const TestFarm = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/_SaveTest/TestFarm"
)
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

const OldSaves = require("../OldSaves")

type Save = SaveTypes.Save

const KEY = "User_1"
const SCHEMA = OldSaves.Schema
const PLEASE_REJOIN = "Your save could not load, please rejoin."
const GAME_WAS_UPDATED = "The game was just updated. Please rejoin to get your farm."

-- What a store must never hand over as a farm.
const UNREADABLE: { { any } } = {
	{ "nothing but words", '{"hello":"there"}' },
	{
		"no schema",
		'{"player":{"money":{"cash":300}},"farms":{"main":{"ids":{"made":0},"parts":[],"vehicles":[]}}}',
	},
	{ "no farm", '{"schema":4,"player":{"money":{"cash":300}}}' },
	{ "no main farm", '{"schema":4,"player":{"money":{"cash":300}},"farms":{}}' },
	{
		"no list of parts",
		'{"schema":4,"player":{"money":{"cash":300}},"farms":{"main":{"ids":{"made":0},"vehicles":[]}}}',
	},
	{
		"a part of an unknown type",
		'{"schema":4,"player":{"money":{"cash":300}},"farms":{"main":{"ids":{"made":0},"parts":[{"u":"k01","t":"dice","at":"lost","c":5}],"vehicles":[]}}}',
	},
	{ "no cash", '{"schema":4,"farms":{"main":{"ids":{"made":0},"parts":[],"vehicles":[]}}}' },
	{ "a step that can't work", '{"schema":1,"money":300}' },
}

-- Each one makes a good save bad.
const BREAKS: { { any } } = {
	{
		"cash that is not a number",
		function(save: Save)
			save.player.money.cash = 0 / 0
		end,
	},
	{
		"cash below zero",
		function(save: Save)
			save.player.money.cash = -1
		end,
	},
	{
		"two parts with one id",
		function(save: Save)
			table.insert(save.farms.main.parts, save.farms.main.parts[1])
		end,
	},
	{
		"a value PartValues turns down",
		function(save: Save)
			save.farms.main.parts[1].x = { crk = 2 }
		end,
	},
	{
		"more than 1 MB",
		function(save: Save)
			save.farms.main.parts[1].at = "box:" .. string.rep("1", 1_000_000)
		end,
	},
	{
		"a mistake the rules have no words for",
		function(save: any)
			save.farms.main.vehicles[1].x = nil
		end,
	},
}

type Server = {
	Crash: () -> (),
	Keeper: SaveKeeper.SaveKeeper,
	Lost: { string },
	-- What it said about trouble, in order
	Troubles: { boolean },
	-- The switch that stops all writing
	Switch: { IsOn: boolean },
}

describe("SaveKeeper", function()
	local cloud: FakeCloud.FakeCloud

	beforeEach(function()
		cloud = FakeCloud.new()
	end)

	afterEach(function()
		-- Ends the last writes that are still being tried.
		cloud.Failures = 0
	end)

	local function addServer(longestWait: number?, retryAfter: number?): Server
		local server = cloud:AddServer()
		local lost: { string }, troubles: { boolean } = {}, {}
		local switch = { IsOn = true }
		return {
			Crash = server.Crash,
			Lost = lost,
			Troubles = troubles,
			Switch = switch,
			Keeper = SaveKeeper.new({
				Store = server.Store,
				Schema = SCHEMA,
				LongestWait = longestWait,
				RetryAfter = retryAfter,
				OnLost = function(key: string)
					table.insert(lost, key)
				end,
				OnTrouble = function(_key: string, isInTrouble: boolean)
					table.insert(troubles, isInTrouble)
				end,
				MayWrite = function(): boolean
					return switch.IsOn
				end,
			}),
		}
	end

	local function openAt(server: Server): Save
		local save, refusal = server.Keeper:Open(KEY)
		expect(refusal).toBeNil()
		return save :: Save
	end

	-- Puts a full farm in the store, and gives it as it was saved.
	local function storeFullFarm(): Save
		local server = addServer()
		local save = openAt(server)
		save.player.money.cash = 1234.5
		save.farms.main = TestFarm.build(Random.new(1995))
		save.farms.hardcore = TestFarm.build(Random.new(1978))
		local saved = deepCopy(save)
		server.Keeper:Close(KEY)
		return saved
	end

	describe("a farm with all 55 parts", function()
		it("comes back the same on another server, field by field", function()
			local saved = storeFullFarm()

			local loaded = openAt(addServer())

			expect(#loaded.farms.main.parts).toBe(55)
			for number, part in saved.farms.main.parts do
				expect(loaded.farms.main.parts[number]).toEqual(part)
			end
			expect(loaded).toEqual(saved)
		end)

		it("comes back the same after a hundred more saves", function()
			local saved = storeFullFarm()

			for _ = 1, 100 do
				local server = addServer()
				openAt(server)
				server.Keeper:Close(KEY)
			end

			expect(openAt(addServer())).toEqual(saved)
		end)

		it("gets a last touch from the game before every write", function()
			local server = cloud:AddServer()
			local keeper = SaveKeeper.new({
				Store = server.Store,
				Schema = SCHEMA,
				BeforeWrite = function(key: string, save: Save)
					expect(key).toBe(KEY)
					save.player.money.cash += 1
				end,
			})
			local cash = (keeper:Open(KEY) :: Save).player.money.cash

			keeper:Write(KEY)
			expect(HttpService:JSONDecode(cloud.Texts[KEY] :: string).player.money.cash).toBe(
				cash + 1
			)
			keeper:Close(KEY)
			expect(HttpService:JSONDecode(cloud.Texts[KEY] :: string).player.money.cash).toBe(
				cash + 2
			)
		end)
	end)

	it("is still saved when that last touch makes an error", function()
		local server = cloud:AddServer()
		local keeper = SaveKeeper.new({
			Store = server.Store,
			Schema = SCHEMA,
			BeforeWrite = function()
				error("a made-up error, such as a car that is gone")
			end,
		})
		local save = keeper:Open(KEY) :: Save
		save.player.money.cash = 450

		expect(keeper:Write(KEY)).toBeNil()

		expect(HttpService:JSONDecode(cloud.Texts[KEY] :: string).player.money.cash).toBe(450)
	end)

	it("gives a new player the save of a new player", function()
		expect(openAt(addServer())).toEqual(SaveRules.blank(SCHEMA))
	end)

	describe("a save from an older schema", function()
		for number = 1, SCHEMA.Current - 1 do
			it(`comes up from schema {number}, and its original is put away first`, function()
				local text = OldSaves.Texts[number]
				cloud.Texts[KEY] = text
				local server = addServer()

				expect(openAt(server)).toEqual(OldSaves.Expected)

				local original = cloud.Originals[KEY] :: string
				expect(HttpService:JSONDecode(original)).toEqual(HttpService:JSONDecode(text))
				-- The store gets the new shape with the next write.
				expect(cloud.Texts[KEY]).toBe(text)
				server.Keeper:Write(KEY)
				local stored = HttpService:JSONDecode(cloud.Texts[KEY] :: string)
				expect(stored).toEqual(OldSaves.Expected)
			end)
		end

		it("puts nothing away when it is up to date", function()
			cloud.Texts[KEY] = OldSaves.Texts[SCHEMA.Current]

			expect(openAt(addServer())).toEqual(OldSaves.Expected)
			expect(cloud.Originals).toEqual({})
		end)

		it("does not open while its original can't be put away", function()
			cloud.Texts[KEY] = OldSaves.Texts[1]
			local server = cloud:AddServer()
			local keeper = SaveKeeper.new({
				Schema = SCHEMA,
				Store = {
					Claim = server.Store.Claim,
					KeepOriginal = function()
						return false
					end,
				},
			})

			local save, refusal = keeper:Open(KEY)

			expect(save).toBeNil()
			expect(refusal).toBe(PLEASE_REJOIN)
			expect(cloud.Texts[KEY]).toBe(OldSaves.Texts[1])
		end)
	end)

	it("leaves a save from a newer schema alone, and asks the player to rejoin", function()
		local text = '{"schema":5,"cash":77,"stable":{"horses":2}}'
		cloud.Texts[KEY] = text
		local server = addServer()

		local save, refusal = server.Keeper:Open(KEY)

		expect(save).toBeNil()
		expect(refusal).toBe(GAME_WAS_UPDATED)
		server.Keeper:Write(KEY)
		server.Keeper:Close(KEY)
		expect(cloud.Texts[KEY]).toBe(text)
	end)

	describe("a load that fails", function()
		it.each(UNREADABLE)(
			"gives no farm, and leaves the store as it is: %s",
			function(_words: any, text: any)
				cloud.Texts[KEY] = text
				local server = addServer()

				local save, refusal = server.Keeper:Open(KEY)

				expect(save).toBeNil()
				expect(refusal).toBe(PLEASE_REJOIN)
				server.Keeper:Write(KEY)
				server.Keeper:Close(KEY)
				expect(cloud.Texts[KEY]).toBe(text)
			end
		)

		it("gives no farm while the store is down, and the right one afterwards", function()
			local saved = storeFullFarm()
			local server = addServer()
			cloud.Failures = math.huge

			local save, refusal = server.Keeper:Open(KEY)

			expect(save).toBeNil()
			expect(refusal).toBe(PLEASE_REJOIN)
			cloud.Failures = 0
			expect(openAt(server)).toEqual(saved)
		end)

		it("gives no farm when the store breaks, and the right one afterwards", function()
			local saved = storeFullFarm()
			local server = cloud:AddServer()
			local isBroken = true
			local keeper = SaveKeeper.new({
				Schema = SCHEMA,
				Store = {
					Claim = function(key: string, holder: SaveTypes.Holder)
						assert(not isBroken, "the store broke")
						return server.Store.Claim(key, holder)
					end,
					KeepOriginal = server.Store.KeepOriginal,
				},
			})

			local save, refusal = keeper:Open(KEY)

			expect(save).toBeNil()
			expect(refusal).toBe(PLEASE_REJOIN)
			isBroken = false
			expect((keeper:Open(KEY))).toEqual(saved)
		end)
	end)

	it("puts a loaded save right: one part with an id, and values in range", function()
		local parts: { Types.PartRecord } = {
			{ u = "k01", t = "oilpan", at = "lost", c = 90, x = { oil = 45 } },
			{ u = "k01", t = "oilpan", at = "box:c1", c = 90 },
		}
		cloud.Texts[KEY] = HttpService:JSONEncode({
			schema = 4,
			player = { money = { cash = 300 } },
			farms = { main = { ids = { made = 1 }, parts = parts, vehicles = {} } },
		})

		expect(openAt(addServer()).farms.main.parts).toEqual({
			{ u = "k01", t = "oilpan", at = "lost", c = 90, x = { oil = 4.5 } },
		})
	end)

	describe("a bad save", function()
		it.each(BREAKS)(
			"is not written, and the last good one stays: %s",
			function(_words: any, breakIt: any)
				local saved = storeFullFarm()
				local server = addServer()
				local save = openAt(server)
				save.player.money.cash = 2000
				expect(server.Keeper:Write(KEY)).toBeNil()

				breakIt(save)

				expect(server.Keeper:Write(KEY)).never.toBeNil()
				server.Keeper:Close(KEY)
				saved.player.money.cash = 2000
				expect(openAt(addServer())).toEqual(saved)
			end
		)

		it("is written again as soon as the mistake is gone", function()
			local server = addServer()
			local save = openAt(server)
			save.player.money.cash = -5
			expect(server.Keeper:Write(KEY)).toContain("cash")

			save.player.money.cash = 5

			expect(server.Keeper:Write(KEY)).toBeNil()
			expect(HttpService:JSONDecode(cloud.Texts[KEY] :: string).player.money.cash).toBe(5)
		end)
	end)

	describe("a save that can't be written", function()
		it("is no trouble the first time, because it is tried again", function()
			local server = addServer()
			openAt(server)
			cloud.Failures = 1

			server.Keeper:Write(KEY)
			server.Keeper:Write(KEY)

			expect(server.Troubles).toEqual({})
		end)

		it("is trouble the second time, once, until a write is through", function()
			local server = addServer()
			openAt(server).player.money.cash = 77
			cloud.Failures = 3

			for _ = 1, 3 do
				server.Keeper:Write(KEY)
			end
			expect(server.Troubles).toEqual({ true })
			server.Keeper:Write(KEY)

			expect(server.Troubles).toEqual({ true, false })
			server.Crash()
			expect(openAt(addServer()).player.money.cash).toBe(77)
		end)

		it("is tried again by itself, with a longer wait each time", function()
			local server = addServer(nil, 0.1)
			openAt(server).player.money.cash = 77
			cloud.Failures = 2

			server.Keeper:Write(KEY)
			task.wait(0.2)
			expect(cloud.Failures).toBe(0)
			expect(server.Troubles).toEqual({ true })
			task.wait(0.3)

			expect(server.Troubles).toEqual({ true, false })
			server.Crash()
			expect(openAt(addServer()).player.money.cash).toBe(77)
		end)

		it("is not tried again once the player has left", function()
			local server = addServer(nil, 0.1)
			openAt(server)
			cloud.Failures = 1
			server.Keeper:Write(KEY)
			server.Keeper:Close(KEY)
			local save = openAt(addServer())
			save.player.money.cash = 5

			cloud.Failures = 1
			task.wait(0.3)

			expect(cloud.Failures).toBe(1)
		end)

		it("is trouble at once when a check fails, until it passes", function()
			local server = addServer()
			local save = openAt(server)

			save.player.money.cash = -1
			server.Keeper:Write(KEY)
			server.Keeper:Write(KEY)
			expect(server.Troubles).toEqual({ true })
			save.player.money.cash = 1
			server.Keeper:Write(KEY)

			expect(server.Troubles).toEqual({ true, false })
		end)
	end)

	describe("the switch that stops all writing", function()
		it("leaves what is stored as it is, also when the player leaves", function()
			local saved = storeFullFarm()
			local server = addServer()
			local save = openAt(server)
			server.Switch.IsOn = false
			save.player.money.cash = 0
			save.farms.main.parts = {}

			expect(server.Keeper:Write(KEY)).toBe("saving is switched off")
			server.Keeper:Close(KEY)

			expect(server.Troubles).toEqual({ true })
			expect(openAt(addServer())).toEqual(saved)
		end)

		it("is trouble for a save that has just opened, before any write", function()
			local server = addServer()
			server.Switch.IsOn = false
			openAt(server)

			server.Keeper:CheckSwitch(KEY)

			expect(server.Troubles).toEqual({ true })
			server.Switch.IsOn = true
			server.Keeper:Write(KEY)
			expect(server.Troubles).toEqual({ true, false })
		end)

		it("stores everything since then once it is on again", function()
			local server = addServer()
			local save = openAt(server)
			server.Switch.IsOn = false
			save.player.money.cash = 55
			server.Keeper:Write(KEY)

			server.Switch.IsOn = true
			server.Keeper:Write(KEY)

			expect(server.Troubles).toEqual({ true, false })
			server.Crash()
			expect(openAt(addServer()).player.money.cash).toBe(55)
		end)

		it("does not change a save from an older schema", function()
			cloud.Texts[KEY] = OldSaves.Texts[1]
			local server = addServer()
			server.Switch.IsOn = false

			openAt(server)
			server.Keeper:Close(KEY)

			expect(cloud.Texts[KEY]).toBe(OldSaves.Texts[1])
		end)
	end)

	it("opens nothing on a server where a system with a drawer is missing", function()
		local saved = storeFullFarm()
		local schema = table.clone(SCHEMA)
		schema.MustHave = { "Player.money", "Farm.stove" }
		local keeper = SaveKeeper.new({ Store = cloud:AddServer().Store, Schema = schema })

		local save, refusal = keeper:Open(KEY)

		expect(save).toBeNil()
		expect(refusal).toBe(PLEASE_REJOIN)
		expect(openAt(addServer())).toEqual(saved)
	end)

	describe("one server at a time", function()
		it("takes the save from the first server when a second one opens it", function()
			local first, second = addServer(), addServer()
			local save = openAt(first)
			save.player.money.cash = 450

			local taken = openAt(second)

			expect(taken.player.money.cash).toBe(450)
			expect(first.Lost).toEqual({ KEY })
			-- The first server's save is only a table by now.
			save.player.money.cash = 9999
			expect(first.Keeper:Write(KEY)).toContain("not open")
			first.Keeper:Close(KEY)
			taken.player.money.cash = 500
			second.Keeper:Close(KEY)
			expect(openAt(addServer()).player.money.cash).toBe(500)
			expect(second.Lost).toEqual({})
		end)

		it("still hands it over when the first server's game makes an error", function()
			local server = cloud:AddServer()
			local first = SaveKeeper.new({
				Store = server.Store,
				Schema = SCHEMA,
				OnLost = function()
					error("a made-up error, such as kicking a player who has gone")
				end,
			})
			local save = first:Open(KEY) :: Save
			save.player.money.cash = 450

			expect(openAt(addServer()).player.money.cash).toBe(450)
			expect((first:Open(KEY) :: Save).player.money.cash).toBe(450)
		end)

		it("opens a crashed server's save as it was last written", function()
			local first = addServer()
			local save = openAt(first)
			save.player.money.cash = 450
			first.Keeper:Write(KEY)
			save.player.money.cash = 9999
			first.Crash()

			expect(openAt(addServer()).player.money.cash).toBe(450)
		end)

		it("gives no farm when another server takes the save during the opening", function()
			cloud.Texts[KEY] = OldSaves.Texts[1]
			local server, other = cloud:AddServer(), addServer()
			local keeper = SaveKeeper.new({
				Schema = SCHEMA,
				Store = {
					Claim = server.Store.Claim,
					-- The other server comes while the original is put away.
					KeepOriginal = function(key: string, original: SaveTypes.RawSave)
						openAt(other)
						return server.Store.KeepOriginal(key, original)
					end,
				},
			})

			local save, refusal = keeper:Open(KEY)

			expect(save).toBeNil()
			expect(refusal).toBe(PLEASE_REJOIN)
		end)
	end)

	describe("a player who leaves while the save opens", function()
		it("gets nothing opened behind them", function()
			local server = addServer()
			openAt(server).player.money.cash = 450
			cloud.Failures = 3
			server.Keeper:Close(KEY)
			-- They are back while that last write is tried again, and leave.
			local save: Save?, refusal: string? = nil, nil
			task.spawn(function()
				save, refusal = server.Keeper:Open(KEY)
			end)
			server.Keeper:Close(KEY)

			while refusal == nil and save == nil do
				task.wait()
			end

			expect(save).toBeNil()
			-- That last write still gets through, and nobody holds the save then.
			while cloud.Holds[KEY] do
				task.wait()
			end
			expect(openAt(addServer()).player.money.cash).toBe(450)
			expect(server.Lost).toEqual({})
		end)

		it("leaves the save free when it comes too late", function()
			local saved = storeFullFarm()
			local server = cloud:AddServer()
			local keeper: SaveKeeper.SaveKeeper
			keeper = SaveKeeper.new({
				Schema = SCHEMA,
				Store = {
					Claim = function(key: string, holder: SaveTypes.Holder)
						local session, raw = server.Store.Claim(key, holder)
						keeper:Close(KEY)
						return session, raw
					end,
					KeepOriginal = server.Store.KeepOriginal,
				},
			})

			expect((keeper:Open(KEY))).toBeNil()

			expect(cloud.Holds[KEY]).toBeNil()
			expect(openAt(addServer())).toEqual(saved)
		end)

		it("can be back before the server knows that they left", function()
			local server = addServer()
			openAt(server).player.money.cash = 450
			local save: Save? = nil
			task.spawn(function()
				save = server.Keeper:Open(KEY)
			end)

			-- This is about their first visit, whose save is still open.
			server.Keeper:Close(KEY)

			while save == nil do
				task.wait()
			end
			expect((save :: Save).player.money.cash).toBe(450)
		end)
	end)

	-- ProfileStore's issue 25: without the wait, the player would get the save
	-- from before the last write, and that write would be lost.
	describe("the quick rejoin", function()
		it("waits for this server's own last write", function()
			local server = addServer()
			local save = openAt(server)
			save.player.money.cash = 500
			server.Keeper:Write(KEY)
			save.player.money.cash = 450
			cloud.Failures = 3
			server.Keeper:Close(KEY)
			expect(HttpService:JSONDecode(cloud.Texts[KEY] :: string).player.money.cash).toBe(500)

			expect(openAt(server).player.money.cash).toBe(450)
		end)

		it("gives no farm when that write stays stuck", function()
			local server = cloud:AddServer()
			local claims = 0
			local keeper = SaveKeeper.new({
				Schema = SCHEMA,
				LongestWait = 0.05,
				Store = {
					Claim = function(key: string, holder: SaveTypes.Holder)
						claims += 1
						return server.Store.Claim(key, holder)
					end,
					KeepOriginal = server.Store.KeepOriginal,
				},
			})
			local save = keeper:Open(KEY) :: Save
			save.player.money.cash = 450
			cloud.Failures = math.huge
			keeper:Close(KEY)

			local reopened, refusal = keeper:Open(KEY)

			expect(reopened).toBeNil()
			expect(refusal).toBe(PLEASE_REJOIN)
			-- It never asked the store again, which would have dropped the write.
			-- So the write is still on its way, and nothing is lost.
			expect(claims).toBe(1)
			cloud.Failures = 0
			expect(openAt(addServer(5)).player.money.cash).toBe(450)
		end)
	end)
end)
