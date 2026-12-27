--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

type Service = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
))

local service: Service

local function newPlayer(userId: number): Player
	return { UserId = userId } :: any
end

local function plotOf(userId: number): string?
	local plot = service:PlotOf(ThingId.farmOfPlayer(userId))
	return if plot then plot.Id else nil
end

describe("PlotServerService", function()
	beforeEach(function()
		-- The service remembers its players.
		jest.resetModules()
		service = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
		)
	end)

	it("puts the first player on farm 1, and the second one on farm 2", function()
		service:Come(newPlayer(1))
		service:Come(newPlayer(2))

		expect(plotOf(1)).toBe("Farm1")
		expect(plotOf(2)).toBe("Farm2")
		expect(#service:GetFree()).toBe(0)
	end)

	it("tells which farm gets a plot that somebody leaves, or that it is free", function()
		local heard: { string } = {}
		service.Given:Connect(function(farmId: string, plot: any)
			table.insert(heard, `{farmId} {plot.Id}`)
		end)
		service.Freed:Connect(function(plot: any)
			table.insert(heard, `free {plot.Id}`)
		end)
		local anna, ben, cem = newPlayer(1), newPlayer(2), newPlayer(3)
		service:Come(anna)
		service:Come(ben)
		service:Come(cem)
		service:Build(ThingId.farmOfPlayer(1))
		expect(service:HomeOf(cem)).toBe(ThingId.farmOfPlayer(1))

		service:Leave(anna)
		service:Leave(ben)

		expect(heard).toEqual({ `{ThingId.farmOfPlayer(3)} Farm1`, "free Farm2" })
	end)

	it("keeps a plot for as long as something stands there", function()
		local freed = 0
		service.Freed:Connect(function()
			freed += 1
		end)
		local anna = newPlayer(1)
		service:Come(anna)
		service:Keep(ThingId.farmOfPlayer(1), true)

		service:Leave(anna)
		expect(plotOf(1)).toBe("Farm1")
		-- Somebody new gets the other one meanwhile.
		service:Come(newPlayer(2))
		expect(plotOf(2)).toBe("Farm2")
		-- Back within the two minutes, and gone again while the save still opens
		local again = newPlayer(1)
		service:Come(again)
		service:Leave(again)
		expect(plotOf(1)).toBe("Farm1")

		service:Keep(ThingId.farmOfPlayer(1), false)
		expect(plotOf(1)).toBeNil()
		expect(freed).toBe(1)
	end)

	it("keeps the plot of somebody who is back when their old farm goes", function()
		local anna, again = newPlayer(1), newPlayer(1)
		service:Come(anna)
		service:Keep(ThingId.farmOfPlayer(1), true)
		service:Leave(anna)
		service:Come(again)

		service:Keep(ThingId.farmOfPlayer(1), false)

		expect(plotOf(1)).toBe("Farm1")
	end)

	it("keeps the plot of a player who is back before they were gone", function()
		local first, again = newPlayer(1), newPlayer(1)
		service:Come(first)
		service:Come(again)

		service:Leave(first)
		expect(plotOf(1)).toBe("Farm1")

		service:Leave(again)
		expect(plotOf(1)).toBeNil()
	end)
end)
