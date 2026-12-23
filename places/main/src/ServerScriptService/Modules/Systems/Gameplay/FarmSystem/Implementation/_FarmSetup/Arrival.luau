--!strict

const Players = game:GetService("Players")

const FarmLayout = require("../FarmLayout")
const FirstLook = require("../FirstLook")

--[[
	Where players come into the world: at a farm's gate. The map writes its land
	while the server starts, so nobody gets a body before there is ground.
]]
local Module = {}

const SPAWN_SIZE = Vector3.new(6, 1, 6)
-- How far above and below the height of the plot the ground can be
const SEARCH = 60
const LOOK_AGAIN = 0.25
-- After that players come anyway. Without ground something else is broken.
const LONGEST_WAIT = 60
-- Half the width and half the length of the van, with room for a body beside it
const VAN_ROOM = Vector2.new(5, 10)
-- Studs from the hip to the middle of a body, and a bit of air under its feet
const BODY_ROOM = 1.5
-- Places of the farm that have to have ground, as seen from its middle
const CORNERS = {
	FarmLayout.Spawn.Position,
	Vector3.new(-60, 0, 80),
	Vector3.new(60, 0, 80),
	Vector3.new(-60, 0, -80),
	Vector3.new(60, 0, -80),
	Vector3.zero,
}

local function findGround(place: Vector3): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }
	local hit =
		workspace:Raycast(place + Vector3.yAxis * SEARCH, -2 * SEARCH * Vector3.yAxis, params)
	return if hit then hit.Position else nil
end

--[[
	Waits until the land of a farm is there.
]]
function Module.waitForGroundAsync(frame: CFrame)
	local latest = os.clock() + LONGEST_WAIT
	for _, corner in CORNERS do
		while not findGround(frame:PointToWorldSpace(corner)) do
			if os.clock() > latest then
				warn("[Farm] There is no ground at the farm")
				return
			end
			task.wait(LOOK_AGAIN)
		end
	end
end

--[[
	The place on the ground at a farm, turned as in FarmLayout.
]]
function Module.standOnGround(frame: CFrame, place: CFrame): CFrame
	local wanted = frame * place
	local ground = findGround(wanted.Position)
	return if ground then wanted + (ground.Y - wanted.Y) * Vector3.yAxis else wanted
end

--[[
	Sends everybody who stands where the farm's van comes to the place where
	players start. The van would come down around them and jump into the air.
]]
function Module.clearVanPlace(frame: CFrame)
	local place = Module.standOnGround(frame, FarmLayout.Van)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not (character and humanoid) or humanoid.SeatPart then
			continue
		end
		local offset = place:PointToObjectSpace(character:GetPivot().Position)
		if math.abs(offset.X) < VAN_ROOM.X and math.abs(offset.Z) < VAN_ROOM.Y then
			local start = Module.standOnGround(frame, FarmLayout.Spawn)
			character:PivotTo(start + (humanoid.HipHeight + BODY_ROOM) * Vector3.yAxis)
		end
	end
end

--[[
	Lets every player start at the gate of the farm that stands on this frame,
	once there is ground. Call it before the first player comes.
]]
function Module.startPlayersAt(parent: Instance, frame: CFrame)
	Players.CharacterAutoLoads = false
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "FarmGate"
	spawn.Size = SPAWN_SIZE
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.CanTouch = false
	spawn.CanQuery = false
	spawn.Transparency = 1
	spawn.Duration = 0
	spawn.CFrame = frame * FarmLayout.Spawn
	spawn.Parent = parent

	local function useGate(player: Player)
		player.RespawnLocation = spawn
		player:SetAttribute(FirstLook.Attribute, spawn.CFrame.LookVector)
	end
	Players.PlayerAdded:Connect(useGate)
	for _, player in Players:GetPlayers() do
		useGate(player)
	end

	task.spawn(function()
		Module.waitForGroundAsync(frame)
		spawn.CFrame = Module.standOnGround(frame, FarmLayout.Spawn)
		Players.CharacterAutoLoads = true
		for _, player in Players:GetPlayers() do
			if player.Character == nil then
				useGate(player)
				task.spawn(player.LoadCharacterAsync, player)
			end
		end
	end)
end

return Module
