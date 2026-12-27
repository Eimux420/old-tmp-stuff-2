--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Controls = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineScreenSetup/Controls"
)
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const root = Vide.root

local screen: any
local takeAway: () -> ()

local function nothing() end

beforeEach(function()
	takeAway = root(function()
		local folder = Instance.new("Folder")
		local actions = {
			DragChoke = nothing,
			HoldChoke = nothing,
			HoldStart = nothing,
			PressGas = nothing,
		}
		local gas = {
			Read = function(_position: Vector2): number?
				return nil
			end,
		}
		for _, part in Controls.new(actions, gas :: any) do
			part.Parent = folder
		end
		screen = folder
	end)
end)

afterEach(function()
	takeAway()
	screen:Destroy()
	Controls.BatteryLight("Green")
	Controls.ChokeArrow("OK")
	Controls.FuelLight("Dry")
	Controls.IsTankEmpty(false)
	Controls.Caption("")
	Controls.BigPrompt(nil)
	Controls.CanStop(false)
end)

local function getStrip(name: string): any
	return screen:FindFirstChild(name, true)
end

describe("the three strips", function()
	it("have a tick while all is well", function()
		for name, word in { Battery = "Strong", Choke = "Right", Fuel = "Good" } do
			local strip = screen["Start helper"]:FindFirstChild(name, true)
			expect(strip.Turned.Word.Text).toBe(word)
			expect(strip.Turned.Sign.Icon.Visible).toBe(true)
			expect(strip.Turned.Sign.Mark.Visible).toBe(false)
		end
	end)

	it("point up for more choke and down for less", function()
		local strip = screen["Start helper"]:FindFirstChild("Choke", true)
		local sign = strip.Turned.Sign
		Controls.ChokeArrow("More")
		expect(strip.Turned.Word.Text).toBe("More")
		expect(sign.Icon.Sign.Rotation).toBe(90)
		Controls.ChokeArrow("Less")
		expect(strip.Turned.Word.Text).toBe("Less")
		expect(sign.Icon.Sign.Rotation).toBe(-90)
		expect(sign.Icon.Sign.ImageColor3).toEqual(Theme.RedTape)
	end)

	it("lie in no list that would draw the arrows unturned", function()
		local sign = screen["Start helper"]:FindFirstChild("Choke", true).Turned.Sign
		expect(sign:FindFirstChildWhichIsA("UIListLayout")).toBeNil()
	end)

	it("have a mark for a weak battery and wet plugs", function()
		Controls.BatteryLight("Yellow")
		Controls.FuelLight("Wet")
		for _, name in { "Battery", "Fuel" } do
			local sign = getStrip(name).Turned.Sign
			expect(sign.Icon.Visible).toBe(false)
			expect(sign.Mark.Visible).toBe(true)
		end
	end)
end)

describe("the strip Fuel", function()
	it("says that the tank is empty before anything about the plugs", function()
		Controls.IsTankEmpty(true)
		local strip = getStrip("Fuel").Turned
		for _, light in { "Dry", "Wet", "Flooded" } :: { any } do
			Controls.FuelLight(light)
			expect(strip.Word.Text).toBe("Empty")
			expect(strip.Sign.Icon.Visible).toBe(true)
			expect(strip.Sign.Icon.Sign.ImageColor3).toEqual(Theme.RedTape)
		end
	end)
end)

describe("the choke", function()
	it("says how far it is out", function()
		Controls.Choke(75)
		expect(getStrip("Out").Text).toBe("OUT 75%")
		Controls.Choke(9.6)
		expect(getStrip("Out").Text).toBe("OUT 10%")
		Controls.Choke(0)
	end)
end)

describe("the words over the dials", function()
	it("are either the big ones or the line", function()
		Controls.Caption("Engine off")
		expect(getStrip("Caption").Visible).toBe(true)
		expect(getStrip("Big prompt").Visible).toBe(false)
		Controls.BigPrompt("Pull choke")
		expect(getStrip("Caption").Visible).toBe(false)
		expect(getStrip("Big prompt").Visible).toBe(true)
	end)
end)
