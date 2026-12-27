--!strict

const FakeCloud = require("../SystemPackage/FakeCloud")
const SaveTypes = require("../SystemPackage/SaveTypes")

-- The name of the data store. Every farm is in it, so it never changes.
const SAVES = "Saves"

type Options = { Name: string, IsMock: boolean? }
type RobloxStore = { new: (options: Options) -> SaveTypes.Store }

--[[
	Where the saves are kept. In a published place they go to Roblox's data
	stores. In Studio a farm is only in the memory of the test, whatever place is
	open there, so no test can harm a real one.

	loadRobloxStore loads the module that brings ProfileStore, and is not called in
	Studio: loading it there already writes a key to the real data stores.
]]
local function pickStore(isStudio: boolean, loadRobloxStore: () -> RobloxStore): SaveTypes.Store
	if isStudio then
		return FakeCloud.new():AddServer().Store
	end
	return loadRobloxStore().new({ Name = SAVES })
end

return pickStore
