--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const JobsDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/Implementation/JobsDrawer"
)
const LogModel =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/Implementation/LogModel")
const MoneyDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/MoneyDrawer"
)
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

type Clock = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockServerService"
))
type Economy =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
	))
type Items = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
))
type Jobs = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobServerService"
))
type Logs = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/LogsServerService"
))
type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))

-- What a device was told last, by the message, and what stood on its screen
type Screen = { Told: { [string]: { any } }, Count: number, Words: { string } }

-- A Unix time, while the server's clock shows 07:30
const NOW = 1000000
-- High up, away from everything that stands in a place
const PILE = CFrame.new(0, 2000, 0)
-- The vans of Anna's farm and of Ben's
const ANNAS_VAN, BENS_VAN = "a.van", "b.van"

local clock: Clock
local economy: Economy
local items: Items
local jobs: Jobs
local logs: Logs
local saves: Saves
local anna: Player
local ben: Player
local screens: { [Player]: Screen } = {}
-- What a test made, to destroy after it
local made: { Instance } = {}

-- A table that stands in for a player at the pile, as specs cannot make a real one. Their
-- save is open.
local function newPlayer(userId: number, name: string): Player
	local body = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.CFrame = PILE
	root.Parent = body
	body.PrimaryPart = root
	Instance.new("Humanoid").Parent = body
	body.Parent = workspace
	table.insert(made, body)
	local attributes = Instance.new("Folder")
	local player: Player = {
		UserId = userId,
		Name = name,
		Parent = game,
		Character = body,
		Kick = function() end,
		SetAttribute = function(_self: any, key: string, value: any)
			attributes:SetAttribute(key, value)
		end,
		GetAttribute = function(_self: any, key: string): any
			return attributes:GetAttribute(key)
		end,
	} :: any
	screens[player] = { Told = {}, Count = 0, Words = {} }
	saves:OpenAsync(player)
	return player
end

local function lastWords(player: Player): string?
	local words = screens[player].Words
	return words[#words]
end

local function idInHands(player: Player): string?
	local item = items:GetCarried(player)
	return if item then item.Record.u else nil
end

-- Has the letters done and the job taken.
local function start(player: Player)
	jobs:FinishLetters(player, NOW)
	logs:TakeJob(player, NOW)
end

-- Takes a log from the pile, and gives its id.
local function fetch(player: Player): string
	logs:Fetch(player, PILE, NOW)
	return assert(idInHands(player), `{player.Name} got no log`)
end

local function bringSome(player: Player, count: number)
	for _ = 1, count do
		fetch(player)
		logs:Bring(player, NOW)
	end
end

-- A van beside the pile
local function addVan(id: string)
	local van = Instance.new("Model")
	local root = Instance.new("Part")
	root.Anchored = true
	root.CFrame = PILE * CFrame.new(0, 0, 5)
	root.Parent = van
	van.PrimaryPart = root
	for number = 1, 4 do
		local point = Instance.new("Attachment")
		point.Name = `cargo_{number}`
		point.Parent = root
	end
	van.Parent = workspace
	table.insert(made, van)
	items:AddCargo(id, van)
end

-- Puts somebody so many studs from the pile and the vans.
local function move(player: Player, studs: number)
	local body = player.Character :: Model
	body:PivotTo(PILE * CFrame.new(studs, 0, 0))
end

-- Has somebody pick up what another one just put down.
local function handOver(from: Player, to: Player)
	local uid = assert(idInHands(from), `{from.Name} has nothing`)
	items:Drop(from)
	items:PickUp(to, uid)
	assert(idInHands(to) == uid, `{to.Name} didn't get it`)
end

beforeEach(function()
	-- The services remember their players and things.
	jest.resetModules()
	screens = {}
	local net: any = require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	)
	net.Send = function(_self: any, name: string, player: Player, first: any, ...: any)
		local screen = screens[player]
		if name == "Delta" and (first == "logs" or first == "board") then
			screen.Told[first] = { ... }
			screen.Count += 1
		elseif name == "Notify" then
			local _, words = ...
			table.insert(screen.Words, words)
		end
	end
	saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	economy = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
	)
	clock = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockServerService"
	)
	items = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
	)
	jobs = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobServerService"
	)
	logs = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/LogsServerService"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	economy:Use(MoneyDrawer)
	jobs:Use(JobsDrawer)
	logs:SetModel(function(): Model
		local log = LogModel.new()
		table.insert(made, log)
		return log
	end)
	items.Moved:Connect(function(uid: string, _at: string, player: Player?)
		logs:SeeMoved(uid, player, NOW)
	end)
	clock:Init()
	anna = newPlayer(10, "Anna")
	ben = newPlayer(11, "Ben")
