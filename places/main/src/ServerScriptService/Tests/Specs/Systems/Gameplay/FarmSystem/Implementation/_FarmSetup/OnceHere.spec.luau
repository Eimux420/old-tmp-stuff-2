--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ArrivalSigns = require(
	"@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/SystemPackage/ArrivalSigns"
)
const OnceHere = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/OnceHere"
)

describe("OnceHere", function()
	local ben: Player
	local heard: { string }

	beforeEach(function()
		-- Specs cannot make a player. A folder has attributes too.
		ben = Instance.new("Folder") :: any
		heard = {}
	end)

	local function tell(words: string)
		OnceHere.tell(ben, function()
			table.insert(heard, words)
		end)
	end

	local function arrive(place: string?)
		ben:SetAttribute(ArrivalSigns.Place, place)
		task.wait()
	end

	it("waits until the player has arrived, and says it once", function()
		tell("Anna has left.")
		expect(heard).toEqual({})

		arrive("Gate")
		arrive(nil)
		arrive("Bed")

		expect(heard).toEqual({ "Anna has left." })
	end)

	it("says it at once to a player who is here", function()
		arrive("Bed")
		tell("Anna has left.")
		expect(heard).toEqual({ "Anna has left." })
	end)

	it("says only the newest", function()
		tell("Anna has left.")
		tell("Cem has left.")
		arrive("Gate")
		expect(heard).toEqual({ "Cem has left." })
	end)

	it("says nothing more after the player has gone", function()
		tell("Anna has left.")
		OnceHere.forget(ben)
		arrive("Gate")
		expect(heard).toEqual({})
	end)
end)
