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
const MoneyDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/MoneyDrawer"
)
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")

type Economy =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
	))
type Jobs = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobServerService"
))
type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))
type Clock = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockServerService"
))

-- A Unix time, for the moment the letters are taken
const START = 1000000

local jobs: Jobs
local economy: Economy
local saves: Saves
local clock: Clock
local anna: Player
local root: Part
local body: Model
local humanoid: Humanoid
-- The last letters message to a device: the houses left, and the seconds to the
-- pay.
local shown: { Left: { number }?, Pay: number? } = {}
-- What a device got to know of the next letters on the board, message by message
local hours: { string } = {}
local refusals: { string } = {}

local function mailboxAt(house: number): Vector3
	return Vector3.new(house * 100, 0, 0)
end

-- Walks to a mailbox and posts there.
local function postAt(house: number, now: number)
	root.CFrame = CFrame.new(mailboxAt(house) + Vector3.new(4, 0, 0))
	jobs:Post(anna, house, now)
end

local function postAll(now: number)
	for house = 1, 6 do
		postAt(house, now)
	end
end

beforeEach(function()
	jest.resetModules()
	local net: any = require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	)
	shown, hours, refusals = {}, {}, {}
	net.Send = function(_self: any, name: string, _player: Player, ...: any)
		local first, second, third = ...
		if name == "Delta" and first == "letters" then
			shown = { Left = if second then table.clone(second) else nil, Pay = third }
		elseif name == "Delta" and first == "board" then
			table.insert(hours, second or "none")
		elseif name == "Notify" then
			table.insert(refusals, third)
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
	jobs = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobServerService"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	economy:Use(MoneyDrawer)
	jobs:Use(JobsDrawer)
	for house = 1, 6 do
		jobs:AddMailbox(house, mailboxAt(house))
	end

	body = Instance.new("Model")
	root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.Parent = body
	body.PrimaryPart = root
	humanoid = Instance.new("Humanoid")
	humanoid.Parent = body
	body.Parent = workspace
	-- A table that stands in for a player, as specs cannot make a real one.
	anna = {
		UserId = 10,
		Name = "Anna",
		Parent = game,
		Character = body,
		Kick = function() end,
	} :: any
	saves:OpenAsync(anna)
end)

afterEach(function()
	body:Destroy()
	workspace:SetAttribute("ClockZero", nil)
end)

