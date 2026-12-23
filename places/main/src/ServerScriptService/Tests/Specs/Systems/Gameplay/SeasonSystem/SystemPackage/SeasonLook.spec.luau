--!strict

const Lighting = game:GetService("Lighting")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SeasonLook = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonLook"
)

local clockBefore: number
local latitudeBefore: number

describe("SeasonLook", function()
	beforeEach(function()
		clockBefore, latitudeBefore = Lighting.ClockTime, Lighting.GeographicLatitude
	end)

	afterEach(function()
		Lighting.ClockTime, Lighting.GeographicLatitude = clockBefore, latitudeBefore
	end)

	for _, season in { "Winter", "Summer" } :: { any } do
		it(`puts Roblox's sun where the {season} sun stands at every hour`, function()
			for hour = 0, 23.5, 0.5 do
				local wanted = SeasonLook.getSunDirection(season, hour)

				Lighting.ClockTime, Lighting.GeographicLatitude =
					SeasonLook.getClockAndLatitude(wanted)

				expect((Lighting:GetSunDirection() - wanted).Magnitude).toBeLessThan(0.02)
			end
		end)
	end

	it("keeps the summer sun above the trees all night", function()
		for hour = 0, 24 do
			expect(SeasonLook.getSunHeight("Summer", hour)).toBeGreaterThan(7)
		end
		-- North, where the white night's sun belongs
		expect(SeasonLook.getSunDirection("Summer", 0).Z).toBeLessThan(-0.9)
	end)

	it("has a low winter sun by day and none at night", function()
		expect(SeasonLook.getSunHeight("Winter", 8)).toBeLessThan(0)
		expect(SeasonLook.getSunHeight("Winter", 9)).toBeGreaterThan(0)
		expect(SeasonLook.getSunHeight("Winter", 12)).toBeLessThan(15)
		expect(SeasonLook.getSunHeight("Winter", 16)).toBeLessThan(0)
	end)

	it("is brightest at noon and darkest at midnight", function()
		for _, season in { "Winter", "Summer" } :: { any } do
			expect(SeasonLook.getDaylight(season, 12)).toBe(1)
			expect(SeasonLook.getDaylight(season, 0)).toBe(0)
		end
	end)

	it("has stars on winter nights only", function()
		expect(SeasonLook.hasStars("Winter", 0)).toBe(true)
		expect(SeasonLook.hasStars("Winter", 12)).toBe(false)
		for hour = 0, 24 do
			expect(SeasonLook.hasStars("Summer", hour)).toBe(false)
		end
	end)

	it("covers the sky when it rains or snows", function()
		local clear = SeasonLook.getLook("Summer", 12, "Clear")
		local wet = SeasonLook.getLook("Summer", 12, "Wet")

		expect(wet.CloudCover).toBeGreaterThan(clear.CloudCover)
		expect(wet.Brightness).toBeLessThan(clear.Brightness)
	end)

	it("hides the sun and the moon behind the clouds of rain and snowfall", function()
		for _, season in { "Winter", "Summer" } :: { any } do
			for hour = 0, 23 do
				expect(SeasonLook.showsSun(SeasonLook.getLook(season, hour, "Clear"))).toBe(true)
				expect(SeasonLook.showsSun(SeasonLook.getLook(season, hour, "Wet"))).toBe(false)
			end
		end
	end)
end)
