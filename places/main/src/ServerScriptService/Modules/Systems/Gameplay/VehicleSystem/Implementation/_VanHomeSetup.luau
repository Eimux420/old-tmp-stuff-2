--!strict

const Players = game:GetService("Players")

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const VanRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/VanRules")
const VehicleServerService = require("../SystemPackage/VehicleServerService")

--[[
	The post at every farm's gate that brings the farm's van home. It
	only has its button while the van is away. Later Bengt brings the van with his
	tow truck.
]]
local Module = {}

-- On the farm's frame, outside the gate and beside its post. Nearer to the lane the
-- van gets stuck on it.
const PLACE = Vector3.new(-14, 0, 133)
const POST_SIZE = Vector3.new(0.6, 5, 0.6)
const SIGN_SIZE = Vector2.new(2.6, 1.2)
const WOOD = Color3.fromRGB(92, 70, 52)
-- Studs from the post from which on the van is away. The whole yard is nearer.
const AWAY = 260
const LOOKS_HZ = 1
const FREE = "Bring the van home"
const ID = "van-home-"
const SEARCH = 60

type Post = { FarmId: string, Model: Model, Sign: Part, IsOn: boolean }

const posts: { [string]: Post? } = {}

local function findGround(place: Vector3): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }
	local hit =
		workspace:Raycast(place + SEARCH * Vector3.yAxis, -2 * SEARCH * Vector3.yAxis, params)
	return if hit then hit.Position else place
end

local function addPost(farmId: string)
	local farm = FarmServerService:GetFarm(farmId)
	if farm == nil or posts[farmId] then
		return
	end
	local ground = findGround(farm.Frame:PointToWorldSpace(PLACE))
	-- The sign looks at whoever comes in through the gate.
	local foot = farm.Frame.Rotation + ground
	local model = Instance.new("Model")
	model.Name = "VanPost"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	Shapes.box(
		model,
		"Post",
		POST_SIZE,
		foot * CFrame.new(0, POST_SIZE.Y / 2, 0),
		WOOD,
		Enum.Material.Wood
	)
	local front = foot * CFrame.new(0, 4.2, 0.4) * CFrame.Angles(0, math.pi, 0)
	local sign = Shapes.board(model, "VAN", front, SIGN_SIZE)
	model.Parent = workspace
	posts[farmId] = { FarmId = farmId, Model = model, Sign = sign, IsOn = false }
end

local function removePost(farmId: string)
	local post = posts[farmId]
	if post then
		posts[farmId] = nil
		UseServerService:Remove(ID .. farmId)
		post.Model:Destroy()
	end
end

local function findVan(farmId: string): Model?
	local farm = FarmServerService:GetFarm(farmId)
	return if farm then VehicleServerService:Find(farm.VanId) else nil
end

-- Why the van can't come home for this player, or nil when it can.
local function whyNot(farmId: string, asker: Player): string?
	local farm, van = FarmServerService:GetFarm(farmId), findVan(farmId)
	if farm == nil or van == nil then
		return nil
	end
	local others: { Vector3 } = {}
	for _, player in Players:GetPlayers() do
		local theirs = FarmServerService:GetFarmOf(player)
		if player ~= asker and player.Character and theirs and theirs.Id == farmId then
			table.insert(others, player.Character:GetPivot().Position)
		end
	end
	local isNeeded = VanRules.isNeeded(van:GetPivot().Position, farm.Frame.Position, others)
	return if isNeeded then "A friend needs the van out there" else nil
end

local function lookAt(post: Post)
	local van = findVan(post.FarmId)
	local isAway = van ~= nil and (van:GetPivot().Position - post.Sign.Position).Magnitude > AWAY
	local id = ID .. post.FarmId
	if isAway and not post.IsOn then
		UseServerService:Add({
			Id = id,
			At = post.Sign,
			Text = FREE,
			FarmId = post.FarmId,
			OnUse = function(player: Player)
				local reason = whyNot(post.FarmId, player)
				if reason then
					HudServerService:Refuse(player, reason)
				elseif not FarmServerService:BringVanHome(post.FarmId) then
					HudServerService:Refuse(player, "Somebody sits in the van")
				end
			end,
		})
	elseif not isAway and post.IsOn then
		UseServerService:Remove(id)
	end
	post.IsOn = isAway
end

function Module:Init()
	FarmServerService.Ready:Connect(addPost)
	FarmServerService.Gone:Connect(removePost)
end

function Module:Start()
	SchedulerSharedService:Every("VanPosts", LOOKS_HZ, function()
		for _, post in posts :: { [string]: Post } do
			lookAt(post)
		end
	end)
end

return Module
