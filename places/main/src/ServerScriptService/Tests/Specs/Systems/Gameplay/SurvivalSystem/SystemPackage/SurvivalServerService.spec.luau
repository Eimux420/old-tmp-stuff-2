--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const WarmthDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/Implementation/WarmthDrawer"
)

type Survival =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
	))
type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))

local survival: Survival
local saves: Saves
local anna: Player
-- The last value of every message to Anna's device, by name
local screen: { [string]: number } = {}
local messages = 0
local slowDown: any = nil
-- What the use system was told that Anna does
local state: string? = nil
local fainted: { string } = {}

-- A table that stands in for a player, as specs cannot make a real one.
local function newPlayer(userId: number): Player
	local attributes: { [string]: any } = {}
	return {
		UserId = userId,
		Name = `Player{userId}`,
		Parent = game,
		Character = { PrimaryPart = { Position = Vector3.zero } },
		Kick = function() end,
		GetAttribute = function(_self: any, name: string)
			return attributes[name]
		end,
		SetAttribute = function(_self: any, name: string, value: any)
			attributes[name] = value
		end,
	} :: any
end

local function live(seconds: number)
	for _ = 1, seconds do
		survival:Update(1)
	end
end

local function warmth(): number
	local bars = survival:GetBars(anna)
	assert(bars, "Anna's save is open")
	return bars.Warmth
end

beforeEach(function()
	-- The services remember their players and saves.
	jest.resetModules()
	survival = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
	)
	local clock: any = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
	)
	clock.GetAir = function()
		return -15
	end
	local net: any = require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	)
	screen, messages = {}, 0
	net.Send = function(_self: any, _remote: string, _player: Player, name: string, value: number)
		screen[name] = value
		messages += 1
	end
	local use: any = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
	)
	slowDown, state = nil, nil
	use.SetState = function(_self: any, _player: Player, _who: string, new: string?)
		state = new
	end
	use.SlowDown = function(_self: any, _player: Player, _reason: string, new: any)
		slowDown = new
	end
	saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	survival:Use(WarmthDrawer)
	survival:Init()
	fainted = {}
	survival.Fainted:Connect(function(_player: Player, need: string)
		table.insert(fainted, need)
	end)
	anna = newPlayer(10)
	saves:OpenAsync(anna)
end)

