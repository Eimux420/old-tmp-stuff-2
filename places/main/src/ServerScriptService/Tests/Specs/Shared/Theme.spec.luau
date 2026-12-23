--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

-- What a child reads on a small phone in the sun
const LEAST = 4.5

local function linear(part: number): number
	return if part <= 0.04045 then part / 12.92 else ((part + 0.055) / 1.055) ^ 2.4
end

local function brightness(colour: Color3): number
	return 0.2126 * linear(colour.R) + 0.7152 * linear(colour.G) + 0.0722 * linear(colour.B)
end

local function contrast(a: Color3, b: Color3): number
	local one, other = brightness(a), brightness(b)
	return (math.max(one, other) + 0.05) / (math.min(one, other) + 0.05)
end

const PAIRS: { { any } } = {
	{ "ink on tape", Theme.Ink, Theme.Tape },
	{ "ink on the yellow pen", Theme.Ink, Theme.YellowPen },
	{ "chalk on black tape", Theme.Chalk, Theme.BlackTape },
	{ "chalk on red tape", Theme.Chalk, Theme.RedTape },
	{ "grey ink on grey tape", Theme.GreyInk, Theme.GreyTape },
	{ "the pen on the notepad", Theme.PenBlue, Theme.Page },
	{ "ink on the envelope", Theme.Ink, Theme.Envelope },
}

describe("words", function()
	it.each(PAIRS)("should be easy to read: %s", function(_, words: Color3, under: Color3)
		expect(contrast(words, under)).toBeGreaterThanOrEqual(LEAST)
	end)
end)
