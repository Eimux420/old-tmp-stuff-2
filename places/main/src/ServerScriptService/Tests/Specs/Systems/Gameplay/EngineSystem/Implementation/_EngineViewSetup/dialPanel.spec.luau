--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Vide = require("@game/ReplicatedStorage/Packages/vide")
const dialPanel = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineViewSetup/dialPanel"
)

const root, source = Vide.root, Vide.source

const DIALS = { "Revs", "Speed", "Temperature" }
const ALL_DIALS = { "Revs", "Tank", "Temperature", "Speed" }
const AMBER = Color3.fromRGB(255, 184, 44)
-- Where a needle points at its first and at its last mark, in degrees
const FIRST, LAST = -125, 125
-- How wide and how high a letter of the dials' font is, as parts of its line
const LETTER = Vector2.new(0.5, 0.57)

describe("dialPanel", function()
	const isOn, rpm, speed, gear, temperature, fuel =
		source(true), source(0), source(0), source(""), source(0), source(0)
	local panel: any
	local destroy: () -> ()

	local function turnOf(dial: string): number
		return panel[dial].Needle.Rotation
	end

	-- The place of a piece from the middle of its dial, and how far it reaches from
	-- there. All three are parts of the dial, and words reach as far as their letters.
	local function placeOf(piece: any): (Vector2, Vector2)
		local at, size = piece.Position, piece.Size
		local half = Vector2.new(size.X.Scale, size.Y.Scale) / 2
		if piece:IsA("TextLabel") then
			half = half.Y * Vector2.new(#piece.Text * LETTER.X, LETTER.Y)
		end
		return Vector2.new(at.X.Scale - 0.5, at.Y.Scale - 0.5), half
	end

	-- All that is written on a dial, or under it
	local function writingsOf(dial: string): { any }
		local found: { any } = {}
		for _, piece in panel[dial]:GetChildren() do
			if piece.Name == "Number" or piece.Name == "Label" or piece.Name == "Gear" then
				table.insert(found, piece)
			end
		end
		return found
	end

	-- The numbers of a dial, in the order in which the needle passes them
	local function numbersOf(dial: string): { string }
		local found: { { Text: string, Turn: number } } = {}
		for _, piece in panel[dial]:GetChildren() do
			if piece.Name == "Number" then
				local right, down = piece.Position.X.Scale - 0.5, piece.Position.Y.Scale - 0.5
				table.insert(found, { Text = piece.Text, Turn = math.atan2(right, -down) })
			end
		end
		table.sort(found, function(a, b)
			return a.Turn < b.Turn
		end)
		local numbers: { string } = {}
		for i, number in found do
			numbers[i] = number.Text
		end
		return numbers
	end

	beforeEach(function()
		isOn(true)
		rpm(0)
		speed(0)
		gear("")
		temperature(0)
		fuel(25)
		destroy = root(function()
			panel = dialPanel({
				IsOn = isOn,
				Rpm = rpm,
				Speed = speed,
				Gear = gear,
				Temperature = temperature,
				Fuel = fuel,
				IsCharging = function()
					return true
				end,
				IsChokeOut = function()
					return false
				end,
			})
		end)
	end)

	afterEach(function()
		destroy()
		panel:Destroy()
	end)

	it("counts the speed to 120 km/h, with a number every 20", function()
		expect(numbersOf("Speed")).toEqual({ "0", "20", "40", "60", "80", "100", "120" })
	end)

	it.each({
		{ Speed = 0, Turn = FIRST },
		{ Speed = 60, Turn = 0 },
		{ Speed = 120, Turn = LAST },
		{ Speed = 200, Turn = LAST },
	})("points at $Speed km/h", function(row)
		speed(row.Speed)

		expect(turnOf("Speed")).toBeCloseTo(row.Turn)
	end)

	it("tells the engine's temperature between cold and hot", function()
		expect(numbersOf("Temperature")).toEqual({ "C", "H" })

		-- A winter morning is as cold as the dial can say.
		temperature(-20)
		expect(turnOf("Temperature")).toBeCloseTo(FIRST)
		temperature(60)
		expect(turnOf("Temperature")).toBeCloseTo(0)
		temperature(120)
		expect(turnOf("Temperature")).toBeCloseTo(LAST)
	end)

	it("tells the petrol between empty and full, also while the ignition is off", function()
		expect(numbersOf("Tank")).toEqual({ "E", "F" })

		for _, isIgnitionOn in { true, false } do
			isOn(isIgnitionOn)
			fuel(0)
			expect(turnOf("Tank")).toBeCloseTo(FIRST)
			fuel(25)
			expect(turnOf("Tank")).toBeCloseTo(0)
			fuel(50)
			expect(turnOf("Tank")).toBeCloseTo(LAST)
		end
	end)

	it("lights the word TANK from 6 litres down, with the ignition on", function()
		local lamp = panel.Tank.Lamp
		expect(lamp.BackgroundColor3).toEqual(AMBER)

		fuel(6.1)
		expect(lamp.Visible).toBe(false)
		fuel(6)
		expect(lamp.Visible).toBe(true)
		isOn(false)
		expect(lamp.Visible).toBe(false)
	end)

	it("rests with the other needles at the first mark while the ignition is off", function()
		rpm(3000)
		speed(50)
		temperature(80)
		gear("3")
		for _, dial in DIALS do
			expect(turnOf(dial)).toBeGreaterThan(FIRST)
		end

		isOn(false)

		for _, dial in DIALS do
			expect(turnOf(dial)).toBeCloseTo(FIRST)
		end
		expect(panel.Speed.Gear.Visible).toBe(false)
	end)

	it("leaves all that is written free of a needle that rests", function()
		-- From the middle of a dial along its needle, and straight away from it
		local along = Vector2.new(math.sin(math.rad(FIRST)), -math.cos(math.rad(FIRST)))
		local away = Vector2.new(-along.Y, along.X)
		for _, dial in ALL_DIALS do
			local needle = panel[dial].Needle
			for _, piece in writingsOf(dial) do
				local at, half = placeOf(piece)
				if at:Dot(along) > 0 then
					local reach = half:Dot(away:Abs()) + needle.Size.X.Scale / 2
					expect(math.abs(at:Dot(away))).toBeGreaterThan(reach)
				end
			end
		end
	end)

	it("keeps all that is written on a dial apart", function()
		for _, dial in ALL_DIALS do
			local writings = writingsOf(dial)
			for i, piece in writings do
				local at, half = placeOf(piece)
				for other = 1, i - 1 do
					local otherAt, otherHalf = placeOf(writings[other])
					local gap = (at - otherAt):Abs() - half - otherHalf
					-- About 2 pixels of the glass
					expect(math.max(gap.X, gap.Y)).toBeGreaterThan(0.02)
				end
			end
		end
	end)

	it("hides the short end of every needle under its cap", function()
		for _, dial in ALL_DIALS do
			local needle = panel[dial].Needle
			local past = needle.Size.Y.Scale * (needle.Hand.Size.Y.Scale - 0.5)
			local corner = Vector2.new(needle.Size.X.Scale / 2, past).Magnitude
			expect(past).toBeGreaterThan(0)
			expect(corner).toBeLessThan(panel[dial].Cap.Size.X.Scale / 2 - 0.02)
		end
	end)

	it("shows the gear that it is given, and no empty plate", function()
		expect(panel.Speed.Gear.Visible).toBe(false)

		gear("R")

		expect(panel.Speed.Gear.Visible).toBe(true)
		expect(panel.Speed.Gear.Letter.Text).toBe("R")
	end)

	it("has its four dials beside each other, each in the panel", function()
		-- The glass over the finished van's gauges, in studs
		local width, height = 1.72, 0.52
		local left = 0
		for _, name in ALL_DIALS do
			local dial = panel[name] :: Frame
			local reach = dial.Size.Y.Scale * height / 2
			local middle = dial.Position.X.Scale * width
			expect(middle - reach).toBeGreaterThan(left)
			left = middle + reach
			expect(dial.Position.Y.Scale * height - reach).toBeGreaterThan(0)
		end
		expect(left).toBeLessThan(width)
	end)

	it("names each small dial between it and the lamps", function()
		for _, name in { "Tank", "Temperature" } do
			local dial = panel[name]
			local at, half = placeOf(dial.Label)
			local top = dial.Position.Y.Scale + (at.Y - half.Y) * dial.Size.Y.Scale
			local bottom = dial.Position.Y.Scale + (at.Y + half.Y) * dial.Size.Y.Scale
			expect(top).toBeGreaterThan(dial.Position.Y.Scale + dial.Size.Y.Scale / 2)
			expect(bottom).toBeLessThan(panel.Lamps.Position.Y.Scale)
		end
	end)
end)
