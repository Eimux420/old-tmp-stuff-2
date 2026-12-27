--!strict

const EngineServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/EngineServerService"
)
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
const VehicleServerService = require("../SystemPackage/VehicleServerService")
const isVanNeeded = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/isVanNeeded"
)

--[[
	The post at every farm's gate that brings the farm's van home while it is away.
	Its petrol is free, because an empty van at home could never get to the pump.
	Later Bengt brings the van with his tow truck.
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
const SEARCH = 60
-- Litres: enough for the way to the shop and back
const LITRES = 5
const NEWS_SECONDS = 5

type Offer = {
	-- What its button's id begins with, before the farm's id
	Id: string,
	Text: string,
	OnUse: (farmId: string, player: Player) -> (),
}

type Post = { FarmId: string, Model: Model, Sign: Part, Offer: Offer? }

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
	posts[farmId] = { FarmId = farmId, Model = model, Sign = sign, Offer = nil }
end

local function removePost(farmId: string)
	local post = posts[farmId]
	if post then
		posts[farmId] = nil
		if post.Offer then
			UseServerService:Remove(post.Offer.Id .. farmId)
		end
		post.Model:Destroy()
	end
end

local function findVan(farmId: string): Model?
	local farm = FarmServerService:GetFarm(farmId)
	return if farm then VehicleServerService:Find(farm.VanId) else nil
end

local function findEngine(farmId: string): EngineServerService.Engine?
	local van = findVan(farmId)
	return if van then EngineServerService:Find(van) else nil
end

-- Answers whether the van had less.
local function givePetrol(farmId: string): boolean
	local engine = findEngine(farmId)
	if engine == nil or engine.Fuel >= LITRES then
		return false
	end
	EngineServerService:SetFuel(engine, LITRES)
	return true
end

const HOME: Offer = {
	Id = "van-home-",
	Text = "Bring the van home",
	OnUse = function(farmId: string, player: Player)
		if isVanNeeded(farmId, player) then
			HudServerService:Refuse(player, "A friend needs the van out there")
		elseif FarmServerService:BringVanHome(farmId) then
			givePetrol(farmId)
		else
			HudServerService:Refuse(player, "Somebody sits in the van")
		end
	end,
}
const PETROL: Offer = {
	Id = "van-petrol-",
	Text = `Get {LITRES} L of petrol`,
	OnUse = function(farmId: string, player: Player)
		if givePetrol(farmId) then
			local words = `The van has {LITRES} litres of petrol now`
			HudServerService:Warn(player, "van-petrol", "News", words, NEWS_SECONDS)
		end
	end,
}

local function getOffer(post: Post): Offer?
	local van = findVan(post.FarmId)
	if van == nil then
		return nil
	elseif (van:GetPivot().Position - post.Sign.Position).Magnitude > AWAY then
		return HOME
	end
	local engine = EngineServerService:Find(van)
	return if engine and engine.Fuel <= 0 then PETROL else nil
end

local function lookAt(post: Post)
	local offer = getOffer(post)
	if offer == post.Offer then
		return
	end
	if post.Offer then
		UseServerService:Remove(post.Offer.Id .. post.FarmId)
	end
	post.Offer = offer
	if offer then
		UseServerService:Add({
			Id = offer.Id .. post.FarmId,
			At = post.Sign,
			Text = offer.Text,
			FarmId = post.FarmId,
			OnUse = function(player: Player)
				offer.OnUse(post.FarmId, player)
			end,
		})
	end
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
