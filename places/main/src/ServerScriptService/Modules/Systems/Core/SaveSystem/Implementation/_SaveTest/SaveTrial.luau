--!strict

const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

const FakeCloud = require("../../SystemPackage/FakeCloud")
const SaveKeeper = require("../../SystemPackage/SaveKeeper")
const SaveTypes = require("../../SystemPackage/SaveTypes")
const SaveSchema = require("../SaveSchema")
const TestFarm = require("./TestFarm")

const KEY = "User_1"
const PART_COUNT = #TestFarm.Slots

--[[
	What happens behind the save test's board: a farm on a pretend server,
	which saves it in a pretend cloud. Loading lets that server crash, and a
	new one opens the save, so nothing can come back but what was stored.
]]
local Module = {}
Module.__index = Module

export type SaveTrial = typeof(setmetatable(
	{} :: {
		Random: Random,
		Cloud: FakeCloud.FakeCloud,
		Server: FakeCloud.FakeServer,
		Keeper: SaveKeeper.SaveKeeper,
		-- The save as the game would play with it.
		Live: SaveTypes.Save,
		-- The farm as it was when SAVE was last pressed.
		Saved: SaveTypes.FarmRecord?,
	},
	Module
))

local function newKeeper(server: FakeCloud.FakeServer): SaveKeeper.SaveKeeper
	return SaveKeeper.new({ Store = server.Store, Schema = SaveSchema })
end

-- Whether two values hold the same, field by field.
local function isSame(one: any, other: any): boolean
	if typeof(one) ~= "table" or typeof(other) ~= "table" then
		return one == other
	end
	for key, value in one do
		if not isSame(value, other[key]) then
			return false
		end
	end
	for key in other do
		if one[key] == nil then
			return false
		end
	end
	return true
end

function Module.new(random: Random): SaveTrial
	local cloud = FakeCloud.new()
	local server = cloud:AddServer()
	local keeper = newKeeper(server)
	local live = assert(keeper:Open(KEY))
	live.farms.main = TestFarm.build(random)
	return setmetatable({
		Random = random,
		Cloud = cloud,
		Server = server,
		Keeper = keeper,
		Live = live,
		Saved = nil :: SaveTypes.FarmRecord?,
	}, Module)
end

--[[
	Says whether part number 1 to 55 is as it was saved, or nil while nothing
	is saved.
]]
function Module.IsSame(self: SaveTrial, number: number): boolean?
	if self.Saved == nil then
		return nil
	end
	return isSame(self.Live.farms.main.parts[number], self.Saved.parts[number])
end

function Module.CountSame(self: SaveTrial): number
	local count = 0
	for number = 1, PART_COUNT do
		if self:IsSame(number) then
			count += 1
		end
	end
	return count
end

--[[
	Save, MixUp and Load are the board's buttons. Each does its work and gives
	the words for the board.
]]
function Module.Save(self: SaveTrial): string
	local problem = self.Keeper:Write(KEY)
	if problem then
		return `This farm was not saved: {problem}`
	end
	self.Saved = deepCopy(self.Live.farms.main)
	local kilobytes = #(self.Cloud.Texts[KEY] or "") / 1000
	return `Saved: {PART_COUNT} parts, {string.format("%.1f", kilobytes)} KB. Now press MIX UP.`
end

function Module.MixUp(self: SaveTrial): string
	TestFarm.mixUp(self.Live.farms.main, self.Random)
	if self.Saved == nil then
		return "Every part has changed. Press SAVE to keep the farm like this."
	end
	return `{self:CountSame()} of {PART_COUNT} parts are the same. Press LOAD to get them back.`
end

function Module.Load(self: SaveTrial): string
	if self.Saved == nil then
		return "Nothing is saved yet. Press SAVE first."
	end
	self.Server.Crash()
	self.Server = self.Cloud:AddServer()
	self.Keeper = newKeeper(self.Server)
	local live, refusal = self.Keeper:Open(KEY)
	if live == nil then
		return refusal or "It did not load."
	end
	self.Live = live
	return `{self:CountSame()} of {PART_COUNT} parts are the same again.`
end

return Module
