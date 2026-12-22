--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

describe("Signal", function()
	it("tells every listener, in the order they came", function()
		local bought: Signal.Signal<string, number> = Signal.new()
		local heard = {}
		bought:Connect(function(item, price)
			table.insert(heard, `one: {item} for {price}`)
		end)
		bought:Connect(function(item)
			table.insert(heard, `two: {item}`)
		end)

		bought:Fire("battery", 120)

		-- They have all run by the time Fire is back.
		expect(heard).toEqual({ "one: battery for 120", "two: battery" })
	end)

	it("stops telling a listener who has left", function()
		local lit: Signal.Signal<string> = Signal.new()
		local heard = 0
		local leave = lit:Connect(function()
			heard += 1
		end)
		lit:Fire("stove")

		leave()
		leave()
		lit:Fire("stove")

		expect(heard).toBe(1)
	end)

	it("tells the others when one listener waits", function()
		local lit: Signal.Signal<> = Signal.new()
		local heard = {}
		lit:Connect(function()
			coroutine.yield()
			table.insert(heard, "never")
		end)
		lit:Connect(function()
			table.insert(heard, "second")
		end)

		lit:Fire()

		expect(heard).toEqual({ "second" })
	end)

	it("lets a listener leave, or bring another, while it is told", function()
		local lit: Signal.Signal<> = Signal.new()
		local heard = {}
		local leave: () -> ()
		leave = lit:Connect(function()
			table.insert(heard, "once")
			leave()
			lit:Connect(function()
				table.insert(heard, "new")
			end)
		end)
		lit:Connect(function()
			table.insert(heard, "always")
		end)

		lit:Fire()
		-- Whoever comes during a message hears the next one.
		expect(heard).toEqual({ "once", "always" })
		lit:Fire()

		expect(heard).toEqual({ "once", "always", "always", "new" })
	end)

	it("does not tell a listener whom an earlier one has sent away", function()
		local lit: Signal.Signal<> = Signal.new()
		local heard = 0
		local leaveSecond: (() -> ())? = nil
		lit:Connect(function()
			if leaveSecond then
				leaveSecond()
			end
		end)
		leaveSecond = lit:Connect(function()
			heard += 1
		end)

		lit:Fire()

		expect(heard).toBe(0)
	end)
end)