describe("SurvivalServerService", function()
	it("starts a new player half warm and a little hungry, and shows it", function()
		expect(warmth()).toBe(55)
		expect(screen.warmth).toBe(55)
		expect(screen.hunger).toBe(75)
		expect(anna:GetAttribute("WarmthStage")).toBe("Warm")
	end)

	it("cools a new player by 8.75% a minute at -15 °C", function()
		live(60)
		expect(warmth()).toBeCloseTo(46.25, 2)
		expect(screen.warmth).toBe(47)
		expect(screen.warmthChange).toBe(-9)
		expect(anna:GetAttribute("WarmthStage")).toBe("Chilly")
	end)

	it("cools half as fast when the live setting says so, and warms as before", function()
		local settings: any = require(
			"@game/ServerScriptService/Modules/Systems/Core/LiveConfigSystem/SystemPackage/LiveConfigServerService"
		)
		settings:Try("ColdPercent", 50)
		live(60)
		expect(warmth()).toBeCloseTo(50.63, 1)

		survival:AddShelter(function()
			return 22
		end)
		live(1)
		expect(screen.warmthChange).toBe(21)
	end)

	it.each({ { "ColdPercent", "Warmth" }, { "HungerPercent", "Hunger" } })(
		"still lets a player faint when a live setting slows the loss: %s",
		function(setting: any, need: any)
			local settings: any = require(
				"@game/ServerScriptService/Modules/Systems/Core/LiveConfigSystem/SystemPackage/LiveConfigServerService"
			)
			settings:Try(setting, 50)
			if need == "Hunger" then
				survival:AddShelter(function()
					return 22
				end)
			end
			local gains: any = { [need] = 1 - (survival:GetBars(anna) :: any)[need] }
			survival:Give(anna, gains)

			live(5 * 60)

			expect(fainted).toEqual({ need })
		end
	)

	it("cools faster once somebody has played for 45 minutes", function()
		local air = 12
		survival:AddShelter(function()
			return air
		end)
		live(20 * 60)
		survival:Give(anna, { Hunger = 100 })
		live(25 * 60)
		survival:Give(anna, { Hunger = 100 })
		air = -15
		live(1)
		expect(screen.warmthChange).toBe(-13)
	end)

	it("says on the player that they are new, for 45 minutes of all their play", function()
		survival:AddShelter(function()
			return 12
		end)
		expect(anna:GetAttribute("IsRookie")).toBe(true)
		live(20 * 60)
		survival:Give(anna, { Hunger = 100 })
		live(25 * 60 - 1)
		expect(anna:GetAttribute("IsRookie")).toBe(true)
		live(1)
		expect(anna:GetAttribute("IsRookie")).toBe(false)

		saves:Close(anna)
		local again = newPlayer(10)
		saves:OpenAsync(again)
		expect(again:GetAttribute("IsRookie")).toBe(false)
	end)

	it("makes a player new again for the test panel, and takes nothing from them", function()
		survival:SetPlayed(anna, 45 * 60)
		expect(anna:GetAttribute("IsRookie")).toBe(false)
		survival:SetPlayed(anna, 0)
		expect(anna:GetAttribute("IsRookie")).toBe(true)
		expect(warmth()).toBe(55)
	end)

	it("warms a player who is in a warm place, and only there", function()
		survival:AddShelter(function(_player: Player, body: Vector3): number?
			return if body.X > 5 then 22 else nil
		end)
		live(1)
		expect(screen.warmthChange).toBe(-9)

		local body: any = (anna.Character :: Model).PrimaryPart
		body.Position = Vector3.new(10, 0, 0)
		live(1)
		expect(screen.warmthChange).toBe(21)
	end)

	it("sends only what is new", function()
		survival:AddShelter(function()
			return 12
		end)
		live(1)
		local before = messages
		-- Less than the 18 seconds in which hunger moves by 1%
		live(10)
		expect(messages).toBe(before)
	end)

	it("makes a player hungry in 30 minutes, also in a warm room", function()
		survival:AddShelter(function()
			return 22
		end)
		live(120)
		expect((survival:GetBars(anna) :: any).Hunger).toBeCloseTo(68.33, 1)
		expect(screen.hunger).toBe(69)
	end)

	it("slows down a player who starves", function()
		survival:Give(anna, { Hunger = -60 })
		expect(slowDown).toEqual({ Factor = 0.85, NoRun = false })
	end)

	it("tells other systems once that somebody starves, and once that they ate", function()
		local stages: { string } = {}
		survival.HungerStageChanged:Connect(function(player: Player, stage: string)
			expect(player).toBe(anna)
			table.insert(stages, stage)
		end)
		survival:Give(anna, { Hunger = -56 })
		live(5)
		survival:Give(anna, { Hunger = 45 })
		live(5)
		expect(stages).toEqual({ "Starving", "Fed" })
	end)

	it("lets a player faint from hunger, and says which bar it was", function()
		survival:AddShelter(function()
			return 12
		end)
		survival:Give(anna, { Hunger = -74.9 })
		live(3)
		expect(fainted).toEqual({ "Hunger" })
		expect(screen.faint).toBe(2)

		survival:WakeUp(anna)
		expect(screen.faint).toBe(0)
		expect(screen.hunger).toBe(50)
	end)

	it("halves the cold for as long as a hot drink helps", function()
		live(1)
		expect(screen.warmthChange).toBe(-9)
		survival:Give(anna, { Warmth = 10 }, "WarmDrink", 3)
		survival:Give(anna, {}, "WarmDrink", 1)
		live(3)
		expect(screen.warmthChange).toBe(-4)
		live(1)
		expect(screen.warmthChange).toBe(-9)
	end)

	it("leaves a player alone who has no body yet", function()
		(anna :: any).Character = nil
		live(60)
		expect(warmth()).toBe(55)
	end)

	it("slows down a player with frostnip until they are warm again", function()
		survival:Give(anna, { Warmth = -45 })
		live(11)
		expect(anna:GetAttribute("WarmthStage")).toBe("Frostnip")
		expect(slowDown).toEqual({ Factor = 0.8, NoRun = true })

		survival:Give(anna, { Warmth = 60 })
		expect(slowDown).toBeNil()
	end)

	it("lets a player faint once, and wakes them up with half of the bar", function()
		survival:Give(anna, { Warmth = -54.9 })
		live(20)
		expect(fainted).toEqual({ "Warmth" })
		expect(screen.faint).toBe(1)
		expect(warmth()).toBe(0)
		expect(state).toBe("Down")

		survival:WakeUp(anna)
		expect(warmth()).toBe(50)
		expect(screen.faint).toBe(0)
		expect(state).toBeNil()
		live(1)
		expect(fainted).toEqual({ "Warmth" })
	end)

	it("gives a full bar to a player who comes back", function()
		live(60)
		saves:Close(anna)
		live(1)
		expect(survival:GetBars(anna)).toBeNil()

		local again = newPlayer(10)
		saves:OpenAsync(again)
		expect((survival:GetBars(again) :: any).Warmth).toBe(100)
	end)

	it("moves the bars of a sleeper at once, and makes them half as hungry", function()
		-- Ten minutes in a warm room
		survival:Sleep(anna, table.create(600, 22))
		expect(warmth()).toBe(100)
		expect(screen.warmth).toBe(100)
		-- A new player comes with 75.
		expect(screen.hunger).toBe(75 - 16)
	end)

	it("keeps a sleeper warm enough for the morning, in a night without a fire", function()
		-- A whole evening and night from 18:00, in a room that is as cold as the yard
		survival:Sleep(anna, table.create(600, -15))
		expect(warmth()).toBe(50)
		expect(anna:GetAttribute("WarmthStage")).toBe("Warm")
	end)

	it("lets nobody faint in their sleep, and leaves a low bar as it was", function()
		survival:Give(anna, { Warmth = -45 })
		survival:Sleep(anna, table.create(6000, -15))
		expect(warmth()).toBe(10)
		expect(screen.hunger).toBe(20)
		expect(fainted).toEqual({})
	end)
end)
