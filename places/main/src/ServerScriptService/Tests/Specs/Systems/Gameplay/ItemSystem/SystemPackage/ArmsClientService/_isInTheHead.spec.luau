--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const isInTheHead = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ArmsClientService/_isInTheHead"
)

const HEAD = CFrame.new(4200, 905, -4000)

local camera: Camera

beforeEach(function()
	camera = Instance.new("Camera")
	camera.CameraType = Enum.CameraType.Custom
	camera.Focus = HEAD
	camera.CFrame = HEAD * CFrame.new(0, 0, 0.5)
end)

afterEach(function()
	camera:Destroy()
end)

describe("isInTheHead", function()
	it("is so in first person", function()
		expect(isInTheHead(camera)).toBe(true)
	end)

	it("is not so with the camera behind the player", function()
		camera.CFrame = HEAD * CFrame.new(0, 0, 8)
		expect(isInTheHead(camera)).toBe(false)
	end)

	it("is not so while the game holds the camera", function()
		camera.CameraType = Enum.CameraType.Scriptable
		expect(isInTheHead(camera)).toBe(false)
	end)
end)
