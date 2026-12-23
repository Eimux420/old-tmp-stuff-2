--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

describe("tape", function()
	it("should be a strip in its colour, also before the sheet has loaded", function()
		const kind = Vide.source("Cream" :: Tape.Kind)
		const destroy, strip = Vide.root(function()
			return Tape.tape({ Kind = kind })
		end)
		const plain = strip:FindFirstChild("Plain") :: Frame?
		expect((strip :: ImageLabel).ImageColor3).toEqual(Theme.Tape)
		-- The specs before this one can have loaded it.
		if plain then
			expect(plain.BackgroundColor3).toEqual(Theme.Tape)
			kind("Red")
			expect(plain.BackgroundColor3).toEqual(Theme.RedTape)
		end
		destroy()
	end)
end)