end)

afterEach(function()
	for _, thing in made do
		thing:Destroy()
	end
	table.clear(made)
	local folder = workspace:FindFirstChild("CarParts")
	if folder and #folder:GetChildren() == 0 then
		folder:Destroy()
	end
	workspace:SetAttribute("ClockZero", nil)
end)

describe("the logs on the board", function()
	it("are there for who has done the letters, and for nobody else", function()
		expect(logs:AreOnBoard(anna, NOW)).toBe(false)
		logs:TakeJob(anna, NOW)
		expect(lastWords(anna)).toBe("Post Mirja's letters first")
		expect(logs:GetBrought(anna)).toBeNil()

		jobs:FinishLetters(anna, NOW)
		expect(logs:AreOnBoard(anna, NOW)).toBe(true)
		logs:TakeJob(anna, NOW)
		expect(lastWords(anna)).toBe("Fetch 8 logs. Follow the yellow mark.")
		expect(logs:GetBrought(anna)).toBe(0)
		expect(logs:AreOnBoard(anna, NOW)).toBe(false)
	end)

	it("aren't given out twice", function()
		start(anna)
		bringSome(anna, 1)
		logs:TakeJob(anna, NOW)
		expect(lastWords(anna)).toBe("You still have 7 logs to bring")
		bringSome(anna, 6)
		logs:TakeJob(anna, NOW)
		expect(lastWords(anna)).toBe("You still have a log to bring")
		expect(logs:GetBrought(anna)).toBe(7)
	end)

	it("are gone after the eighth, until the next morning", function()
		start(anna)
		bringSome(anna, 8)
		expect(logs:GetBrought(anna)).toBeNil()
		expect(logs:AreOnBoard(anna, NOW)).toBe(false)
		logs:TakeJob(anna, NOW)
		expect(lastWords(anna)).toBe("No more logs today. New ones come at 07:00")

		clock:MoveTo(7.1)
		expect(logs:AreOnBoard(anna, NOW)).toBe(true)
		logs:TakeJob(anna, NOW)
		expect(logs:GetBrought(anna)).toBe(0)
	end)

	it("ask for a moment while the save isn't open", function()
		saves:Close(anna)
		logs:TakeJob(anna, NOW)
		expect(lastWords(anna)).toBe("One moment, please.")
		expect(logs:GetBrought(anna)).toBeNil()
		expect(logs:AreOnBoard(anna, NOW)).toBe(false)
	end)
end)

