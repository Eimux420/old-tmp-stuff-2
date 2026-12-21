--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

-- Calls per second from file 04, section 3.5.
const LIMITS: { [string]: number } = {
	Interact = 5,
	PickUp = 4,
	Drop = 4,
	Store = 4,
	Take = 4,
	FitPart = 2,
	RemovePart = 2,
	Bolt = 10,
	CarControl = 20,
	CarReport = 15,
	Unstuck = 1 / 60,
	Tow = 1 / 10,
	Buy = 3,
	Order = 3,
	Sell = 3,
	Use = 3,
	Job = 5,
	Revive = 5,
	Crew = 2,
	Ping = 2,
	QuickChat = 2,
	SetText = 1 / 10,
	Settings = 5,
	RoadCheck = 1 / 2,
	Race = 1 / 2,
	Dev = 5,
}

describe("Remotes", function()
	it("lists file 04's 26 client remotes with their limits", function()
		local count = 0
		for _, remote in Remotes.List do
			if remote.FromClient then
				count += 1
				expect(LIMITS[remote.Name]).toBeDefined()
				expect(remote.PerSecond).toBeCloseTo(LIMITS[remote.Name], 6)
			end
		end
		expect(count).toBe(26)
	end)

	it("lists the 4 server remotes", function()
		local names = {}
		for _, remote in Remotes.List do
			if not remote.FromClient then
				table.insert(names, remote.Name)
			end
		end
		table.sort(names)
		expect(names).toEqual({ "Delta", "Fx", "Notify", "Snapshot" })
	end)

	it("gives every remote a name of its own", function()
		local seen: { [string]: boolean } = {}
		for _, remote in Remotes.List do
			expect(seen[remote.Name]).toBeUndefined()
			seen[remote.Name] = true
		end
	end)

	it("makes only CarReport and Fx unreliable", function()
		local unreliable = {}
		for _, remote in Remotes.List do
			if remote.Unreliable then
				table.insert(unreliable, remote.Name)
			end
		end
		table.sort(unreliable)
		expect(unreliable).toEqual({ "CarReport", "Fx" })
	end)

	it("finds a remote by its name", function()
		local fitPart = Remotes.ByName.FitPart
		expect(fitPart).toBeDefined()
		expect(fitPart.Name).toBe("FitPart")
		expect(#fitPart.Args).toBe(2)
	end)
end)
