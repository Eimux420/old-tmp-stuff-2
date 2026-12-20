--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const RateLimiter = require("@game/ServerScriptService/Modules/Utilities/RateLimiter")

describe("RateLimiter", function()
	it("lets a burst through, drops the rest, and refills over time", function()
		local limiter = RateLimiter.new(10, 3)

		local atStart = {
			limiter:TryConsume(0),
			limiter:TryConsume(0),
			limiter:TryConsume(0),
			limiter:TryConsume(0),
		}
		local afterATenth = { limiter:TryConsume(0.1), limiter:TryConsume(0.1) }
		local afterAMinute = {
			limiter:TryConsume(60),
			limiter:TryConsume(60),
			limiter:TryConsume(60),
			limiter:TryConsume(60),
		}

		expect(atStart).toEqual({ true, true, true, false })
		expect(afterATenth).toEqual({ true, false })
		expect(afterAMinute).toEqual({ true, true, true, false })
	end)
end)
