--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const NoteRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteRules"
)
type StoryServerService = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/StoryServerService"
))

-- Somebody who has nothing in their hands and isn't new
const LOOK = { IsStarving = false, IsWheelOnCar = false, IsReadyToLower = false }

local service: StoryServerService
local story: NoteRules.Story
local changed: { string }
local disconnect: () -> ()

describe("StoryServerService", function()
	beforeEach(function()
		jest.resetModules()
		service = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/StoryServerService"
		) :: any
		story = { note = "stove", facts = {} }
		changed = {}
		service:SetReader(function(farmId: string): NoteRules.Story?
			return if farmId == "farm" then story else nil
		end)
		service:AddFacts({ "stove", "wheel_fl", "wheel_fr" })
		disconnect = service.Changed:Connect(function(farmId: string)
			table.insert(changed, farmId)
		end)
	end)

	afterEach(function()
		disconnect()
	end)

	it("brings the next note and says so once", function()
		service:Tell("farm", "stove", true)
		service:Tell("farm", "stove", true)

		expect(service:GetLine("farm")).toBe("Wheels 0 of 2")
		expect(service:GetGoal("farm", LOOK)).toEqual({
			Words = "Step 1 of 3: Take a wheel from the barn wall",
		})
		expect(changed).toEqual({ "farm" })
	end)

	it("knows nothing of a farm that isn't there", function()
		service:Tell("other", "stove", true)
		service:Skip("other")
		service:Open("other")

		expect(service:GetLine("other")).toBeNil()
		expect(service:GetGoal("other", LOOK)).toBeNil()
		expect(service:Thank("other")).toBe(false)
		expect(changed).toEqual({})
	end)

	it("takes no news that nobody said would come", function()
		expect(function()
			service:Tell("farm", "letters", true)
		end).toThrow("AddFacts comes before the news about letters")
	end)

	it("takes no fact that no note asks for, because no farm could save it", function()
		expect(function()
			service:AddFacts({ "carb" })
		end).toThrow("no note asks for carb")
	end)

	it("settles a farm that comes back", function()
		story.facts.stove = true

		service:Open("farm")

		expect(story.note).toBe("wheels")
		expect(changed).toEqual({ "farm" })
	end)

	it("skips a note for the test panel", function()
		service:Skip("farm")

		expect(story.note).toBe("wheels")
		expect(changed).toEqual({ "farm" })
	end)
end)