describe("JobServerService", function()
	it("pays 80 D for the last of the six letters", function()
		local paid: { { any } } = {}
		jobs.Paid:Connect(function(player: Player, id: string, pay: number)
			table.insert(paid, { player.UserId, id, pay } :: { any })
		end)
		jobs:TakeLetters(anna, START)
		expect(shown).toEqual({ Left = { 1, 2, 3, 4, 5, 6 } })
		for house = 1, 5 do
			postAt(house, START + 100)
		end
		expect(shown).toEqual({ Left = { 6 } })
		expect(economy:GetCash(anna)).toBe(300)
		expect(jobs:HasDone(anna, "starter")).toBe(false)

		postAt(6, START + 120)
		expect(shown).toEqual({})
		expect(economy:GetCash(anna)).toBe(380)
		expect(jobs:HasDone(anna, "starter")).toBe(true)
		expect(paid).toEqual({ { 10, "starter", 80 } :: { any } })
	end)

	it("lets a fast one wait for the pay until 90 seconds are over", function()
		jobs:TakeLetters(anna, START)
		expect(jobs:IsPayDue(anna)).toBe(false)
		postAll(START + 60)
		expect(shown).toEqual({ Left = {}, Pay = 30 })
		jobs:Update(START + 89)
		expect(economy:GetCash(anna)).toBe(300)
		expect(jobs:IsPayDue(anna)).toBe(true)
		jobs:Update(START + 90)
		jobs:Update(START + 91)
		expect(economy:GetCash(anna)).toBe(380)
		expect(jobs:IsPayDue(anna)).toBe(false)
	end)

	it("pays somebody who left before the 90 seconds when they come back", function()
		jobs:TakeLetters(anna, START)
		postAll(START + 60)
		jobs:TakeLetters(anna, START + 61)
		expect(refusals).toEqual({ "Your pay comes in a moment" })
		jobs:RemovePlayer(anna)
		saves:Close(anna)
		saves:OpenAsync(anna)

		jobs:AddPlayer(anna, START + 80)
		expect(shown).toEqual({ Left = {}, Pay = 10 })
		expect(jobs:HasDone(anna, "starter")).toBe(false)
		jobs:Update(START + 90)
		expect(economy:GetCash(anna)).toBe(380)
		expect(jobs:HasDone(anna, "starter")).toBe(true)
		-- The save remembers that too.
		jobs:RemovePlayer(anna)
		saves:Close(anna)
		saves:OpenAsync(anna)
		jobs:AddPlayer(anna, START + 200)
		jobs:Update(START + 201)
		expect(economy:GetCash(anna)).toBe(380)
		expect(jobs:HasDone(anna, "starter")).toBe(true)
	end)

	it("has the letters on the board until somebody takes them, and again next morning", function()
		expect(jobs:AreOnBoard(anna, START)).toBe(true)
		jobs:TakeLetters(anna, START)
		expect(jobs:AreOnBoard(anna, START)).toBe(false)
		-- They wait for the pay, and then for the morning.
		postAll(START + 60)
		expect(jobs:AreOnBoard(anna, START + 60)).toBe(false)
		jobs:Update(START + 90)
		expect(jobs:AreOnBoard(anna, START + 90)).toBe(false)
		jobs:BringBack(anna)
		expect(jobs:AreOnBoard(anna, START + 90)).toBe(true)
	end)

	it("asks for a moment while the save isn't open", function()
		saves:Close(anna)
		jobs:TakeLetters(anna, START)
		expect(refusals).toEqual({ "One moment, please." })
		expect(jobs:GetLetters(anna)).toBeNil()
		expect(jobs:AreOnBoard(anna, START)).toBe(false)
		expect(jobs:HasDone(anna, "starter")).toBe(false)
	end)

	it("posts nothing from far away, from a seat, or without letters", function()
		postAt(1, START)
		expect(jobs:GetLetters(anna)).toBeNil()

		jobs:TakeLetters(anna, START)
		humanoid.Sit = true
		postAt(1, START)
		humanoid.Sit = false
		root.CFrame = CFrame.new(mailboxAt(1) + Vector3.new(11.5, 0, 0))
		jobs:Post(anna, 1, START)
		jobs:Post(anna, 7, START)
		expect(jobs:GetLetters(anna)).toEqual({ 1, 2, 3, 4, 5, 6 })
	end)

	it("gives no second bag while letters are left", function()
		jobs:TakeLetters(anna, START)
		postAt(3, START + 10)
		jobs:TakeLetters(anna, START + 20)
		expect(refusals).toEqual({ "You still have 5 letters to post" })
		expect(jobs:GetLetters(anna)).toEqual({ 1, 2, 4, 5, 6 })
	end)

	it("has new letters in the next in-game morning, and not before", function()
		-- The clock stands at 07:30, so the morning is a whole day less half an
		-- hour away: 15.5 slow hours and 8 fast ones, and an hour from 6 to 7.
		clock:Init()
		jobs:TakeLetters(anna, START)
		postAll(START + 100)
		jobs:TakeLetters(anna, START + 101)
		expect(refusals).toEqual({ "No more letters today. New ones come at 07:00" })
		expect(jobs:GetLetters(anna)).toBeNil()

		-- 1,462.5 seconds, on this server or on another one
		jobs:RemovePlayer(anna)
		jobs:TakeLetters(anna, START + 100 + 1460)
		expect(jobs:GetLetters(anna)).toBeNil()
		-- The other server's clock still shows 07:30, and three seconds later.
		expect(refusals[2]).toBe("No more letters today. New ones come at 07:32")
		jobs:TakeLetters(anna, START + 100 + 1464)
		expect(jobs:GetLetters(anna)).toEqual({ 1, 2, 3, 4, 5, 6 })
	end)

	it("has them as well when the clock jumps to the morning", function()
		clock:Init()
		jobs:TakeLetters(anna, START)
		postAll(START + 100)
		clock:MoveTo(7.1)
		jobs:TakeLetters(anna, START + 101)
		expect(jobs:GetLetters(anna)).toEqual({ 1, 2, 3, 4, 5, 6 })
	end)

	it("has no hour for new letters while there is some work, or the pay is due", function()
		expect(jobs:GetNextWork(anna, START)).toBeNil()
		jobs:TakeLetters(anna, START)
		expect(jobs:GetNextWork(anna, START)).toBeNil()
		postAll(START + 60)
		expect(jobs:GetNextWork(anna, START + 60)).toBeNil()
		jobs:Update(START + 60)
		expect(hours).toEqual({})
		saves:Close(anna)
		expect(jobs:GetNextWork(anna, START + 100)).toBeNil()
	end)

	it("tells the device once when new letters come, and when they are there", function()
		clock:Init()
		jobs:AddPlayer(anna, START)
		jobs:TakeLetters(anna, START)
		postAll(START + 100)
		expect(jobs:GetNextWork(anna, START + 100)).toBe("07:00")
		jobs:Update(START + 101)
		jobs:Update(START + 102)
		expect(hours).toEqual({ "07:00" })

		clock:MoveTo(7.1)
		jobs:Update(START + 103)
		jobs:Update(START + 104)
		expect(jobs:GetNextWork(anna, START + 104)).toBeNil()
		expect(hours).toEqual({ "07:00", "none" })
	end)

	it("keeps the hour on another server, where the save counts only whole seconds", function()
		clock:Init()
		jobs:TakeLetters(anna, START)
		postAll(START + 100)
		jobs:RemovePlayer(anna)

		jobs:AddPlayer(anna, START + 101)
		expect(#hours).toBe(1)
		expect(string.match(hours[1], "^0[67]:%d%d$")).toBe(hours[1])
		jobs:Update(START + 102)
		jobs:Update(START + 103)
		expect(#hours).toBe(1)
		-- The clock of a server can jump, and the hour goes with it.
		clock:MoveTo(12)
		jobs:Update(START + 104)
		expect(#hours).toBe(2)
	end)

	it("forgets the letters of a player who leaves", function()
		jobs:TakeLetters(anna, START)
		jobs:RemovePlayer(anna)
		expect(jobs:GetLetters(anna)).toBeNil()
	end)
end)
