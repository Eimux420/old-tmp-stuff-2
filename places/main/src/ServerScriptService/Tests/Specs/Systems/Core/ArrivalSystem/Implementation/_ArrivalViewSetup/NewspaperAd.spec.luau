--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NewspaperAd = require(
	"@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/Implementation/_ArrivalViewSetup/NewspaperAd"
)

describe("NewspaperAd", function()
	it.each({
		{ name = "a small phone", view = Vector2.new(568, 320) },
		{ name = "a tablet", view = Vector2.new(1024, 768) },
		{ name = "a wide window", view = Vector2.new(1511, 564) },
		{ name = "a television", view = Vector2.new(3840, 2160) },
	})(
		"leaves room for the words under it on $name",
		function(row: { name: string, view: Vector2 })
			const size = NewspaperAd.Size * NewspaperAd.scaleIn(row.view)
			expect(size.X).toBeLessThan(0.9 * row.view.X)
			expect(size.Y).toBeLessThan(0.7 * row.view.Y)
		end
	)

	it("can be read on a small phone", function()
		const scale = NewspaperAd.scaleIn(Vector2.new(568, 320))
		expect(scale * NewspaperAd.WordsSize).toBeGreaterThan(14)
	end)
end)
