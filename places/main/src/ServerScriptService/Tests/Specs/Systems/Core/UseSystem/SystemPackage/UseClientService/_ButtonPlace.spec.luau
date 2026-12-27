--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ButtonPlace = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService/_ButtonPlace"
)

-- A small phone and a laptop. The corner is what "View" and "Note" take there.
const PHONE: ButtonPlace.Free = {
	View = Vector2.new(705, 338),
	Edge = 10,
	Top = 58,
	Bottom = 102,
	Corner = Vector2.new(108, 136),
	Thumbs = Vector2.new(177, 90),
	Cards = {},
}
const LAPTOP: ButtonPlace.Free = {
	View = Vector2.new(1366, 700),
	Edge = 10,
	Top = 58,
	Bottom = 96,
	Corner = Vector2.new(108, 114),
	Thumbs = Vector2.zero,
	Cards = {},
}
const SIZE = Vector2.new(200, 70)
-- The thermometer with the bread, and the card about a part right beside it
const NEEDS, CARD = Rect.new(10, 64, 122, 252), Rect.new(120, 68, 290, 177)

local function find(x: number, y: number, free: ButtonPlace.Free?): Vector2
	return ButtonPlace.find(Vector2.new(x, y), SIZE, free or PHONE)
end

describe("ButtonPlace.find", function()
	it("puts the button on its thing where there is room", function()
		expect(find(300, 150)).toEqual(Vector2.new(300, 150))
	end)

	it("keeps it on the screen, below the bar and above what is at the bottom", function()
		expect(find(-500, 150)).toEqual(Vector2.new(110, 150))
		expect(find(300, -500)).toEqual(Vector2.new(300, 58 + 10 + 35))
		expect(find(300, 900)).toEqual(Vector2.new(300, 338 - 102 - 35))
	end)

	it("goes below what stands in the top right corner", function()
		-- Its right edge would be 1 pixel in that corner, and then all of it.
		expect(find(1159, 0, LAPTOP)).toEqual(Vector2.new(1159, 58 + 114 + 35))
		expect(find(2000, 0, LAPTOP)).toEqual(Vector2.new(1256, 58 + 114 + 35))
		-- One pixel farther left it has the whole height again.
		expect(find(1158, 0, LAPTOP)).toEqual(Vector2.new(1158, 58 + 10 + 35))
	end)

	it("stays on its thing below that corner", function()
		expect(find(2000, 400, LAPTOP)).toEqual(Vector2.new(1256, 400))
	end)

	it("can have a place far away for one that is a few pixels narrower", function()
		-- Measured in the game at 780 x 360, with the eyes straight on a wheel. Under a
		-- finger the button is that much narrower, so nothing may place it again there.
		local free = table.clone(PHONE)
		free.View = Vector2.new(685, 338)
		free.Corner = Vector2.new(206, 86)
		local wheel = Vector2.new(342, 116)
		expect(ButtonPlace.find(wheel, Vector2.new(279, 70), free)).toEqual(Vector2.new(342, 179))
		expect(ButtonPlace.find(wheel, Vector2.new(267, 70), free)).toEqual(wheel)
	end)

	it("goes beside that corner on a small phone, which has no room below it", function()
		expect(find(900, 0)).toEqual(Vector2.new(497, 58 + 10 + 35))
		expect(find(900, 190)).toEqual(Vector2.new(497, 190))
		expect(find(497, 190)).toEqual(Vector2.new(497, 190))
	end)

	it("goes beside a list that is open in that corner", function()
		local free = table.clone(PHONE)
		free.Corner = Vector2.new(448, 190)
		expect(find(333, 0, free)).toEqual(Vector2.new(157, 58 + 10 + 35))
	end)

	it("goes under a wide list, and left of the buttons under the thumb", function()
		local free = table.clone(PHONE)
		free.Corner = Vector2.new(540, 180)
		expect(find(600, 0, free)).toEqual(Vector2.new(605 - 10 - 177, 58 + 180 + 35))
	end)

	it("goes under the open bag on the smallest phone, but not with full hands", function()
		-- 568 x 320 with a notch, with one kind of food in the bag
		local free: ButtonPlace.Free = {
			View = Vector2.new(474, 320),
			Edge = 10,
			Top = 58,
			Bottom = 102,
			Corner = Vector2.new(384, 184),
			Thumbs = Vector2.new(177, 90),
			Cards = {},
		}
		local at = find(300, 150, free)
		expect(at.Y - SIZE.Y / 2).toBe(58 + 184)
		expect(at.Y + SIZE.Y / 2).toBeLessThan(320)
		-- Left of Run
		expect(at.X + SIZE.X / 2).toBeLessThan(474 - 177)
		-- With something in the hands, the strip for putting it down is there.
		free.HasDrop = true
		expect(find(300, 150, free).Y).toBe(150)
	end)

	it("goes to the right of a card that it would lie on", function()
		local free = table.clone(PHONE)
		free.Cards = { CARD }
		local small = Vector2.new(170, 70)
		local at = ButtonPlace.find(Vector2.new(312, 180), small, free)
		expect(at.X - small.X / 2).toBeGreaterThan(290)
		-- Beside it already, and under it, it stays on its thing.
		expect(ButtonPlace.find(Vector2.new(400, 180), small, free)).toEqual(Vector2.new(400, 180))
		local under = table.clone(LAPTOP)
		under.Cards = free.Cards
		expect(ButtonPlace.find(Vector2.new(312, 400), small, under)).toEqual(Vector2.new(312, 400))
	end)

	it("goes to the right of the thermometer for a door at the left edge", function()
		local free = table.clone(LAPTOP)
		free.Cards = { NEEDS }
		local close = Vector2.new(116, 48)
		local at = ButtonPlace.find(Vector2.new(-300, 40), close, free)
		expect(at).toEqual(Vector2.new(122 + 10 + 58, 58 + 10 + 24))
		-- A thing under it has its button on it.
		at = ButtonPlace.find(Vector2.new(80, 400), close, free)
		expect(at).toEqual(Vector2.new(80, 400))
	end)

	it("goes on to the right of the card beside the thermometer", function()
		local free = table.clone(LAPTOP)
		free.Cards = { NEEDS, CARD }
		local close = Vector2.new(116, 48)
		local at = ButtonPlace.find(Vector2.new(-300, 40), close, free)
		expect(at).toEqual(Vector2.new(290 + 10 + 58, 58 + 10 + 24))
		-- Under the card it has room.
		at = ButtonPlace.find(Vector2.new(210, 215), close, free)
		expect(at).toEqual(Vector2.new(210, 215))
	end)

	it("goes under the page with the goal, and only where it would lie on it", function()
		local free = table.clone(PHONE)
		free.Goal = Rect.new(250, 0, 480, 81)
		expect(find(300, 0, free)).toEqual(Vector2.new(300, 81 + 35))
		expect(find(300, 160, free)).toEqual(Vector2.new(300, 160))
		expect(find(110, 0, free)).toEqual(Vector2.new(110, 58 + 10 + 35))
	end)

	it("squeezes in between the bag and Run on the smallest phone", function()
		-- Measured in the game at 568 x 320 with a notch
		local free: ButtonPlace.Free = {
			View = Vector2.new(473, 298),
			Edge = 10,
			Top = 58,
			Bottom = 102,
			Corner = Vector2.new(206, 86),
			Thumbs = Vector2.new(177, 90),
			Cards = { Rect.new(73, 68, 242, 177) },
		}
		local fitWheel = Vector2.new(149, 70)
		local at = ButtonPlace.find(Vector2.new(192, 103), fitWheel, free)
		expect(at.X - fitWheel.X / 2).toBeGreaterThan(242)
		-- Under the bag, and over Run
		expect(at.Y - fitWheel.Y / 2).toBeGreaterThan(128)
		expect(208 - at.Y - fitWheel.Y / 2).toBeGreaterThan(0)
		-- A wider one has no room there.
		local wide = Vector2.new(263, 70)
		expect(ButtonPlace.find(Vector2.new(154, 179), wide, free).X).toBe(154)
	end)

	it("stays on its thing when there is no room beside the card", function()
		local free = table.clone(PHONE)
		free.Cards = { Rect.new(120, 68, 600, 177) }
		expect(find(312, 150, free)).toEqual(find(312, 150))
	end)

	it("takes the middle where there is no room at all", function()
		local small = table.clone(PHONE)
		small.View = Vector2.new(150, 200)
		expect(ButtonPlace.find(Vector2.new(0, 0), SIZE, small).X).toBe(75)
	end)
end)

describe("ButtonPlace.isInCorner", function()
	-- Jump and Run on a small phone, and a dot that a finger can hit.
	local CORNER, DOT = Vector2.new(177, 90), Vector2.new(44, 44)

	it.each({
		{ Case = "on Jump", X = 650, Y = 290, Is = true },
		{ Case = "beside Run, so that they touch", X = 507, Y = 290, Is = true },
		{ Case = "left of Run", X = 506, Y = 290, Is = false },
		{ Case = "over them", X = 650, Y = 226, Is = false },
		{ Case = "in the middle of the screen", X = 350, Y = 170, Is = false },
	})("answers $Is $Case", function(row)
		local at = Vector2.new(row.X, row.Y)
		expect(ButtonPlace.isInCorner(at, DOT, PHONE.View, CORNER)).toBe(row.Is)
	end)
end)
