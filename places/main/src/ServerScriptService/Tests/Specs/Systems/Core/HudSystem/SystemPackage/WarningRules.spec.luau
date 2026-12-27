--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Vide = require("@game/ReplicatedStorage/Packages/vide")
const WarningRules =
	require("@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/WarningRules")

local function warning(id: string, kind: WarningRules.Kind, ends: number?): WarningRules.Warning
	return { Id = id, Kind = kind, Words = id, Ends = ends }
end

describe("WarningRules", function()
	it("shows nothing when nobody warns", function()
		expect(WarningRules.pick({}, 0)).toBeNil()
	end)

	it("shows the more important of two, whichever came last", function()
		local storm, frozen = warning("storm", "Weather"), warning("battery", "Frozen")
		expect(WarningRules.pick({ storm, frozen }, 0)).toBe(storm)
		expect(WarningRules.pick({ frozen, storm }, 0)).toBe(storm)
	end)

	it("answers a press also during a storm, but not a player who is down", function()
		local storm, no = warning("storm", "Weather"), warning("shop", "Refusal", 4)
		local down = warning("down", "Down")
		expect(WarningRules.pick({ no, storm }, 0)).toBe(no)
		expect(WarningRules.pick({ no, storm }, 4)).toBe(storm)
		expect(WarningRules.pick({ no, down }, 0)).toBe(down)
	end)

	it("says that nothing is saved, but lets a storm and hunger go first", function()
		local saving, storm = warning("saving", "Saving"), warning("storm", "Weather")
		local hungry = warning("hunger", "Hunger")
		expect(WarningRules.pick({ hungry, saving }, 0)).toBe(hungry)
		expect(WarningRules.pick({ storm, saving }, 0)).toBe(storm)
		expect(WarningRules.pick({ storm, hungry }, 0)).toBe(storm)
	end)

	it("shows the newer of two that matter the same", function()
		local first, second = warning("a", "Refusal"), warning("b", "Refusal")
		expect(WarningRules.pick({ first, second }, 0)).toBe(second)
	end)

	it("goes back to a lasting one when a more important one is over", function()
		local storm, down = warning("storm", "Weather"), warning("down", "Down", 5)
		expect(WarningRules.pick({ storm, down }, 4.9)).toBe(down)
		expect(WarningRules.pick({ storm, down }, 5)).toBe(storm)
	end)

	it("replaces a warning that comes again, and counts it as new", function()
		local shop, other = warning("shop", "Refusal", 3), warning("other", "Refusal", 9)
		local again = warning("shop", "Refusal", 6)
		local list = WarningRules.add({ shop, other }, again, 1)
		expect(list).toEqual({ other, again })
	end)

	it("forgets what is over when a new one comes", function()
		local old, new = warning("old", "Weather", 3), warning("new", "Refusal", 9)
		expect(WarningRules.add({ old }, new, 4)).toEqual({ new })
	end)

	it("takes a warning away by its name", function()
		local storm, shop = warning("storm", "Weather"), warning("shop", "Refusal")
		expect(WarningRules.without({ storm, shop }, "storm")).toEqual({ shop })
	end)

	it("does not tell the screen again about the one that it shows already", function()
		local list = WarningRules.add({}, warning("storm", "Weather"), 0)
		local shown = Vide.source(nil :: WarningRules.Warning?)
		local times = 0
		local destroy = Vide.root(function()
			Vide.effect(function()
				if shown() then
					times += 1
				end
			end)
		end)
		shown(WarningRules.pick(list, 1))
		local first = times
		shown(WarningRules.pick(list, 2))
		destroy()
		expect(first).toBeGreaterThan(0)
		expect(times).toBe(first)
	end)
end)
