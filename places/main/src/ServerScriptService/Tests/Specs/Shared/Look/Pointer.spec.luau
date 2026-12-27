--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Pointer = require("@game/ServerScriptService/Modules/Shared/Look/Pointer")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

describe("Pointer.pointer", function()
	it("takes no taps, and hides together with its thing", function()
		const thing = Vide.source(nil :: Rect?)
		const destroy, made = Vide.root(function()
			return Pointer.pointer({
				Words = function()
					return { Head = "Open your bag", More = "There is food in it" }
				end,
				Thing = thing,
				Taken = function()
					return {}
				end,
				HasRing = function()
					return true
				end,
			})
		end)
		const screen = Instance.new("ScreenGui")
		made.Parent = screen
		const drawn = made:FindFirstChild("Drawn") :: Frame
		expect(drawn.Visible).toBe(false)
		for _, piece in made:GetDescendants() do
			if piece:IsA("GuiObject") then
				expect({ piece.Name, piece.Active } :: { any }).toEqual(
					{ piece.Name, false } :: { any }
				)
			end
		end
		destroy()
		screen:Destroy()
	end)
end)
