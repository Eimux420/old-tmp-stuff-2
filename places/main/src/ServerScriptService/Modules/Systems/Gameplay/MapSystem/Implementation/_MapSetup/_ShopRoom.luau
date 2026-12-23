--!strict

const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const Shapes = require("../../SystemPackage/Shapes")

const BULB = Color3.fromRGB(255, 214, 150)
const GLOW_BULB = "GlowBulb"

type Thing = {
	Model: string,
	-- From the middle of the shop, on the ground. The door is at the front.
	At: Vector3,
	Turn: number?, -- in degrees
	-- Whether players bump into it. The plain room has nothing in its place.
	IsSolid: boolean?,
	-- The plain blocks of the shop that it takes the place of
	Hides: { string }?,
}

-- The model maker's list, from shop_points.json. His weather board stays out until
-- the game has weather to write on it.
const THINGS: { Thing } = {
	{ Model = "shop_sign", At = Vector3.zero, Hides = { "Sign" } },
	{ Model = "counter", At = Vector3.new(0, 0.6, 6), Hides = { "CounterBlock" } },
	{ Model = "price_board", At = Vector3.new(0, 12, 18.95) },
	{ Model = "shop_lamp", At = Vector3.new(15, 14.6, 0), Hides = { "Cord", "Lamp" } },
	{ Model = "shop_lamp", At = Vector3.new(-15, 14.6, 0) },
	{ Model = "shop_mat", At = Vector3.new(0, 0.6, -16.8) },
	{ Model = "till_desk", At = Vector3.new(10.1, 0.6, 6.3), IsSolid = true },
	{ Model = "mirja", At = Vector3.new(9.6, 0.6, 8.6), Turn = 12, IsSolid = true },
	{ Model = "shelf_food", At = Vector3.new(8.8, 0.6, 18.2), IsSolid = true },
	{ Model = "shelf_car", At = Vector3.new(0, 0.6, 18.2), IsSolid = true },
	{ Model = "shelf_food_2", At = Vector3.new(-8.8, 0.6, 18.2), IsSolid = true },
	{ Model = "shelf_low", At = Vector3.new(15.5, 0.6, -4), Turn = 90, IsSolid = true },
	{ Model = "shelf_low", At = Vector3.new(-15.5, 0.6, -4), Turn = -90, IsSolid = true },
	{ Model = "cafe_table", At = Vector3.new(-22, 0.6, 9), IsSolid = true },
	{ Model = "jackets", At = Vector3.new(26, 0.6, 2), Turn = 90, IsSolid = true },
	{ Model = "window_sledge", At = Vector3.new(18.6, 0.6, -18.2), IsSolid = true },
	{ Model = "window_weather", At = Vector3.new(-18.6, 0.6, -18.2), IsSolid = true },
}

--[[
	What stands in Mirja's finished shop, and Mirja. The house itself is a Look of
	Houses, and what she sells comes from the shop's own system.
]]
local Module = {}

-- One simple block, because a finished model itself bumps into nobody.
local function block(shop: Model, model: Model)
	local middle, size = model:GetBoundingBox()
	local box = Shapes.box(shop, "ThingBlock", size, middle, BULB)
	box.Transparency = 1
	box.CastShadow = false
end

local function hide(shop: Model, names: { string })
	for _, piece in shop:GetChildren() do
		if table.find(names, piece.Name) then
			FinishedBody.cover({ piece })
		end
	end
end

--[[
	Furnishes the shop whose middle is on the ground at place, with every thing whose
	file is there. The plain lamps still give the light.
]]
function Module.furnish(shop: Model, place: CFrame)
	for _, thing in THINGS do
		if not FinishedBody.has(thing.Model) then
			continue
		end
		if thing.Hides then
			hide(shop, thing.Hides)
		end
		local at = place * CFrame.new(thing.At) * CFrame.Angles(0, math.rad(thing.Turn or 0), 0)
		local model = FinishedBody.stand(thing.Model, at, shop)
		if thing.IsSolid then
			block(shop, model)
		end
		local bulb = model:FindFirstChild(GLOW_BULB)
		if bulb and bulb:IsA("BasePart") then
			bulb.Material = Enum.Material.Neon
			bulb.Color = BULB
		end
	end
end

return Module
