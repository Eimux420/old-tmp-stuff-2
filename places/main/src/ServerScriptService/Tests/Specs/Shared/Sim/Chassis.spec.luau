--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)
const TestCar = require("./TestCar")

describe("Chassis", function()
	it.each({
		{ surface = "DryAsphalt", slope = 0, fps = 60 },
		{ surface = "DryAsphalt", slope = 0, fps = 30 },
		{ surface = "DryAsphalt", slope = 0.1, fps = 60 },
		{ surface = "PackedSnow", slope = 0.1, fps = 30 },
	})(
		"keeps a parked car within 2 cm for 20 s on $surface, slope $slope, at $fps fps",
		function(row: { surface: string, slope: number, fps: number })
			local car = TestCar.new({
				Surface = row.surface,
				Tyre = "Winter",
				Slope = row.slope,
			})
			car.Controls.IsHandbrakeOn = true
			local start = car.Position

			car:Drive(20, row.fps)

			expect((car.Position - start).Magnitude).toBeLessThan(0.02)
		end
	)

	-- About 25 m on ice with studs is from file 01, section 12.1, and about
	-- 45 m on asphalt from its section 14.3. The metres on packed snow are
	-- those of a car that brakes with all of its grip:
	-- speed² / (2 × 9.81 × 0.45).
	it.each({
		{ surface = "Ice", tyre = "Studded", speed = 50, fps = 60, metres = 25 },
		{ surface = "Ice", tyre = "Studded", speed = 50, fps = 30, metres = 25 },
		{ surface = "PackedSnow", tyre = "Winter", speed = 50, fps = 60, metres = 22 },
		{ surface = "DryAsphalt", tyre = "Summer", speed = 100, fps = 60, metres = 45 },
	})(
		"stops from $speed km/h on $surface with $tyre tyres in about $metres m at $fps fps",
		function(row: {
			surface: string,
			tyre: GripCatalog.Tyre,
			speed: number,
			fps: number,
			metres: number,
		})
			local car = TestCar.new({
				Surface = row.surface,
				Tyre = row.tyre,
				Speed = row.speed,
			})
			car.Controls.Brake = 1
			local start = car.Position

			car:Drive(12, row.fps)

			local distance = (car.Position - start).Magnitude
			expect(math.abs(car:GetSpeed())).toBeLessThan(0.1)
			expect(math.abs(distance - row.metres)).toBeLessThan(row.metres * 0.1)
		end
	)

	it("keeps its nose ahead when it brakes hard in a slight turn on ice", function()
		local car = TestCar.new({ Surface = "Ice", Tyre = "Studded", Speed = 60 })
		car.Controls.Steer = 1
		car:Drive(0.3, 60)
		car.Controls.Steer = 0
		car.Controls.Brake = 1

		local mostSlide = 0
		car:Drive(2.5, 60, function()
			mostSlide = math.max(mostSlide, math.abs(car:GetSlide()))
		end)

		expect(mostSlide).toBeLessThan(15)
	end)

	it.each({ { fps = 60 }, { fps = 30 }, { fps = 15 } })(
		"stays down after it lands from 3 m at $fps fps",
		function(row: { fps: number })
			local car = TestCar.new({
				Surface = "PackedSnow",
				Tyre = "Winter",
				Speed = 60,
				Drop = 3,
			})

			local hasLanded = false
			local bounce = 0
			car:Drive(4, row.fps, function()
				hasLanded = hasLanded or car:GetHeight() < 0
				if hasLanded then
					bounce = math.max(bounce, car:GetHeight())
				end
			end)

			expect(hasLanded).toBe(true)
			expect(bounce).toBeLessThan(0.1)
		end
	)

	it("rides out a hitch of 0.2 s at any moment of a landing", function()
		local bounce = 0
		for framesAfterTouch = 0, 20 do
			local car = TestCar.new({
				Surface = "PackedSnow",
				Tyre = "Winter",
				Speed = 60,
				Drop = 0.3,
			})
			while car:GetHeight() > 0 do
				car:Step(1 / 60)
			end
			car:Drive(framesAfterTouch / 60, 60)

			car:Step(0.2)
			car:Drive(2, 60, function()
				bounce = math.max(bounce, car:GetHeight())
			end)
		end

		expect(bounce).toBeLessThan(0.1)
	end)

	-- A small car leans 5 to 8 degrees in the hardest bend it can take.
	it("stays on its wheels in a hitch of 0.2 s at any moment of a hard bend", function()
		local mostLean = 0
		for framesIntoBend = 0, 60, 5 do
			local car = TestCar.new({
				Surface = "DryAsphalt",
				Tyre = "Summer",
				Speed = 50,
			})
			car.Controls.Steer = 1
			car:Drive(framesIntoBend / 60, 60)

			car:Step(0.2)
			car:Drive(2, 60, function()
				mostLean = math.max(mostLean, car:GetLean())
			end)
		end

		expect(mostLean).toBeLessThan(10)
	end)

	-- Any stop rocks the body back on its springs for a moment, at 0.3 km/h.
	it("never brakes itself backwards in a hitch of 0.2 s", function()
		local car = TestCar.new({ Surface = "DryAsphalt", Tyre = "Winter", Speed = 30 })
		car.Controls.Brake = 1
		while car:GetSpeed() > 3 do
			car:Step(1 / 60)
		end

		car:Step(0.2)
		local slowest = car:GetSpeed()
		car:Drive(1, 60, function()
			slowest = math.min(slowest, car:GetSpeed())
		end)

		expect(slowest).toBeGreaterThan(-0.5)
	end)

	it("drives on after a frame that took no time", function()
		local car = TestCar.new({ Surface = "DryAsphalt", Tyre = "Winter", Speed = 40 })
		car.Controls.Brake = 1
		car:Drive(0.2, 60)

		car:Step(0)
		car:Drive(3, 60)

		expect(math.abs(car:GetSpeed())).toBeLessThan(0.1)
		expect(math.abs(car:GetHeight())).toBeLessThan(0.02)
	end)

	it("falls as fast as everything else in the world", function()
		local car = TestCar.new({ Surface = "Ice", Tyre = "Winter", Drop = 50 })

		car:Drive(1, 60)

		-- 54.9 m/s without any air to slow it down
		expect(car.Velocity.Y).toBeLessThan(-53)
	end)

	it("turns the way it is steered", function()
		local car = TestCar.new({ Surface = "DryAsphalt", Tyre = "Winter", Speed = 30 })
		car.Controls.Steer = 1

		car:Drive(1, 60)

		expect(car.Rotation.LookVector.X).toBeGreaterThan(0.2)
	end)
end)
