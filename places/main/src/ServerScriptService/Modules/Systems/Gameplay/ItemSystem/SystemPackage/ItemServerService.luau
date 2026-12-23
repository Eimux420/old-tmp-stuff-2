--!strict

const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const PartsDrawer =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/PartsDrawer")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

type Record = Types.PartRecord

export type NewThing = {
	-- A part type id from Data/Parts, such as "battery_std"
	Type: string,
	-- Where its middle goes in the world, or a place from Shared/Places, such
	-- as Places.onCar(kettuId, "wheel_fl").
	At: CFrame | string,
	-- 100 without a word
	Condition: number?,
	Quality: number?,
	-- For one that is fitted: a digit from 0 to 8 for each bolt. Loose without
	-- a word.
	Bolts: string?,
	-- Extra values from Data/PartValues
	Values: { [string]: number }?,
}

-- A farm's yard, where it is on this server. What lies in it moves along when
-- the farm loads on another plot.
export type Yard = {
	Middle: CFrame,
	-- Studs along the X and the Z of Middle
	Size: Vector2,
}

type Thing = {
	-- The part system changes it while the thing is in the world.
	Record: Record,
	-- False for one that nobody can see now, such as in a box, or a part of a
	-- car that isn't there. Its record waits.
	HasBody: boolean,
}

type Farm = {
	Yard: Yard?,
	Things: { Thing },
}

--[[
	Every thing of every farm that a player can carry: it puts things into the
	world and takes them out again. A thing belongs to the farm in its id.

	The farm's drawer "parts" gets the whole list whenever the farm is saved,
	and FarmClosed takes the things away, so callers need neither.

	For now it stands on the part system, which still does the carrying. The
	piece hands-cargo moves that here, and these four calls stay the same.
]]
local Module = {}

-- How far under a thing its ground can be, and how far above its middle the
-- search begins. In studs.
const GROUND_BELOW = 6
const GROUND_ABOVE = 0.5

-- The game supplies it, so this package knows no part's looks.
local buildModel: ((partType: string) -> Model)? = nil

local farms: { [string]: Farm? } = {}

local function farmOf(farmId: string): Farm
	local current = farms[farmId]
	if current then
		return current
	end
	local new: Farm = { Yard = nil, Things = {} }
	farms[farmId] = new
	return new
end

local function toNumbers(position: Vector3): { number }
	return { position.X, position.Y, position.Z }
end

-- The at and the p of a thing that lies here.
local function describe(farm: Farm, position: Vector3): (string, { number })
	local yard = farm.Yard
	if yard then
		local inside = yard.Middle:PointToObjectSpace(position)
		if math.abs(inside.X) <= yard.Size.X / 2 and math.abs(inside.Z) <= yard.Size.Y / 2 then
			return "world", toNumbers(inside)
		end
	end
	return "ground", toNumbers(position)
end

-- Where a record says that a thing lies, or nil when that can't be told.
local function readPosition(farm: Farm, record: Record): Vector3?
	local numbers = record.p
	if numbers == nil or not Places.needsPosition(record.at) then
		return nil
	end
	local position = Vector3.new(numbers[1], numbers[2], numbers[3])
	if record.at == "ground" then
		return position
	end
	return if farm.Yard then farm.Yard.Middle:PointToWorldSpace(position) else nil
end

local function lowestOf(model: Model): number
	local lowest = math.huge
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			local place, half = piece.CFrame, piece.Size / 2
			local reach = math.abs(place.RightVector.Y) * half.X
				+ math.abs(place.UpVector.Y) * half.Y
				+ math.abs(place.LookVector.Y) * half.Z
			lowest = math.min(lowest, place.Y - reach)
		end
	end
	return lowest
end

-- A record has no room for how a thing was turned, so it comes back lying the
-- way its kind does, and as high as it needs to be for that.
local function layDown(model: Model, position: Vector3)
	local lies = model:GetAttribute("Lies")
	local turn = if typeof(lies) == "CFrame" then lies.Rotation else CFrame.identity
	model:PivotTo(CFrame.new(position) * turn)
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	local hit = workspace:Raycast(
		position + Vector3.yAxis * GROUND_ABOVE,
		-Vector3.yAxis * (GROUND_ABOVE + GROUND_BELOW),
		params
	)
	local missing = if hit then hit.Position.Y - lowestOf(model) else 0
	if missing > 0 then
		model:PivotTo(model:GetPivot() + Vector3.yAxis * missing)
	end
end

local function newModel(partType: string): Model
	assert(buildModel, "ItemServerService:SetModels comes before the first thing")
	return buildModel(partType)
end

local function addBody(record: Record, model: Model)
	-- The part system knows one word for everything that lies around.
	if Places.needsPosition(record.at) then
		record.at = "world"
		record.p = nil
	end
	PartServerService:AddPart(record, model)
end

-- Puts the thing of a record into the world, and answers whether it could.
local function show(farm: Farm, record: Record): boolean
	local place = Places.read(record.at)
	if place and place.Kind == "car" then
		if not PartServerService:HasRoomAt(record.at) then
			return false
		end
		addBody(record, newModel(record.t))
		return true
	end
	local position = readPosition(farm, record)
	if position == nil then
		return false
	end
	local model = newModel(record.t)
	layDown(model, position)
	addBody(record, model)
	return true