describe("the next work", function()
	it("has no hour while there is some, or while the pay is due", function()
		expect(logs:GetNextWork(anna, NOW)).toBeNil()
		jobs:TakeLetters(anna, NOW)
		expect(logs:GetNextWork(anna, NOW)).toBeNil()
		start(anna)
		expect(logs:GetNextWork(anna, NOW)).toBeNil()
		bringSome(anna, 7)
		expect(logs:GetNextWork(anna, NOW)).toBeNil()
	end)

	it("comes in the morning, and the device knows the hour", function()
		start(anna)
		bringSome(anna, 8)

		expect(logs:GetNextWork(anna, NOW)).toBe("07:00")
		expect(screens[anna].Told.board).toEqual({ false, false, "07:00" } :: { any })

		clock:MoveTo(7.1)
		expect(logs:GetNextWork(anna, NOW)).toBeNil()
		logs:Update(NOW)
		expect(screens[anna].Told.board).toEqual({ true, true })
	end)

	it("keeps its hour on another server, where the save counts only whole seconds", function()
		start(anna)
		bringSome(anna, 8)
		logs:RemovePlayer(anna)
		jobs:RemovePlayer(anna)

		local hour = logs:GetNextWork(anna, NOW)
		expect(string.match(hour or "", "^0[67]:%d%d$")).toBe(hour)
		expect(logs:GetNextWork(anna, NOW + 1)).toBe(hour)
		-- The clock of a server can jump, and the hour goes with it.
		clock:MoveTo(12)
		expect(logs:GetNextWork(anna, NOW)).never.toBe(hour)
	end)

	it("is unknown while the save isn't open", function()
		saves:Close(anna)
		expect(logs:GetNextWork(anna, NOW)).toBeNil()
	end)
end)

describe("a log on the rack", function()
	it("is paid at once with 10 D, and is gone from the hands", function()
		local paid: { { any } } = {}
		start(anna)
		jobs.Paid:Connect(function(player: Player, id: string, pay: number)
			table.insert(paid, { player.UserId, id, pay } :: { any })
		end)
		local cash = economy:GetCash(anna) :: number
		local uid = fetch(anna)
		expect(screens[anna].Told.logs).toEqual({ 0, 1, true } :: { any })

		logs:Bring(anna, NOW)

		expect(economy:GetCash(anna)).toBe(cash + 10)
		expect(paid).toEqual({ { 10, "logs", 10 } :: { any } })
		expect(logs:GetBrought(anna)).toBe(1)
		expect(items:GetCarried(anna)).toBeNil()
		expect(items:Find(uid)).toBeNil()
		expect(screens[anna].Told.logs).toEqual({ 1, 0, false } :: { any })
	end)

	it("ends the job when it is the eighth", function()
		start(anna)
		local cash = economy:GetCash(anna) :: number
		bringSome(anna, 7)
		expect(jobs:HasDone(anna, "logs")).toBe(false)

		bringSome(anna, 1)

		expect(economy:GetCash(anna)).toBe(cash + 80)
		expect(jobs:HasDone(anna, "logs")).toBe(true)
		expect(lastWords(anna)).toBe("All 8 logs. New ones come at 07:00.")
	end)

	it("counts for whoever puts it there, and only with the job", function()
		start(anna)
		local uid = fetch(anna)
		handOver(anna, ben)
		local cash = economy:GetCash(ben) :: number

		logs:Bring(ben, NOW)
		expect(lastWords(ben)).toBe("Post Mirja's letters first")
		jobs:FinishLetters(ben, NOW)
		logs:Bring(ben, NOW)
		expect(lastWords(ben)).toBe("Take this job at Mirja's board first")
		expect(economy:GetCash(ben)).toBe(cash + 80)
		expect(idInHands(ben)).toBe(uid)

		logs:TakeJob(ben, NOW)
		expect(screens[ben].Told.logs).toEqual({ 0, 1, true } :: { any })
		logs:Bring(ben, NOW)
		expect(economy:GetCash(ben)).toBe(cash + 90)
		expect(logs:GetBrought(ben)).toBe(1)
		expect(logs:GetBrought(anna)).toBe(0)
	end)

	it("isn't taken from who has brought all of today", function()
		start(anna)
		start(ben)
		bringSome(anna, 8)
		local uid = fetch(ben)
		handOver(ben, anna)
		logs:Bring(anna, NOW)
		expect(lastWords(anna)).toBe("No more logs today. New ones come at 07:00")
		expect(idInHands(anna)).toBe(uid)
	end)

	it("needs a log in the hands", function()
		start(anna)
		local cash = economy:GetCash(anna)
		logs:Bring(anna, NOW)
		expect(economy:GetCash(anna)).toBe(cash)
		expect(logs:GetBrought(anna)).toBe(0)
	end)
end)

