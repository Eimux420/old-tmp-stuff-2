--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ThumbTape = require("@game/ServerScriptService/Modules/Shared/Look/ThumbTape")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

local function size(): number
	return 100
end

local function scaleOf(piece: Instance): number
	return (piece:FindFirstChildOfClass("UIScale") :: UIScale).Scale
end

describe("thumbTape", function()
	it("should go down as far as the thumb is up on it", function()
		const pressed = Vide.source(0)
		const destroy, piece = Vide.root(function()
			return ThumbTape.thumbTape({
				Icon = "Stop",
				Words = "Brake",
				Turn = 0,
				Size = size,
				Pressed = pressed,
			})
		end)
		expect(scaleOf(piece)).toBe(1)
		pressed(0.5)
		const half = scaleOf(piece)
		expect(half).toBeLessThan(1)
		pressed(1)
		const whole = scaleOf(piece)
		expect(whole).toBeLessThan(half)
		pressed(3)
		expect(scaleOf(piece)).toBe(whole)
		destroy()
	end)

	it("should be up or all the way down for a button", function()
		const isPressed = Vide.source(false)
		const destroy, piece = Vide.root(function()
			return ThumbTape.thumbTape({
				Icon = "Run",
				Words = "Run",
				Turn = 0,
				Size = size,
				IsPressed = isPressed,
			})
		end)
		expect(scaleOf(piece)).toBe(1)
		isPressed(true)
		expect(scaleOf(piece)).toBeCloseTo(0.95)
		destroy()
	end)

	it("should have a larger sign when there is no word", function()
		local function signOf(words: string?): (number, boolean)
			const destroy, piece = Vide.root(function()
				return ThumbTape.thumbTape({
					Icon = "Left",
					Words = words,
					Turn = 0,
					Size = size,
				})
			end)
			const side = (piece:FindFirstChild("Icon", true) :: ImageLabel).Size.X.Offset
			const hasWord = piece:FindFirstChild("Word", true) ~= nil
			destroy()
			return side, hasWord
		end
		const alone, hasNoWord = signOf(nil)
		const beside, hasWord = signOf("Left")
		expect(hasNoWord).toBe(false)
		expect(hasWord).toBe(true)
		expect(alone).toBeGreaterThan(beside)
	end)
end)
