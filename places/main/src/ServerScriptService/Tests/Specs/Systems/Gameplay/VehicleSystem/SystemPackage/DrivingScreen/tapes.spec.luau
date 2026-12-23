--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const tapeTab = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingScreen/tapeTab"
)
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const thumbTape = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/thumbTape"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const root, source = Vide.root, Vide.source

-- Builds a component, and takes it away again after the look at it.
local function with(build: () -> Instance, look: (built: any) -> ())
	local built: Instance
	local destroy = root(function()
		built = build()
	end)
	look(built)
	destroy()
end

describe("a piece of tape at the top", function()
	it("changes its sign together with its word", function()
		local canStop = source(true)
		with(function()
			return tapeTab({
				Name = "Ignition",
				Icon = function()
					return if canStop() then "Stop" else "Tighten"
				end,
				Text = function()
					return if canStop() then "Stop" else "Start"
				end,
				LayoutOrder = 1,
			})
		end, function(tab)
			local sign = tab.Turned.Signs.Icon.Sign
			local stop = sign.ImageRectOffset
			canStop(false)
			expect(tab.Turned.Word.Text).toBe("Start")
			expect(sign.ImageRectOffset).never.toEqual(stop)
		end)
	end)

	it("is cream with its word, and grey with a lock while it isn't possible", function()
		local isLocked, words = source(false), source("Unstuck")
		with(function()
			return tapeTab({
				Name = "PutUpright",
				Icon = "Hand",
				Text = words,
				LayoutOrder = 1,
				IsLocked = isLocked,
			})
		end, function(tab)
			local tape, word = tab.Turned.Tape, tab.Turned.Word
			expect(word.Text).toBe("Unstuck")
			expect(tape.ImageColor3).toEqual(Theme.Tape)
			expect(word.TextColor3).toEqual(Theme.Ink)
			isLocked(true)
			words("Unstuck 43")
			expect(word.Text).toBe("Unstuck 43")
			expect(tape.ImageColor3).toEqual(Theme.GreyTape)
			expect(word.TextColor3).toEqual(Theme.GreyInk)
		end)
	end)

	it("has a red ring while what it switches is on", function()
		local isOn = source(false)
		with(function()
			return tapeTab({
				Name = "Lights",
				Icon = "Lights",
				Text = "Lights",
				LayoutOrder = 0,
				IsOn = isOn,
			})
		end, function(tab)
			expect(tab.Turned.PenRing.Visible).toBe(false)
			isOn(true)
			expect(tab.Turned.PenRing.Visible).toBe(true)
		end)
	end)

	it("isn't turned itself, because it lies in a list", function()
		with(function()
			return tapeTab({ Name = "View", Icon = "View", Text = "View", LayoutOrder = 2 })
		end, function(tab)
			expect(tab.Rotation).toBe(0)
			expect(tab.Turned.Rotation).never.toBe(0)
		end)
	end)
end)

describe("the tape under a thumb", function()
	it("gives in as far as the thumb presses", function()
		local pressed = source(0)
		with(function()
			return thumbTape({ Turn = 1, Pressed = pressed, Children = {} })
		end, function(tape)
			expect(tape.UIScale.Scale).toBe(1)
			expect(tape.Tape.ImageColor3).toEqual(Theme.BlackTape)
			pressed(0.5)
			local half = tape.UIScale.Scale
			pressed(1)
			expect(half).toBeLessThan(1)
			expect(tape.UIScale.Scale).toBeLessThan(half)
			expect(tape.Tape.ImageColor3.R).toBeLessThan(Theme.BlackTape.R)
		end)
	end)
end)
