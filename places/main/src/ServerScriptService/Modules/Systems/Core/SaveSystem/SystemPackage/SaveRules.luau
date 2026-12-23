--!strict

const HttpService = game:GetService("HttpService")

const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

const SaveTypes = require("./SaveTypes")

type Drawer = SaveTypes.Drawer<any>
type Save = SaveTypes.Save

-- File 04, section 9.5: a save stays under 1 MB. A real one has 30 to 110 KB,
-- so one this big holds a mistake.
const MOST_CHARACTERS = 1_000_000

--[[
	The rules every save follows (file 04, sections 6 and 9.5): what stops it
	from being saved, how it is made small, and what is put right when it
	loads. What may lie in a drawer is up to its system.
]]
local Module = {}

type Record = {
	-- For the log, such as "main farm".
	Name: string,
	Kind: "Player" | "Farm",
	Contents: { [string]: any },
}

-- The records in a save, always in the same order.
local function recordsOf(save: Save): { Record }
	local records: { Record } = {}
	local function add(name: string, kind: "Player" | "Farm", contents: any)
		if typeof(contents) == "table" then
			table.insert(records, { Name = name, Kind = kind, Contents = contents })
		end
	end
	add("player", "Player", save.player)
	add("main farm", "Farm", save.farms.main)
	add("hardcore farm", "Farm", save.farms.hardcore)
	return records
end

-- Goes through every drawer of every record in the save.
local function eachDrawer(
	save: Save,
	drawers: { Drawer },
	visit: (record: Record, drawer: Drawer) -> ()
)
	for _, record in recordsOf(save) do
		for _, drawer in drawers do
			if drawer.Record == record.Kind then
				visit(record, drawer)
			end
		end
	end
end

--[[
	The first drawer that every save needs and that no system brought to this
	server, or nil. A save that is written without it would never open again.
]]
function Module.missingDrawer(schema: SaveTypes.Schema): string?
	local isThere: { [string]: boolean? } = {}
	for _, drawer in schema.Drawers do
		isThere[`{drawer.Record}.{drawer.Name}`] = true
	end
	local mustHave: { string } = schema.MustHave or {}
	for _, name in mustHave do
		if not isThere[name] then
			return name
		end
	end
	return nil
end

-- NaN fails the comparison.
local function isFinite(value: unknown): boolean
	return typeof(value) == "number" and math.abs(value) < math.huge
end

--[[
	Names the first value that Roblox can't store, or gives nil. For one of
	them it refuses every write of the whole save, and doesn't say where it is.
	A drawer no system here knows is fine as long as it can be stored.
]]
local function unstorable(value: unknown, name: string): string?
	local kind = typeof(value)
	if kind == "boolean" or isFinite(value) then
		return nil
	elseif kind == "string" then
		return if utf8.len(value :: string) then nil else `{name} is no readable text`
	elseif kind ~= "table" then
		return `{name} is {if kind == "number" then value else `a {kind}`}`
	end
	local items = value :: { [any]: unknown }
	local keyKind = if #items > 0 then "number" else "string"
	local count = 0
	for key, item in items do
		count += 1
		if typeof(key) ~= keyKind then
			return `{name} is a list and a dictionary in one`
		end
		local problem = unstorable(item, `{name}.{key}`)
		if problem then
			return problem
		end
	end
	-- JSON would leave out everything after the hole.
	if keyKind == "number" and count ~= #items then
		return `{name} is a list with a hole`
	end
	return nil
end

local function blankRecord(kind: "Player" | "Farm", drawers: { Drawer }): any
	local record: { [string]: any } = {}
	for _, drawer in drawers do
		if drawer.Record == kind then
			record[drawer.Name] = drawer.Blank()
		end
	end
	return record
end

--[[
	The save of a new player. A new table every time.
]]
function Module.blank(schema: SaveTypes.Schema): Save
	return {
		schema = schema.Current,
		player = blankRecord("Player", schema.Drawers),
		farms = { main = blankRecord("Farm", schema.Drawers) },
	}
end

--[[
	Says what is wrong with a save, or nil when it may be stored. It stops at
	the first mistake.
]]
function Module.problem(save: Save, drawers: { Drawer }): string?
	local schema = save.schema
	if typeof(schema) ~= "number" or schema % 1 ~= 0 or schema < 1 then
		return `its schema is {schema}`
	elseif typeof(save.player) ~= "table" then
		return "it has no player"
	elseif typeof(save.farms) ~= "table" or typeof(save.farms.main) ~= "table" then
		return "it has no main farm"
	end
	local first: string? = nil
	eachDrawer(save, drawers, function(record: Record, drawer: Drawer)
		if first then
			return
		end
		local contents = record.Contents[drawer.Name]
		local problem = if contents == nil
			then `it has no {drawer.Name}`
			else drawer.Problem(contents)
		if problem then
			first = `{record.Name}: {problem}`
		end
	end)
	return first
end

--[[
	Makes the copy of a save that a store gets, or says why this save must not
	be stored.
]]
function Module.pack(save: Save, drawers: { Drawer }): (Save?, string?)
	local problem = Module.problem(save, drawers)
	if problem then
		return nil, problem
	end
	local packed = deepCopy(save)
	eachDrawer(packed, drawers, function(record: Record, drawer: Drawer)
		if drawer.Shorten then
			record.Contents[drawer.Name] = drawer.Shorten(record.Contents[drawer.Name])
		end
	end)
	local mistake = unstorable(packed, "save")
	if mistake then
		return nil, mistake
	end
	local characters = #HttpService:JSONEncode(packed)
	if characters > MOST_CHARACTERS then
		return nil, `it has {characters} characters, more than {MOST_CHARACTERS}`
	end
	return packed, nil
end

--[[
	Puts right what may be wrong in a save that was just loaded (file 04,
	section 6), and gives a line for the log about each thing it changed. A
	system that is newer than the save gets a blank drawer.
]]
function Module.mend(save: Save, drawers: { Drawer }): { string }
	local notes: { string } = {}
	eachDrawer(save, drawers, function(record: Record, drawer: Drawer)
		local contents = record.Contents[drawer.Name]
		if contents == nil then
			if not drawer.IsAlwaysThere then
				record.Contents[drawer.Name] = drawer.Blank()
				table.insert(
					notes,
					`{record.Name} is older than {drawer.Name}, so it has a new one`
				)
			end
		elseif drawer.Mend then
			local mended, lines = drawer.Mend(contents)
			record.Contents[drawer.Name] = mended
			table.move(lines, 1, #lines, #notes + 1, notes)
		end
	end)
	return notes
end

return Module
