--!strict

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

const Board = require("@self/_Board")
const SaveTrial = require("@self/SaveTrial")
const TestFarm = require("@self/TestFarm")

--[[
	The Phase 0 save test (docs/specs/save-test.md): a board with SAVE, MIX UP
	and LOAD that shows whether a farm with all 55 parts comes back the same.
	Everybody on the server shares it. It saves in memory only, never in
	Roblox's data stores.
]]
local Module = {}

-- To the right of the van, facing the spawn.
const PLACE = CFrame.lookAt(Vector3.new(47.5, 0, -55.5), Vector3.zero)
-- The tiles change a few at a time, so that a change can be seen.
const TILES_AT_ONCE = 5

const PLACE_WORDS: { [string]: string } = {
	car = "On the car",
	stand = "On the stand",
	bp = "In a backpack",
	lost = "Lost",
	world = "In the yard",
}

-- "12 Carburettor", without what file 01 adds after a comma or in brackets.
local function tileName(number: number, slot: Parts.Slot): string
	local partType = Parts.Types[slot.Factory :: string] :: Parts.PartType
	local short = string.match(partType.Name, "^(.-)%s*[,(]") or partType.Name
	return `{number} {short}`
end

local function stateOf(part: Types.PartRecord): string
	local kind, detail = string.match(part.at, "^(%a+):?c?(%d*)")
	local where = if kind == "box" then `In box {detail}` else PLACE_WORDS[kind :: string]
	return `{where}, {part.c}%`
end

function Module:Start()
	local area = Instance.new("Folder")
	area.Name = "SaveTest"
	local names = {}
	for number, slot in TestFarm.Slots do
		names[number] = tileName(number, slot)
	end
	local board = Board.new(area, PLACE, names)
	local trial = SaveTrial.new(Random.new())
	local isBusy = false

	local function showTiles(isSlow: boolean)
		for number, part in trial.Live.farms.main.parts do
			local isSame = trial:IsSame(number)
			local look: Board.Look = if isSame == nil
				then "Plain"
				elseif isSame then "Same"
				else "Different"
			board:ShowTile(number, stateOf(part), look)
			if isSlow and number % TILES_AT_ONCE == 0 then
				task.wait()
			end
		end
	end

	-- One press at a time: loading waits for the pretend store.
	local function onPressed(name: Board.ButtonName, work: () -> string)
		board:OnPressed(name, function()
			if isBusy then
				return
			end
			isBusy = true
			local words = work()
			showTiles(true)
			board:Say(words)
			if name == "Load" and trial:CountSame() == #names then
				board:PlayDone()
			end
			isBusy = false
		end)
	end

	onPressed("Save", function()
		return trial:Save()
	end)
	onPressed("MixUp", function()
		return trial:MixUp()
	end)
	onPressed("Load", function()
		return trial:Load()
	end)
	showTiles(false)
	board:Say("A farm with all 55 parts of the car. Press SAVE.")
	area.Parent = workspace
end

return Module
