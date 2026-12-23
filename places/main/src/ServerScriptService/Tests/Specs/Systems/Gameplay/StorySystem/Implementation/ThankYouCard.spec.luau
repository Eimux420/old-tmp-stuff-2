--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ThankYou =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/ThankYou")
const ThankYouCard = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/Implementation/ThankYouCard"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const PHONE = Vector2.new(568, 320)
-- Roblox's own bar at its highest, and the room at each side (docs/specs/ui-look.md)
const BAR, SIDE = 58, 48

describe("ThankYouCard", function()
	it("fits on a small phone, with every strip on it", function()
		expect(ThankYouCard.Size.X).toBeLessThan(PHONE.X - 2 * SIDE)
		expect(ThankYouCard.Size.Y).toBeLessThan(PHONE.Y - BAR)
		for _, look in ThankYouCard.Strips do
			expect(look.Middle.Y - look.Height / 2).toBeGreaterThan(0)
			expect(look.Middle.Y + look.Height / 2).toBeLessThan(ThankYouCard.Size.Y)
		end
	end)

	it("shows a strip for each line, and none while the card is a note", function()
		const lines = Vide.source(nil :: { string }?)
		const destroy, made = Vide.root(function()
			return ThankYouCard.strips(lines)
		end)
		local function shown(): { string }
			local all: { string } = {}
			for _, strip in made do
				if (strip :: Frame).Visible then
					table.insert(all, (strip:FindFirstChild("Words") :: TextLabel).Text)
				end
			end
			return all
		end

		expect(shown()).toEqual({})
		for _, isSaved in { true, false } do
			for _, isEngineNext in { true, false } do
				const now = assert(ThankYou.linesOf(ThankYou.idFor(isSaved, isEngineNext)))
				lines(now)
				expect(shown()).toEqual(now)
			end
		end
		lines(nil)
		expect(shown()).toEqual({})
		destroy()
	end)
end)
