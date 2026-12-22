--!strict

--[[
	Who has borrowed what. Several borrowers can have the same thing at once,
	such as a seat and the close view for bolts, which both take the camera. It
	is taken away for the first one and put back after the last one.
]]
local Module = {}
Module.__index = Module

export type Thing = {
	-- Takes the thing away from its normal owner. Returns what puts it back.
	Take: () -> () -> (),
}

type Entry = {
	Borrowers: { [string]: boolean? },
	PutBack: () -> (),
}

export type LoanBook = typeof(setmetatable(
	{} :: {
		Things: { [string]: Thing },
		-- Only what is lent.
		Entries: { [string]: Entry? },
	},
	Module
))

function Module.new(things: { [string]: Thing }): LoanBook
	return setmetatable({ Things = things, Entries = {} }, Module)
end

--[[
	Lends things to a borrower, until they give back all they have.
]]
function Module.Borrow(self: LoanBook, borrower: string, names: { string })
	for _, name in names do
		if self.Things[name] == nil then
			error(`{borrower} can't borrow {name}, which is not in the book`, 2)
		end
	end
	for _, name in names do
		local entry = self.Entries[name]
		if entry then
			entry.Borrowers[borrower] = true
		else
			self.Entries[name] = {
				Borrowers = { [borrower] = true },
				PutBack = self.Things[name].Take(),
			}
		end
	end
end

--[[
	Ends every loan of a borrower. It does nothing when they have none.
]]
function Module.GiveBack(self: LoanBook, borrower: string)
	local done = {}
	for name, entry in self.Entries do
		if entry and entry.Borrowers[borrower] then
			entry.Borrowers[borrower] = nil
			if next(entry.Borrowers) == nil then
				table.insert(done, name)
			end
		end
	end
	table.sort(done)
	for _, name in done do
		local entry = self.Entries[name] :: Entry
		self.Entries[name] = nil
		entry.PutBack()
	end
end

function Module.IsLent(self: LoanBook, name: string): boolean
	return self.Entries[name] ~= nil
end

return Module
