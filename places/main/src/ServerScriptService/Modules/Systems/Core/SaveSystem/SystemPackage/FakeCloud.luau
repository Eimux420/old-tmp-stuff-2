--!strict

const HttpService = game:GetService("HttpService")

const SaveTypes = require("./SaveTypes")

type Holder = SaveTypes.Holder
type RawSave = SaveTypes.RawSave
type Session = SaveTypes.Session

-- One server on the cloud.
export type FakeServer = {
	Store: SaveTypes.Store,
	-- Stops the server at once, without any last write.
	Crash: () -> (),
}

-- The session that holds a save. A new one takes its place with every claim.
type Owner = {
	Server: FakeServer,
	-- Writes a last time and lets go, because another server asks for the save.
	-- Says whether that write can still come: a crashed server sends none.
	GiveWay: () -> boolean,
}

-- Seconds a server waits for the last write of the one that has the save,
-- before it takes the save anyway. ProfileStore waits about 45.
const PATIENCE = 0.5

--[[
	Roblox's data store in memory, with as many servers as a spec or a test
	board needs. Nothing in it reaches Roblox. It keeps JSON text, so what
	comes back is never the table that went in.

	It treats a save as ProfileStore 1.0.3 does:
	- A server that claims a save gets it from the server that has it. That one
	  writes a last time and lets go. When it has crashed, or that write does
	  not come through, the save comes as it was last written.
	- A last write that fails is tried again until it is through.
	- A server that claims a save again before its own last write is through
	  gets the old save, and that last write is lost ("The quick rejoin" in
	  docs/specs/save-test.md).
]]
local Module = {}
Module.__index = Module

export type FakeCloud = typeof(setmetatable(
	{} :: {
		-- What is stored, as JSON text by key.
		Texts: { [string]: string? },
		-- The saves put away before a migration, by key and schema: "User_1/2".
		Originals: { [string]: string? },
		Owners: { [string]: Owner? },
		-- How many of the next calls fail. math.huge takes the cloud down.
		Failures: number,
	},
	Module
))

function Module.new(): FakeCloud
	return setmetatable({ Texts = {}, Originals = {}, Owners = {}, Failures = 0 }, Module)
end

-- Makes one call, and says whether the cloud answered.
local function isAnswered(self: FakeCloud): boolean
	if self.Failures > 0 then
		self.Failures -= 1
		return false
	end
	return true
end

function Module.AddServer(self: FakeCloud): FakeServer
	local hasCrashed = false
	local server: FakeServer

	local function claim(key: string, holder: Holder): (Session?, RawSave?)
		if not isAnswered(self) then
			return nil, nil
		end
		local owner = self.Owners[key]
		if owner and owner.Server ~= server and owner.GiveWay() then
			local start = os.clock()
			while self.Owners[key] == owner and os.clock() - start < PATIENCE do
				task.wait()
			end
		end

		local hasEnded = false
		local me: Owner

		-- Says whether the cloud answered. A session that lost the save writes
		-- nothing, and ProfileStore says nothing about it either.
		local function write(packed: RawSave?, isLast: boolean): boolean
			if not isAnswered(self) then
				return false
			end
			if self.Owners[key] == me then
				if packed then
					self.Texts[key] = HttpService:JSONEncode(packed)
				end
				if isLast then
					self.Owners[key] = nil
				end
			end
			return true
		end

		local function release()
			if hasEnded or hasCrashed then
				return
			end
			hasEnded = true
			local packed = holder.Pack()
			task.spawn(function()
				while not write(packed, true) do
					task.wait()
					if hasCrashed then
						return
					end
				end
				holder.Over()
			end)
		end

		me = {
			Server = server,
			GiveWay = function(): boolean
				if not hasEnded and not hasCrashed then
					release()
					holder.Lost()
				end
				return not hasCrashed
			end,
		}
		self.Owners[key] = me
		local session: Session = {
			Write = function()
				if not hasEnded and not hasCrashed then
					write(holder.Pack(), false)
				end
			end,
			Release = release,
		}
		local text = self.Texts[key]
		return session, if text then HttpService:JSONDecode(text) else {}
	end

	server = {
		Store = {
			Claim = claim,
			KeepOriginal = function(key: string, original: RawSave): boolean
				if not isAnswered(self) then
					return false
				end
				self.Originals[`{key}/{original.schema}`] = HttpService:JSONEncode(original)
				return true
			end,
		},
		Crash = function()
			hasCrashed = true
		end,
	}
	return server
end

return Module
