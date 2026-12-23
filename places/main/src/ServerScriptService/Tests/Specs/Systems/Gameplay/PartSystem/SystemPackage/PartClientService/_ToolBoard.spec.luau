--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const ToolBoard = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_ToolBoard"
)

describe("ToolBoard.sizeFor", function()
	it("keeps the shape of the picture", function()
		local picture = Sheet.sizeOf("Board")
		local size = ToolBoard.sizeFor(200)
		expect(size.Y).toBe(200)
		expect(math.abs(size.X / size.Y - picture.X / picture.Y)).toBeLessThan(0.01)
	end)

	it("stays small on a big screen, and big enough on a small phone", function()
		expect(ToolBoard.sizeFor(900).Y).toBeLessThan(300)
		expect(ToolBoard.sizeFor(40).Y).toBeGreaterThanOrEqual(150)
	end)
end)
