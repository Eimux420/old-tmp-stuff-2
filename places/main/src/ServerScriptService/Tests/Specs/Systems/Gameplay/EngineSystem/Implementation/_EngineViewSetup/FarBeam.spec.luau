--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarBeam = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineViewSetup/FarBeam"
)
const Headlights = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/Headlights"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

describe("FarBeam", function()
	it("lets the lamps shine as far as they can on a free road", function()
		expect(FarBeam.reachOf(nil)).toBe(60)
	end)

	it("ends the light a little behind a wall, and never before it", function()
		for _, toWall in { 0, 1, 8, 25, 45, 59 } do
			local reach = FarBeam.reachOf(toWall)

			expect(reach).toBeGreaterThan(toWall)
			expect(reach).toBeLessThanOrEqual(60)
			expect(reach - toWall).toBeLessThan(17)
		end
		expect(FarBeam.reachOf(1)).toBeLessThan(6)
	end)

	it("has a soft picture on every strip before a lamp, and it stands still", function()
		local van = buildStandInValko()
		van.Parent = workspace
		Headlights.set(van, true)
		local lights = FarBeam.new({ Model = van } :: any)
		local destroy = lights.Destroy :: () -> ()
		lights.Step(0)

		local count = 0
		for _, strip in (workspace:FindFirstChild("FarBeam") :: Instance):GetChildren() do
			if strip:IsA("Beam") and (strip.Name == "Cone" or strip.Name == "Glow") then
				count += 1
				expect(strip.Texture).never.toBe("")
				expect(strip.TextureSpeed).toBe(0)
			end
		end
		destroy()
		van:Destroy()

		-- A cone and two glows for each lamp
		expect(count).toBe(6)
		expect(workspace:FindFirstChild("FarBeam")).toBeNil()
	end)
end)
