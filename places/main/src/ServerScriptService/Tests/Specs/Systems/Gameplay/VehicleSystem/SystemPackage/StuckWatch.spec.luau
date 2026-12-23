--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const StuckWatch = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/StuckWatch"
)

const LOOK = 0.25
const LEVEL = CFrame.new(0, 10, 0)

-- Looks for so many seconds and answers after how many the car was stuck, or nil.
local function watch(
	watcher: StuckWatch.StuckWatch,
	seconds: number,
	read: (time: number) -> StuckWatch.Reading
): number?
	for look = 1, seconds / LOOK do
		if watcher:Look(read(look * LOOK), LOOK) then
			return look * LOOK
		end
	end
	return nil
end

describe("StuckWatch", function()
	it("helps a car on its roof after a second", function()
		local after = watch(StuckWatch.new(), 5, function()
			return { Frame = LEVEL * CFrame.Angles(0, 0, math.pi), HasGround = true, Gas = 0 }
		end)
		expect(after).toBe(1)
	end)

	it("helps a car after three seconds without a wheel on the ground", function()
		local after = watch(StuckWatch.new(), 5, function()
			return { Frame = LEVEL, HasGround = false, Gas = 0 }
		end)
		expect(after).toBe(3)
	end)

	it("helps a car that spins its wheels for ten seconds", function()
		local after = watch(StuckWatch.new(), 20, function(time)
			-- It rocks a bit in its hole.
			local rock = CFrame.new(math.sin(time) * 2, 0, 0)
			return { Frame = LEVEL * rock, HasGround = true, Gas = 1 }
		end)
		expect(after).toBeGreaterThanOrEqual(10)
		expect(after).toBeLessThan(11)
	end)

	it("counts only the seconds with full gas, and goes on after a rest", function()
		local after = watch(StuckWatch.new(), 40, function(time)
			local isResting = time > 5 and time <= 15
			return { Frame = LEVEL, HasGround = true, Gas = if isResting then 0 else 1 }
		end)
		expect(after).toBeGreaterThan(19)
		expect(after).toBeLessThan(21)
	end)

	it("leaves a car alone that drives, jumps or stands", function()
		local driving = watch(StuckWatch.new(), 60, function(time)
			local isJumping = time % 6 < 2
			return { Frame = LEVEL + time * 3 * Vector3.xAxis, HasGround = not isJumping, Gas = 1 }
		end)
		local standing = watch(StuckWatch.new(), 60, function()
			return { Frame = LEVEL, HasGround = true, Gas = 0 }
		end)
		expect(driving).toBeNil()
		expect(standing).toBeNil()
	end)
end)