describe("a day with the logs", function()
	it("goes on where somebody stopped who left", function()
		start(anna)
		bringSome(anna, 5)
		local uid = fetch(anna)
		logs:RemovePlayer(anna)
		jobs:RemovePlayer(anna)
		expect(items:Find(uid)).toBeNil()
		saves:Close(anna)
		saves:OpenAsync(anna)

		logs:AddPlayer(anna, NOW + 60)
		expect(screens[anna].Told.board).toEqual({ false, true })
		logs:TakeJob(anna, NOW + 60)
		expect(lastWords(anna)).toBe("Fetch 3 logs. Follow the yellow mark.")
		bringSome(anna, 3)
		expect(logs:GetBrought(anna)).toBeNil()
		expect(logs:AreOnBoard(anna, NOW + 60)).toBe(false)
	end)

	it("goes on over the morning for who is in the middle of it", function()
		start(anna)
		bringSome(anna, 3)
		clock:MoveTo(7.1)
		expect(logs:GetBrought(anna)).toBe(3)
		bringSome(anna, 5)
		expect(logs:GetBrought(anna)).toBeNil()
		expect(lastWords(anna)).toBe("All 8 logs. The board has new ones.")
		-- Those are the logs of the new day.
		expect(logs:AreOnBoard(anna, NOW)).toBe(true)
		logs:TakeJob(anna, NOW)
		bringSome(anna, 8)
		expect(logs:AreOnBoard(anna, NOW)).toBe(false)
		clock:MoveTo(7.1)
		expect(logs:AreOnBoard(anna, NOW)).toBe(true)
	end)
end)

describe("the woodpile", function()
	it("gives nothing without the job, or into full hands", function()
		logs:Fetch(anna, PILE, NOW)
		expect(items:GetCarried(anna)).toBeNil()
		start(anna)
		local uid = fetch(anna)
		logs:Fetch(anna, PILE, NOW)
		expect(idInHands(anna)).toBe(uid)
	end)

	it("takes the farthest log back when too many lie around", function()
		start(anna)
		local uids: { string } = {}
		for number = 1, 8 do
			local uid = fetch(anna)
			local item = items:GetCarried(anna)
			items:Drop(anna)
			if item then
				-- The third one is the farthest.
				local studs = if number == 3 then 500 else 20 * number
				item.Model:PivotTo(PILE * CFrame.new(studs, 0, 0))
			end
			table.insert(uids, uid)
		end

		fetch(anna)

		for number, uid in uids do
			expect({ number, items:Find(uid) ~= nil } :: { any }).toEqual(
				{ number, number ~= 3 } :: { any }
			)
		end
	end)

	it("gives no more once the rest is on the van", function()
		addVan(ANNAS_VAN)
		start(anna)
		bringSome(anna, 7)
		local uid = fetch(anna)
		items:Store(anna, uid, `cargo:{ANNAS_VAN}:1`)
		expect(screens[anna].Told.logs).toEqual({ 7, 1, false } :: { any })

		-- It is her van, wherever it stands.
		move(anna, 1000)
		logs:Fetch(anna, PILE, NOW)

		expect(lastWords(anna)).toBe("You have all the logs you need")
		expect(items:GetCarried(anna)).toBeNil()
		expect(items:Find(uid)).never.toBeNil()
	end)

	it("counts a friend's van too, until it is gone", function()
		addVan(BENS_VAN)
		start(anna)
		bringSome(anna, 7)
		local uid = fetch(anna)
		items:Store(anna, uid, `cargo:{BENS_VAN}:1`)
		expect(screens[anna].Told.logs).toEqual({ 7, 1, false } :: { any })
		logs:Fetch(anna, PILE, NOW)
		expect(lastWords(anna)).toBe("You have all the logs you need")

		move(anna, 1000)
		logs:Update(NOW)
		expect(screens[anna].Told.logs).toEqual({ 7, 0, false } :: { any })
		bringSome(anna, 1)
		expect(logs:GetBrought(anna)).toBeNil()
		-- The one on Ben's van stays there for him.
		expect(items:Find(uid)).never.toBeNil()
	end)

	it("gives another one for a log in somebody else's hands", function()
		start(anna)
		bringSome(anna, 7)
		local uid = fetch(anna)
		handOver(anna, ben)
		expect(screens[anna].Told.logs).toEqual({ 7, 0, false } :: { any })
		bringSome(anna, 1)
		expect(logs:GetBrought(anna)).toBeNil()
		expect(idInHands(ben)).toBe(uid)
	end)

	it("doesn't let others collect more than 8 of one player's logs", function()
		local vans = { "b.1", "b.2" }
		for _, id in vans do
			addVan(id)
		end
		start(anna)
		move(anna, 1000)
		local uids: { string } = {}
		for number = 0, 7 do
			local uid = fetch(anna)
			items:PutInHands(ben, assert(items:TakeFromHands(anna)))
			items:Store(ben, uid, `cargo:{vans[number // 4 + 1]}:{number % 4 + 1}`)
			table.insert(uids, uid)
		end
		local function countLeft(): number
			local count = 0
			for _, uid in uids do
				count += if items:Find(uid) then 1 else 0
			end
			return count
		end
		expect(countLeft()).toBe(8)
		fetch(anna)
		expect(countLeft()).toBe(7)
	end)
end)

