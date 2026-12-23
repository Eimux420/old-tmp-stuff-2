--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PlotBook =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotBook")

describe("PlotBook", function()
	local book: PlotBook.PlotBook

	beforeEach(function()
		book = PlotBook.new({ "near", "far" })
	end)

	it("gives whoever comes the nearest free plot", function()
		expect(book:Come("anna")).toBe("near")
		expect(book:Come("ben")).toBe("far")
		expect(book:GetFree()).toEqual({})

		book:Leave("anna")

		expect(book:GetFree()).toEqual({ "near" })
		expect(book:Come("cem")).toBe("near")
	end)

	it("lets a farm that is here keep its plot when it comes again", function()
		book:Come("anna")
		book:Come("ben")
		expect(book:Come("ben")).toBe("far")
		expect(book:Come("anna")).toBe("near")
	end)

	it("makes the third one a guest on the farm that has stood longest", function()
		book:Come("anna")
		book:Come("ben")
		book:Build("ben")
		book:Build("anna")

		expect(book:Come("cem")).toBeNil()

		expect(book:HomeOf("cem")).toBe("ben")
		expect(book:HomeOf("anna")).toBe("anna")
	end)

	it("ties a guest to no farm that doesn't stand yet", function()
		for _, farm in { "anna", "ben", "cem" } do
			book:Come(farm)
		end
		expect(book:HomeOf("cem")).toBe("cem")

		-- Anna's save is still opening.
		book:Build("ben")
		expect(book:HomeOf("cem")).toBe("ben")
		book:Build("anna")
		expect(book:HomeOf("cem")).toBe("ben")
	end)

	it("gives a plot that gets free to the first one in the line", function()
		for _, farm in { "anna", "ben", "cem", "dora" } do
			book:Come(farm)
			book:Build(farm)
		end

		local plot, nextFarm = book:Leave("ben")

		expect(plot).toBe("far")
		expect(nextFarm).toBe("cem")
		expect(book:HomeOf("cem")).toBe("cem")
		expect(book:HomeOf("dora")).toBe("anna")
		expect(book:GetFree()).toEqual({})
	end)

	it("moves a guest to another farm only when their host leaves", function()
		for _, farm in { "anna", "ben", "cem", "dora" } do
			book:Come(farm)
			book:Build(farm)
		end
		expect(book:HomeOf("dora")).toBe("anna")

		book:Leave("anna")

		expect(book:HomeOf("cem")).toBe("cem")
		expect(book:HomeOf("dora")).toBe("ben")
		book:Leave("cem")
		expect(book:HomeOf("dora")).toBe("dora")
	end)

	it("sends no new guest to a farm whose owner has gone, and keeps the old ones", function()
		for _, farm in { "anna", "ben", "cem", "dora" } do
			book:Come(farm)
			book:Build(farm)
		end
		expect(book:HomeOf("cem")).toBe("anna")

		book:StopHosting("anna")

		expect(book:HomeOf("cem")).toBe("anna")
		expect(book:HomeOf("dora")).toBe("ben")
		-- Its owner is back, and it is built again.
		book:Come("anna")
		book:Build("anna")
		expect(book:HomeOf("dora")).toBe("ben")
		book:Come("emil")
		expect(book:HomeOf("emil")).toBe("ben")
		book:StopHosting("ben")
		book:Come("finn")
		expect(book:HomeOf("finn")).toBe("anna")
	end)

	it("sends somebody new to the farm that goes last when both owners have gone", function()
		for _, farm in { "anna", "ben", "cem" } do
			book:Come(farm)
			book:Build(farm)
		end
		expect(book:HomeOf("cem")).toBe("anna")
		book:StopHosting("anna")
		book:StopHosting("ben")

		book:Come("dora")
		expect(book:HomeOf("dora")).toBe("ben")

		-- Cem gets Anna's plot, and then Dora gets Ben's.
		book:Leave("anna")
		expect(book:HomeOf("cem")).toBe("cem")
		expect(book:HomeOf("dora")).toBe("ben")
		book:Leave("ben")
		expect(book:HomeOf("dora")).toBe("dora")
	end)

	it("knows that an owner left while their farm was still being built", function()
		for _, farm in { "anna", "ben", "cem" } do
			book:Come(farm)
		end
		book:StopHosting("anna")
		book:Build("anna")
		book:Build("ben")

		expect(book:HomeOf("cem")).toBe("ben")
	end)

	it("forgets a guest who leaves the line", function()
		for _, farm in { "anna", "ben", "cem" } do
			book:Come(farm)
		end

		expect((book:Leave("cem"))).toBeNil()
		local plot, nextFarm = book:Leave("anna")

		expect(plot).toBe("near")
		expect(nextFarm).toBeNil()
	end)

	it("has nobody at home elsewhere who never came", function()
		book:Come("anna")
		expect(book:HomeOf("ben")).toBe("ben")
	end)
end)
