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

-- The warm light that lamps throw back from the walls of a room
const LAMPLIGHT = Color3.fromRGB(90, 80, 60)

local clockBefore: number
local latitudeBefore: number

local function expectSame(colour: Color3, wanted: Color3)
	for _, channel in { "R", "G", "B" } do
		expect((colour :: any)[channel]).toBeCloseTo((wanted :: any)[channel], 3)
	end
end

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

	it("lights a room with its lamps on a winter night, and not at noon", function()
		for _, weather in { "Clear", "Wet" } :: { any } do
			local night = SeasonLook.getLook("Winter", 0, weather, LAMPLIGHT)
			expectSame(night.Ambient, LAMPLIGHT)
			-- The snow behind the window stays a blue night.
			expect(night.Outdoors.B).toBeGreaterThan(night.Outdoors.R * 1.2)

			-- The walls keep the light of the sky out, and by day the room has it all the same.
			local noon = SeasonLook.getLook("Winter", 12, weather, LAMPLIGHT)
			local outside = SeasonLook.getLook("Winter", 12, weather)
			expectSame(noon.Ambient, outside.Outdoors)
			expectSame(noon.Outdoors, outside.Outdoors)
			expectSame(noon.Tint, outside.Tint)
		end
	end)

	it("needs no lamps in a white night", function()
		for hour = 0, 23 do
			local look = SeasonLook.getLook("Summer", hour, "Clear", LAMPLIGHT)
			local outside = SeasonLook.getLook("Summer", hour, "Clear")
			expectSame(look.Ambient, outside.Outdoors)
			expectSame(look.Outdoors, outside.Outdoors)
			expectSame(look.Tint, outside.Tint)
		end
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