end

-- The record of a thing as a save can keep it, in a copy.
local function toSaved(farm: Farm, thing: Thing): Record
	local record = deepCopy(thing.Record)
	local place = Places.read(record.at)
	if not thing.HasBody or (place and place.Kind == "car") then
		return record
	end
	-- What is in somebody's hands counts as lying where they stand.
	local spot = PartServerService:FindPart(record.u)
	if spot then
		record.at, record.p = describe(farm, spot.Position)
		record.b = nil
	end
	return record
end

local function listOf(farmId: string): { Record }
	local list: { Record } = {}
	local farm = farms[farmId]
	if farm then
		for _, thing in farm.Things do
			table.insert(list, toSaved(farm, thing))
		end
	end
	return list
end

local function idsOf(farm: Farm): { [string]: boolean? }
	local ids: { [string]: boolean? } = {}
	for _, thing in farm.Things do
		ids[thing.Record.u] = true
	end
	return ids
end

-- Records in the drawer that PutBack hasn't seen yet stay in it.
local function writeDrawer(farmId: string)
	local drawer: { Record }? = SaveServerService:FarmDrawer(farmId, PartsDrawer)
	local farm = farms[farmId]
	if drawer == nil or farm == nil then
		return
	end
	local ids = idsOf(farm)
	local list = listOf(farmId)
	for _, record in drawer do
		if not ids[record.u] then
			table.insert(list, record)
		end
	end
	table.clear(drawer)
	table.move(list, 1, #list, 1, drawer)
end

--[[
	Sets who makes the model of a part type. It has the points that
	PartServerService:AddPart asks for, and its attribute Lies may say how it is
	turned when it lies on the ground.
]]
function Module:SetModels(build: (partType: string) -> Model)
	buildModel = build
end

--[[
	Puts a new thing of a farm into the world, and answers with its id. The farm
	has to be open.

		ItemServerService:Add(farmId, { Type = "battery_std", At = counter.WorldCFrame })
]]
function Module:Add(farmId: string, thing: NewThing): string
	local farm = farmOf(farmId)
	local record: Record = {
		u = SaveServerService:NewId(farmId),
		t = thing.Type,
		at = "world",
		b = thing.Bolts,
		c = thing.Condition or 100,
		q = thing.Quality,
		x = thing.Values,
	}
	local at = thing.At
	if typeof(at) == "string" then
		assert(
			Places.canBeSaved(at) and not Places.needsPosition(at),
			`a new thing can't be at "{at}"`
		)
		record.at = at
		table.insert(farm.Things, { Record = record, HasBody = show(farm, record) })
	else
		local model = newModel(thing.Type)
		model:PivotTo(at)
		addBody(record, model)
		table.insert(farm.Things, { Record = record, HasBody = true })
	end
	return record.u
end

--[[
	Where every thing of a farm is now, as the records of its save. They are
	copies, so changing one changes nothing.

		for _, record in ItemServerService:List(farmId) do
			print(record.t, record.at, record.p)
		end
]]
function Module:List(farmId: string): { Record }
	return listOf(farmId)
end

--[[
	Puts everything into the world that the farm's drawer "parts" holds, and
	answers how many things the farm has then. Its cars come first, or their
	parts have nowhere to go. Things that are there already stay as they are.

	yard says where the farm's yard is now. Without it nothing can go back there.

		ItemServerService:PutBack(farmId, { Middle = middle, Size = plot.Yard })
]]
function Module:PutBack(farmId: string, yard: Yard?): number
	local drawer: { Record }? = SaveServerService:FarmDrawer(farmId, PartsDrawer)
	assert(drawer, `the farm {farmId} is not open`)
	local farm = farmOf(farmId)
	farm.Yard = yard or farm.Yard
	for _, thing in farm.Things do
		if not thing.HasBody then
			thing.HasBody = show(farm, thing.Record)
		end
	end
	local ids = idsOf(farm)
	for _, saved in drawer do
		if not ids[saved.u] then
			local record = deepCopy(saved)
			table.insert(farm.Things, { Record = record, HasBody = show(farm, record) })
		end
	end
	return #farm.Things
end

--[[
	Takes everything of a farm out of the world, also out of hands and off its
	cars. While the farm is open its drawer gets the list first, so PutBack
	brings it all again. When the farm closes, this happens by itself.

		ItemServerService:TakeAway(farmId)
]]
function Module:TakeAway(farmId: string)
	local farm = farms[farmId]
	if farm == nil then
		return
	end
	writeDrawer(farmId)
	farms[farmId] = nil
	for _, thing in farm.Things do
		if thing.HasBody then
			PartServerService:RemovePart(thing.Record.u)
		end
	end
end

function Module:Init()
	SaveServerService.FarmSaving:Connect(writeDrawer)
	SaveServerService.FarmClosed:Connect(function(farmId: string)
		self:TakeAway(farmId)
	end)
end

return Module
