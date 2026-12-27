--!strict

const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const Ground = require("./_Ground")
const Logs = require("../../SystemPackage/Logs")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const Roads = require("../../SystemPackage/Roads")
const Shapes = require("../../SystemPackage/Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

const WOOD = rgb(94, 72, 52)
const SNOW = rgb(236, 242, 249)

const MODEL = "woodpile"
-- From the ground up, each row has one log less.
const LOWEST_ROW, ROWS = 8, 5
-- Rows of round logs lie closer above each other than the logs are wide.
const ROW_HEIGHT = 0.87
-- The two blocks that people bump into, one on the other. They end behind the cut ends,
-- and nowhere stick out of the rows.
const HEART, HEART_TOP = Vector3.new(5.4, 2.4, 1.8), Vector3.new(3.4, 1.6, 1.8)
const STAKE_HEIGHT, STAKE_WIDTH = 3.4, 0.35
const SIGN = Vector2.new(5, 1.5)

-- Studs from the middle of the road to the middle of the pile
const OFF = 29
-- The trodden snow between it and the road: along the road, and away from it
const ROOM = Vector2.new(34, 18)
const ROOM_OFF = 23
-- No snowbank lies in the way in, and no tree reaches over the pile.
const FREE_ALONG, FREE_OFF = 24, 46

--[[
	The woodpile at the edge of the forest, where the logs for Mirja's shop come from, with
	room beside the road for a van.
]]
local Module = {}

const SPOT = Roads.at(MapCatalog.Woodpile.Road, MapCatalog.Woodpile.Along)
const SIDE = MapCatalog.Woodpile.Side
-- Away from the road
const OUT = SIDE * Vector2.new(-SPOT.Way.Y, SPOT.Way.X)

-- A place so many studs from the middle of the road that looks at it
local function lookAtRoad(off: number): CFrame
	return CFrame.lookAlong(Ground.beside(SPOT, SIDE, off), -Vector3.new(OUT.X, 0, OUT.Y))
end

Ground.tread(lookAtRoad(ROOM_OFF), ROOM)

--[[
	Whether a place has to stay free for the pile and for a van beside it.
]]
function Module.covers(place: Vector2): boolean
	local offset = place - SPOT.Place
	local off = offset:Dot(OUT)
	return off > 0 and off < FREE_OFF and math.abs(offset:Dot(SPOT.Way)) < FREE_ALONG
end

-- Each log lies along the way to the road, so that its cut end looks at whoever comes.
local function buildLogs(pile: Model, place: CFrame)
	local build = Logs.newBuilder()
	for row = 0, ROWS - 1 do
		local count = LOWEST_ROW - row
		for number = 1, count do
			local across = (number - (count + 1) / 2) * Logs.Width
			local up = Logs.Width / 2 + row * ROW_HEIGHT * Logs.Width
			-- They don't lie quite even.
			local out = 0.12 * ((3 * number + 5 * row) % 4 - 1.5)
			local at = place * CFrame.new(across, up, out) * CFrame.Angles(0, math.pi / 2, 0)
			build(pile, at)
			if row == ROWS - 1 or number == 1 or number == count then
				-- Nothing lies above it, so there is snow on it.
				local snow = Shapes.bar(
					pile,
					"Snow",
					0.92 * Logs.Length,
					0.8 * Logs.Width,
					at * CFrame.new(0, 0.2 * Logs.Width, 0),
					SNOW,
					Material.Snow
				)
				snow.CanCollide = false
				snow.CanQuery = false
				snow.CastShadow = false
			end
		end
	end
end

function Module.build(parent: Instance)
	local pile = Instance.new("Model")
	pile.Name = "Woodpile"
	local place = lookAtRoad(OFF)
	local low = place * CFrame.new(0, HEART.Y / 2, 0)
	local high = place * CFrame.new(0, HEART.Y + HEART_TOP.Y / 2, 0)
	pile.PrimaryPart = Shapes.box(pile, "Heart", HEART, low, WOOD, Material.Wood)
	Shapes.box(pile, "HeartTop", HEART_TOP, high, WOOD, Material.Wood)
	buildLogs(pile, place)
	local toSide = LOWEST_ROW * Logs.Width / 2
	for _, side in { -1, 1 } do
		for _, back in { -1, 1 } do
			local across = side * (toSide + STAKE_WIDTH / 2)
			local foot = place * CFrame.new(across, 0, 0.3 * back * Logs.Length)
			Shapes.post(pile, "Stake", STAKE_HEIGHT, STAKE_WIDTH, foot, WOOD, Material.Wood)
		end
	end
	if FinishedBody.has(MODEL) then
		FinishedBody.cover(pile:GetChildren())
		FinishedBody.stand(MODEL, place, pile)
	end
	local aside = place * CFrame.new(toSide + 4, 0, 0)
	Shapes.sign(pile, "MIRJA'S LOGS", aside * CFrame.new(0, -2, 0), SIGN)
	pile.Parent = parent
end

return Module
