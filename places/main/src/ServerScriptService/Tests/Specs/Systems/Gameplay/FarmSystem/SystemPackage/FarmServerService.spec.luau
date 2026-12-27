--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)

type Service = typeof(FarmServerService)

type Plots = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
))

local service: Service
local plots: Plots

local function newFarm(id: string): FarmServerService.Farm
	return {
		Id = id,
		PlotId = "Farm1",
		Frame = CFrame.identity,
		Model = Instance.new("Folder") :: Instance,
		KettuId = `{id}.2`,
		VanId = `{id}.1`,
	}
end

const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

-- All the service asks of a player is their id.
local function newPlayer(userId: number): Player
	return { UserId = userId } :: any
end

describe("FarmServerService", function()
	beforeEach(function()
		-- The service remembers its farms.
		jest.resetModules()
		service = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
		)
		plots = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
		)
	end)

	it("knows a farm when it says that it is ready", function()
		local known = false
		service.Ready:Connect(function(farmId: string)
			known = service:GetFarm(farmId) ~= nil
		end)
		service:Add(newFarm("a"))
		expect(known).toBe(true)
	end)

	it("says once that a farm is gone, and only for one that stood", function()
		local gone: { string } = {}
		service.Gone:Connect(function(farmId: string)
			table.insert(gone, farmId)
		end)
		service:Add(newFarm("a"))
		service:Add(newFarm("b"))
		service:Remove("a")
		service:Remove("a")
		service:Remove("c")
		expect(gone).toEqual({ "a" })
		expect(#service:GetFarms()).toBe(1)
	end)

	it("lets the same farm stand again after it was gone", function()
		service:Add(newFarm("a"))
		expect(function()
			service:Add(newFarm("a"))
		end).toThrow("stands already")
		service:Remove("a")
		service:Add(newFarm("a"))
		expect(service:GetFarm("a")).never.toBe(nil)
	end)

	it("puts a player on their own farm, also while only another one stands", function()
		local anna, ben = newPlayer(1), newPlayer(2)
		plots:Come(anna)
		plots:Come(ben)
		local farm = newFarm(ThingId.farmOfPlayer(1))
		service:Add(farm)
		expect(service:GetFarmOf(anna)).toBe(farm)
		expect(service:GetFarmOf(ben)).toBeNil()

		local own = newFarm(ThingId.farmOfPlayer(2))
		service:Add(own)
		expect(service:GetFarmOf(ben)).toBe(own)
	end)

	it("puts a guest on the farm that has stood longest", function()
		local guest = newPlayer(3)
		for _, player in { newPlayer(1), newPlayer(2), guest } do
			plots:Come(player)
		end
		local farm = newFarm(ThingId.farmOfPlayer(1))
		expect(service:GetFarmOf(guest)).toBeNil()
		service:Add(farm)
		service:Add(newFarm(ThingId.farmOfPlayer(2)))
		expect(service:GetFarmOf(guest)).toBe(farm)
	end)

	it("asks its keeper to bring a farm back and a van home", function()
		local asked: { string } = {}
		service:SetKeeper({
			ComeBack = function(farmId: string)
				table.insert(asked, `back {farmId}`)
			end,
			BringVanHome = function(farmId: string)
				table.insert(asked, `van {farmId}`)
				return farmId == "a"
			end,
		})
		service:ComeBack("a")
		expect(service:BringVanHome("a")).toBe(true)
		expect(service:BringVanHome("b")).toBe(false)
		expect(asked).toEqual({ "back a", "van a", "van b" })
	end)
end)
