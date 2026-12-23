--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const buildOrSendOut = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/buildOrSendOut"
)

-- A table that stands in for a player, as specs cannot make a real one.
local function newOwner(): (Player, any)
	const kick = jest.fn()
	return { Kick = kick } :: any, kick
end

describe("buildOrSendOut", function()
	it("leaves the owner of a farm that stands alone", function()
		local owner, kick = newOwner()
		const build = jest.fn()
		buildOrSendOut("abc", owner, build :: any)
		expect(build).toHaveBeenCalledTimes(1)
		expect(kick).never.toHaveBeenCalled()
	end)

	it("sends the owner out with a reason when their farm can't be built", function()
		local owner, kick = newOwner()
		buildOrSendOut("abc", owner, function()
			error("a wall is missing")
		end)
		expect(kick).toHaveBeenCalledTimes(1)
		expect(kick).toHaveBeenCalledWith(owner, expect.stringContaining("could not be set up"))
	end)

	it("goes on when the owner has left already", function()
		expect(function()
			buildOrSendOut("abc", nil, function()
				error("a wall is missing")
			end)
		end).never.toThrow()
	end)
end)