describe("the logs in the world", function()
	it("go with their farm, and those of others stay", function()
		start(anna)
		start(ben)
		local annas, bens = fetch(anna), fetch(ben)
		logs:CloseFarm(ThingId.farmOfPlayer(10))
		expect(items:Find(annas)).toBeNil()
		expect(items:GetCarried(anna)).toBeNil()
		expect(items:Find(bens)).never.toBeNil()
		expect(idInHands(ben)).toBe(bens)
	end)

	it("go to a friend for one of theirs that somebody brought", function()
		start(anna)
		start(ben)
		bringSome(anna, 7)
		local annas = fetch(anna)
		items:Drop(anna)
		fetch(ben)
		handOver(ben, anna)

		-- It is her last one, and Ben needs one for it.
		logs:Bring(anna, NOW)

		expect(logs:GetBrought(anna)).toBeNil()
		expect(items:Find(annas)).never.toBeNil()
		logs:RemovePlayer(ben)
		expect(items:Find(annas)).toBeNil()
	end)

	it("go with the last one that is brought, but not out of a friend's hands", function()
		start(anna)
		start(ben)
		local spare = fetch(ben)
		handOver(ben, anna)
		bringSome(ben, 8)
		expect(logs:GetBrought(ben)).toBeNil()
		expect(idInHands(anna)).toBe(spare)

		-- Ben needs none any more for the one that she brings.
		items:Drop(anna)
		bringSome(anna, 7)
		local own = fetch(anna)
		items:Drop(anna)
		items:PickUp(anna, spare)
		logs:Bring(anna, NOW)
		expect(logs:GetBrought(anna)).toBeNil()
		expect(items:Find(own)).toBeNil()
	end)
end)

describe("a device", function()
	it("hears only what it doesn't know yet", function()
		logs:AddPlayer(anna, NOW)
		expect(screens[anna].Told).toEqual({
			board = { true, false },
			logs = { [2] = 0, [3] = false } :: { any },
		})
		local count = screens[anna].Count
		logs:Update(NOW)
		logs:Update(NOW + 1)
		expect(screens[anna].Count).toBe(count)

		-- The letters are gone from the board, and the logs come.
		jobs:FinishLetters(anna, NOW + 2)
		logs:Update(NOW + 2)
		expect(screens[anna].Count).toBe(count + 1)
		expect(screens[anna].Told.board).toEqual({ false, true })
	end)
end)
