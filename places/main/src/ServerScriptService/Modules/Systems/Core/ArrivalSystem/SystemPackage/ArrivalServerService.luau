--!strict

const Players = game:GetService("Players")

const ArrivalRules = require("./ArrivalRules")
const ArrivalSigns = require("./ArrivalSigns")

type Place = ArrivalRules.Place

-- Where a body stands, and the seat it sits down in, if there is one
export type Spot = { At: CFrame, Seat: Seat? }

export type World = {
	-- What is true for a player right now. hadBody is what this service knows.
	ReadFacts: (player: Player, hadBody: boolean) -> ArrivalRules.Facts,
	-- Where one of the places is, or nil once it is gone. No two players here have the
	-- same number, so that nobody stands inside somebody else.
	FindSpot: (player: Player, place: Place, number: number) -> Spot?,
	-- Seats a body in a car
	SitDown: (seat: Seat, humanoid: Humanoid) -> (),
}

-- Seconds between two looks whether a farm is ready
const LOOK_AGAIN = 0.25
-- The longest that a device gets to load the land around a player
const STREAM_SECONDS = 10
-- Seconds that a player sees that they died
const DEAD_SECONDS = 3
const START_SIZE = Vector3.new(4, 1, 4)
const LONGEST_WAIT = 10

type Visit = {
	-- Goes up with every arrival, so that an older one that still waits stops
	Turn: number,
	-- Whether Roblox makes a body right now. A second one at the same time could come
	-- last and take the place of the first.
	IsLoading: boolean,
	HadBody: boolean,
	-- The body they arrived with
	Body: Model?,
	-- Roblox puts a new body on this part.
	Start: SpawnLocation,
}

--[[
	The one place that gives a player a body and decides where it appears: when
	they join, when they die, and when their farm comes back.
]]
local Module = {}

local world: World? = nil
local folder: Folder? = nil
const visits: { [Player]: Visit? } = {}
const numbers: { [Player]: number } = {}

local function getWorld(): World
	assert(world, "ArrivalServerService:Use comes before the first player")
	return world
end

local function newStart(): SpawnLocation
	local start = Instance.new("SpawnLocation")
	start.Name = "Start"
	start.Size = START_SIZE
	start.Anchored = true
	start.CanCollide = false
	start.CanTouch = false
	start.CanQuery = false
	start.Transparency = 1
	start.Duration = 0
	-- Only for the player whose RespawnLocation it is
	start.Enabled = false
	start.Parent = folder
	return start
end

-- Where a player belongs right now, or nothing while they have to wait.
local function findSpot(player: Player, visit: Visit): (Spot?, Place)
	local now = getWorld()
	local place: Place = ArrivalRules.choose(now.ReadFacts(player, visit.HadBody))
	if place == "Wait" then
		return nil, place
	end
	return now.FindSpot(player, place, numbers[player]), place
end

local arriveAsync: (player: Player, visit: Visit) -> ()

-- Whoever dies or falls out of the world comes again. The parts of a body that
-- falls out go one by one, and its Humanoid does not always die of that.
local function watchBody(player: Player, visit: Visit, body: Model, humanoid: Humanoid)
	visit.Body = body
	local turn = visit.Turn
	local function onGone()
		if visits[player] ~= visit or visit.Turn ~= turn or visit.Body ~= body then
			return
		end
		visit.Body = nil
		task.wait(DEAD_SECONDS)
		-- Not when their farm went away meanwhile, which made them arrive anew
		if visits[player] == visit and visit.Turn == turn then
			arriveAsync(player, visit)
		end
	end
	humanoid.Died:Once(onGone)
	local root = body:FindFirstChild("HumanoidRootPart")
	if root then
		root.AncestryChanged:Connect(function()
			if not root:IsDescendantOf(workspace) then
				onGone()
			end
		end)
	end
end

-- Puts a new body where it belongs. Answers whether that place was still there, and
-- the body alive: it can die by Reset while it still loads.
local function put(player: Player, visit: Visit, body: Model, humanoid: Humanoid): boolean
	local root = body:FindFirstChild("HumanoidRootPart")
	if humanoid.Health <= 0 or root == nil or not root:IsDescendantOf(workspace) then
		return false
	end
	local spot, place = findSpot(player, visit)
	if spot == nil then
		return false
	end
	body:PivotTo(spot.At)
	if spot.Seat then
		getWorld().SitDown(spot.Seat, humanoid)
	end
	player:SetAttribute(ArrivalSigns.Look, spot.At.LookVector)
	player:SetAttribute(ArrivalSigns.Place, place)
	visit.HadBody = true
	watchBody(player, visit, body, humanoid)
	return true
end

function arriveAsync(player: Player, visit: Visit)
	visit.Turn += 1
	visit.Body = nil
	local turn = visit.Turn
	local function isOver(): boolean
		return visits[player] ~= visit or visit.Turn ~= turn
	end
	player:SetAttribute(ArrivalSigns.Place, nil)
	while not isOver() do
		local spot = findSpot(player, visit)
		if spot == nil or visit.IsLoading then
			task.wait(LOOK_AGAIN)
			continue
		end
		visit.Start.CFrame = spot.At
		-- Both fail for a player who leaves meanwhile.
		pcall(player.RequestStreamAroundAsync, player, spot.At.Position, STREAM_SECONDS)
		if isOver() then
			return
		elseif visit.IsLoading then
			continue
		end
		visit.IsLoading = true
		pcall(player.LoadCharacterAsync, player)
		visit.IsLoading = false
		local body = player.Character
		local humanoid = if body then body:WaitForChild("Humanoid", LONGEST_WAIT) else nil
		if isOver() then
			return
		end
		-- The place is chosen again, because somebody may have taken the seat.
		if
			body
			and humanoid
			and humanoid:IsA("Humanoid")
			and put(player, visit, body, humanoid)
		then
			return
		end
		task.wait(LOOK_AGAIN)
	end
end

local function onPlayerAdded(player: Player)
	if visits[player] then
		return
	end
	numbers[player] = ArrivalRules.pickNumber(numbers, player)
	local visit: Visit = {
		Turn = 0,
		IsLoading = false,
		HadBody = false,
		Body = nil,
		Start = newStart(),
	}
	visits[player] = visit
	player.RespawnLocation = visit.Start
	arriveAsync(player, visit)
end

local function onPlayerRemoving(player: Player)
	local visit = visits[player]
	visits[player] = nil
	numbers[player] = nil
	if visit then
		visit.Start:Destroy()
	end
end

--[[
	The game supplies its places, before the first player comes.
]]
function Module:Use(newWorld: World)
	world = newWorld
end

--[[
	Lets a player arrive once more, as if they had just joined: their farm goes
	away under their feet.
]]
function Module:StartAgain(player: Player)
	local visit = visits[player]
	if visit then
		visit.HadBody = false
		task.spawn(arriveAsync, player, visit)
	end
end

function Module:Start()
	local starts = Instance.new("Folder")
	starts.Name = "Starts"
	starts.Parent = workspace
	folder = starts
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return Module
