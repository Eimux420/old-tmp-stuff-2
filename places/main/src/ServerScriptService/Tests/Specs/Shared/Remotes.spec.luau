--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NetRouter =
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetRouter")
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
	it("lists file 04's client remotes with their limits", function()
		local limits: { [string]: number? } = {}
		for _, remote in Remotes.List do
			if remote.IsFromClient then
				limits[remote.Name] = remote.PerSecond
			end
		end
		expect(limits).toEqual(LIMITS)
	end)

	it("gives FitPart the burst of 4 from file 04's example", function()
		local burst = nil
		for _, remote in Remotes.List do
			if remote.Name == "FitPart" then
				burst = remote.Burst
			end
		end
		expect(burst).toBe(4)
	end)

	it("gives every client remote a limit and a burst the router takes", function()
		expect(function()
			NetRouter.new(Remotes.List, function() end)
		end).never.toThrow()
	end)

	it("lists the 4 server remotes", function()
		local names = {}
		for _, remote in Remotes.List do
			if not remote.IsFromClient then
				table.insert(names, remote.Name)
			end
		end
		table.sort(names)
		expect(names).toEqual({ "Delta", "Fx", "Notify", "Snapshot" })
	end)

	it("gives every remote a name of its own", function()
		local seen: { [string]: boolean } = {}
		local repeated = {}
		for _, remote in Remotes.List do
			if seen[remote.Name] then
				table.insert(repeated, remote.Name)
			end
			seen[remote.Name] = true
		end
		expect(repeated).toEqual({})
	end)

	it("gives every text argument a limit", function()
		local unlimited = {}
		for _, remote in Remotes.List do
			for _, arg in remote.Args do
				if table.find(arg.Kinds, "string") and arg.MaxLength == nil then
					table.insert(unlimited, `{remote.Name}.{arg.Name}`)
				end
			end
		end
		expect(unlimited).toEqual({})
	end)

	it("makes only CarReport and Fx unreliable", function()
		local unreliable = {}
		for _, remote in Remotes.List do
			if remote.IsUnreliable then
				table.insert(unreliable, remote.Name)
			end
		end
		table.sort(unreliable)
		expect(unreliable).toEqual({ "CarReport", "Fx" })
	end)
end)
