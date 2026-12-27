--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LoanBook = require("@game/ServerScriptService/Modules/Utilities/LoanBook")

-- What happened to the pretend camera and chat, in order.
local log: { string } = {}
local book: LoanBook.LoanBook

local function thing(name: string): LoanBook.Thing
	return {
		Take = function()
			table.insert(log, `{name} taken`)
			return function()
				table.insert(log, `{name} back`)
			end
		end,
	}
end

describe("LoanBook", function()
	beforeEach(function()
		log = {}
		book = LoanBook.new({ Camera = thing("Camera"), Chat = thing("Chat") })
	end)

	it("takes a thing away, and puts it back", function()
		book:Borrow("Work mode", { "Camera", "Chat" })
		local isLent = book:IsLent("Camera")
		book:GiveBack("Work mode")

		expect(isLent).toBe(true)
		expect(book:IsLent("Camera")).toBe(false)
		expect(log).toEqual({ "Camera taken", "Chat taken", "Camera back", "Chat back" })
	end)

	it("puts a thing back only when its last borrower is done", function()
		book:Borrow("Work mode", { "Camera", "Chat" })
		book:Borrow("Van", { "Camera" })

		book:GiveBack("Work mode")
		expect(log).toEqual({ "Camera taken", "Chat taken", "Chat back" })
		expect(book:IsLent("Camera")).toBe(true)

		book:GiveBack("Van")
		expect(log).toEqual({ "Camera taken", "Chat taken", "Chat back", "Camera back" })
	end)

	it("lets a borrower ask for more, and give all of it back at once", function()
		book:Borrow("Van", { "Camera" })
		book:Borrow("Van", { "Camera", "Chat" })

		book:GiveBack("Van")

		expect(log).toEqual({ "Camera taken", "Chat taken", "Camera back", "Chat back" })
	end)

	it("changes nothing for somebody who has borrowed nothing", function()
		book:Borrow("Van", { "Camera" })

		book:GiveBack("Work mode")
		book:GiveBack("Work mode")

		expect(book:IsLent("Camera")).toBe(true)
		expect(log).toEqual({ "Camera taken" })
	end)

	it("lends a thing again after it was put back", function()
		book:Borrow("Van", { "Camera" })
		book:GiveBack("Van")
		book:Borrow("Van", { "Camera" })

		expect(log).toEqual({ "Camera taken", "Camera back", "Camera taken" })
	end)

	it("names a thing it does not have", function()
		expect(function()
			book:Borrow("Van", { "Camera", "Moon" })
		end).toThrow("Moon")
		-- And it has taken nothing.
		expect(log).toEqual({})
	end)
end)
