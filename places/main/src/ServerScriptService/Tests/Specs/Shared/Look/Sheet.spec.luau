--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")

const pictures = Sheet.Pictures

describe("Pictures", function()
	it("should all lie on the sheet", function()
		for _, picture in pictures do
			expect(picture.X).toBeGreaterThanOrEqual(0)
			expect(picture.Y).toBeGreaterThanOrEqual(0)
			expect(picture.X + picture.Width).toBeLessThanOrEqual(Sheet.Size)
			expect(picture.Y + picture.Height).toBeLessThanOrEqual(Sheet.Size)
		end
	end)

	it("should never lie on each other", function()
		const onEachOther: { string } = {}
		for name, a in pictures do
			for other, b in pictures do
				local isAcross = a.X < b.X + b.Width and b.X < a.X + a.Width
				local isAlong = a.Y < b.Y + b.Height and b.Y < a.Y + a.Height
				if name < other and isAcross and isAlong then
					table.insert(onEachOther, `{name} and {other}`)
				end
			end
		end
		expect(onEachOther).toEqual({})
	end)
end)

describe("sizeOf", function()
	it("should leave out the edge for the shadow", function()
		expect(Sheet.sizeOf("TapeStrip")).toEqual(Vector2.new(120, 48))
	end)
end)

describe("show", function()
	it("should start at the other side when it is turned over", function()
		local picture = pictures.BigArrow
		local straight, over = Sheet.show("BigArrow"), Sheet.show("BigArrow", true)
		expect(straight.ImageRectOffset).toEqual(Vector2.new(picture.X, picture.Y))
		expect(over.ImageRectOffset).toEqual(Vector2.new(picture.X + picture.Width, picture.Y))
		expect(over.ImageRectSize).toEqual(Vector2.new(-picture.Width, picture.Height))
	end)
end)

describe("Icons", function()
	it("should each have a picture", function()
		const without: { string } = {}
		for name, drawn in Icon.Icons do
			if pictures[drawn.Picture] == nil then
				table.insert(without, name)
			end
		end
		expect(without).toEqual({})
	end)
end)
