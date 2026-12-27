--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const ThumbTape = require("@game/ServerScriptService/Modules/Shared/Look/ThumbTape")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

local function scaleOf(piece: Instance): number
	return (piece:FindFirstChildOfClass("UIScale") :: UIScale).Scale
end

describe("ground", function()
	it("should give in as far as the thumb presses", function()
		const pressed = Vide.source(0)
		const destroy, piece = Vide.root(function()
			return ThumbTape.ground({ Turn = 0, Pressed = pressed, Children = {} })
		end)
		expect(scaleOf(piece)).toBe(1)
		pressed(0.5)
		const half = scaleOf(piece)
		expect(half).toBeLessThan(1)
		pressed(1)
		expect(scaleOf(piece)).toBeLessThan(half)
		destroy()
	end)

	it("should be black, or the tape it is told to be", function()
		const kind = Vide.source("Black" :: Tape.Kind)
		const destroy, black, changing = Vide.root(function()
			local function up(): number
				return 0
			end
			return ThumbTape.ground({ Turn = 0, Pressed = up, Children = {} }),
				ThumbTape.ground({ Turn = 0, Kind = kind, Pressed = up, Children = {} })
		end)
		local function colourOf(piece: Instance): Color3
			return (piece:FindFirstChild("Tape") :: ImageLabel).ImageColor3
		end
		expect(colourOf(black)).toEqual(Theme.BlackTape)
		expect(colourOf(changing)).toEqual(Theme.BlackTape)
		kind("Red")
		expect(colourOf(changing)).toEqual(Theme.RedTape)
		destroy()
	end)

	it("should carry what is written on it", function()
		const words = Instance.new("TextLabel")
		const destroy, piece = Vide.root(function()
			return ThumbTape.ground({
				Turn = 0,
				Pressed = function()
					return 0
				end,
				Children = { words },
			})
		end)
		expect(words.Parent).toBe(piece)
		destroy()
	end)
end)

describe("thumbTape", function()
	it("should be up, or all the way down", function()
		const isPressed = Vide.source(false)
		const destroy, piece = Vide.root(function()
			return ThumbTape.thumbTape({
				Icon = "Run",
				Words = "Run",
				Turn = 0,
				Size = function()
					return 100
				end,
				IsPressed = isPressed,
			})
		end)
		expect(scaleOf(piece)).toBe(1)
		expect((piece:FindFirstChild("Word", true) :: TextLabel).Text).toBe("Run")
		isPressed(true)
		expect(scaleOf(piece)).toBeCloseTo(0.95)
		destroy()
	end)
end)
