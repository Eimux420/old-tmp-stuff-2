--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const OwnTool = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_OwnTool"
)

beforeEach(function()
	OwnTool:Clear()
end)

describe("OwnTool.Follow", function()
	it("leaves a bolt as soon as the next one turns", function()
		expect(OwnTool:Follow("wheel:1", 10)).toBe("wheel:1")
		expect(OwnTool:Follow("wheel:2", 10.3)).toBe("wheel:2")
	end)

	it("stays on the last bolt for a moment, and is on none after that", function()
		OwnTool:Follow("wheel:1", 10)
		OwnTool:Follow("wheel:2", 10.3)
		expect(OwnTool:Follow(nil, 10.85)).toBe("wheel:2")
		expect(OwnTool:Follow(nil, 10.95)).toBeNil()
	end)

	it("counts the moment from the last step, and not from the first", function()
		for step = 0, 20 do
			OwnTool:Follow("wheel:1", 10 + step * 0.1)
		end
		expect(OwnTool:Follow(nil, 12.5)).toBe("wheel:1")
	end)

	it("comes back when a bolt turns again", function()
		OwnTool:Follow("wheel:1", 10)
		expect(OwnTool:Follow(nil, 20)).toBeNil()
		expect(OwnTool:Follow("wheel:1", 21)).toBe("wheel:1")
	end)
end)

describe("OwnTool.Clear", function()
	it("takes the tool away at once", function()
		OwnTool:Follow("wheel:1", 10)
		OwnTool:Clear()
		expect(OwnTool:Follow(nil, 10.1)).toBeNil()
	end)
end)
