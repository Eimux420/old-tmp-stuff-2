--!strict

const MoneyDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/MoneyDrawer"
)
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

--[[
	A made-up history of four schemas for the save system's specs, with one
	save of each. The game itself has only its first schema. Every step makes
	another kind of change, and all four saves are the same farm, so each of
	them has to end up as Module.Expected.
]]
local Module = {}

-- What the shop took back for the part type that schema 4 no longer has.
const DICE_PRICE = 40

local function renameCarburettor(save: SaveTypes.RawSave)
	for _, part in save.farm.parts do
		if part.t == "carb_old" then
			part.t = "carb_single"
		end
	end
end

local function makeRoomForSecondFarm(save: SaveTypes.RawSave)
	save.farms = { main = save.farm }
	save.farm = nil
	save.farms.main.ids = { made = 3 }
	save.player = { money = { cash = save.money } }
	save.money = nil
end

local function payBackDice(save: SaveTypes.RawSave)
	local kept = {}
	for _, part in save.farms.main.parts do
		if part.t == "dice" then
			save.player.money.cash += DICE_PRICE
		else
			table.insert(kept, part)
		end
	end
	save.farms.main.parts = kept
end

Module.Schema = {
	Current = 4,
	Steps = {
		renameCarburettor,
		makeRoomForSecondFarm,
		payBackDice,
	},
	Drawers = { MoneyDrawer, table.unpack(SaveSchema.Drawers) },
} :: SaveTypes.Schema

-- As a store has them.
Module.Texts = {
	[[{ "schema": 1, "money": 300, "farm": {
		"parts": [
			{ "u": "k2z", "t": "carb_old", "at": "car:v1:carb", "b": "8840", "c": 45.67, "q": 0 },
			{ "u": "k30", "t": "dice", "at": "box:c4", "c": 100 },
			{ "u": "k31", "t": "oilpan", "at": "lost", "c": 90, "x": { "oil": 3.2 } }
		],
		"vehicles": [{ "v": "v1", "k": "kettu", "x": { "odo": 48211.5 } }]
	} }]],
	[[{ "schema": 2, "money": 300, "farm": {
		"parts": [
			{ "u": "k2z", "t": "carb_single", "at": "car:v1:carb", "b": "8840", "c": 45.67, "q": 0 },
			{ "u": "k30", "t": "dice", "at": "box:c4", "c": 100 },
			{ "u": "k31", "t": "oilpan", "at": "lost", "c": 90, "x": { "oil": 3.2 } }
		],
		"vehicles": [{ "v": "v1", "k": "kettu", "x": { "odo": 48211.5 } }]
	} }]],
	[[{ "schema": 3, "player": { "money": { "cash": 300 } }, "farms": { "main": {
		"ids": { "made": 3 },
		"parts": [
			{ "u": "k2z", "t": "carb_single", "at": "car:v1:carb", "b": "8840", "c": 45.67, "q": 0 },
			{ "u": "k30", "t": "dice", "at": "box:c4", "c": 100 },
			{ "u": "k31", "t": "oilpan", "at": "lost", "c": 90, "x": { "oil": 3.2 } }
		],
		"vehicles": [{ "v": "v1", "k": "kettu", "x": { "odo": 48211.5 } }]
	} } }]],
	[[{ "schema": 4, "player": { "money": { "cash": 340 } }, "farms": { "main": {
		"ids": { "made": 3 },
		"parts": [
			{ "u": "k2z", "t": "carb_single", "at": "car:v1:carb", "b": "8840", "c": 45.67, "q": 0 },
			{ "u": "k31", "t": "oilpan", "at": "lost", "c": 90, "x": { "oil": 3.2 } }
		],
		"vehicles": [{ "v": "v1", "k": "kettu", "x": { "odo": 48211.5 } }]
	} } }]],
}

Module.Expected = {
	schema = 4,
	player = { money = { cash = 340 } },
	farms = {
		main = {
			ids = { made = 3 },
			parts = {
				{ u = "k2z", t = "carb_single", at = "car:v1:carb", b = "8840", c = 45.67, q = 0 },
				{ u = "k31", t = "oilpan", at = "lost", c = 90, x = { oil = 3.2 } },
			},
			vehicles = { { v = "v1", k = "kettu", x = { odo = 48211.5 } } },
		},
	},
} :: SaveTypes.Save

return Module
