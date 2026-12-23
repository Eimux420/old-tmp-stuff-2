--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SheetLoad = require("@game/ServerScriptService/Modules/Shared/Look/SheetLoad")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

describe("tape", function()
	it("should be plain in its own colour until the sheet has loaded", function()
		const kind = Vide.source("Cream" :: Tape.Kind)
		const destroy, made = Vide.root(function()
			return Tape.tape({ Kind = kind })
		end)
		const strip = made :: ImageLabel
		expect(strip.BackgroundTransparency).toBe(SheetLoad.plain())
		expect(strip.BackgroundColor3).toEqual(Theme.Tape)
		expect(strip.ImageColor3).toEqual(Theme.Tape)
		kind("Red")
		expect(strip.BackgroundColor3).toEqual(Theme.RedTape)
		destroy()
	end)
end)
