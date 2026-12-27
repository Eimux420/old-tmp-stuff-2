--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Pointer = require("@game/ServerScriptService/Modules/Shared/Look/Pointer")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

-- One with a ring that is wider than it is high. Its screen is nowhere, so the words have
-- no room there.
local function newPointer(thing: () -> Rect?): (Instance, () -> ())
	const destroy, made = Vide.root(function()
		return Pointer.pointer({
			Words = function()
				return { Head = "Open your bag", More = "There is food in it" }
			end,
			Thing = thing,
			Taken = function()
				return {}
			end,
			Ring = function(): Vector2?
				return Vector2.new(16, 5)
			end,
		})
	end)
	const screen = Instance.new("ScreenGui")
	made.Parent = screen
	return made, function()
		destroy()
		screen:Destroy()
	end
end

local function isVisible(made: Instance, name: string): boolean
	return (made:FindFirstChild(name) :: Frame).Visible
end

describe("Pointer.pointer", function()
	it("takes no taps, and hides together with its thing", function()
		const made, destroy = newPointer(Vide.source(nil :: Rect?))
		expect(isVisible(made, "Drawn")).toBe(false)
		expect(isVisible(made, "Around")).toBe(false)
		for _, piece in made:GetDescendants() do
			if piece:IsA("GuiObject") then
				expect({ piece.Name, piece.Active } :: { any }).toEqual(
					{ piece.Name, false } :: { any }
				)
			end
		end
		destroy()
	end)

	it("keeps the ring where the words have no room", function()
		const thing = Vide.source(nil :: Rect?)
		const made, destroy = newPointer(thing)
		thing(Rect.new(100, 40, 160, 100))
		expect(isVisible(made, "Drawn")).toBe(false)
		expect(isVisible(made, "Around")).toBe(true)
		const size = (made:FindFirstChild("Around") :: Frame).Size
		expect(size.X.Offset).toBeGreaterThan(size.Y.Offset)
		expect(size.Y.Offset).toBeGreaterThan(60)
		destroy()
	end)
end)
