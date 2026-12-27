--!strict

const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

const Material = Enum.Material

const CRUST = Color3.fromRGB(112, 70, 40)
const PASTRY = Color3.fromRGB(214, 160, 88)
const DISH = Color3.fromRGB(190, 196, 204)
const BUN = Color3.fromRGB(196, 130, 66)
const SWIRL = Color3.fromRGB(110, 62, 30)
const MUG = Color3.fromRGB(236, 238, 240)
const COFFEE = Color3.fromRGB(58, 36, 24)

type Build = (parent: Instance, place: CFrame) -> BasePart

const PLAIN: { [string]: Build } = {
	rye_bread = function(parent: Instance, place: CFrame): BasePart
		local loaf = Vector3.new(1.5, 0.5, 0.8)
		Shapes.bar(
			parent,
			"Top",
			loaf.X,
			0.78,
			place * CFrame.new(0, 0.42, 0),
			CRUST,
			Material.Sand
		)
		local middle = place * CFrame.new(0, loaf.Y / 2, 0)
		return Shapes.box(parent, "Loaf", loaf, middle, CRUST, Material.Sand)
	end,
	meat_pie = function(parent: Instance, place: CFrame): BasePart
		Shapes.post(parent, "Dish", 0.25, 1.3, place, DISH, Material.Metal)
		return Shapes.post(
			parent,
			"Pastry",
			0.25,
			1.2,
			place * CFrame.new(0, 0.2, 0),
			PASTRY,
			Material.Sand
		)
	end,
	cinnamon_bun = function(parent: Instance, place: CFrame): BasePart
		Shapes.post(parent, "Swirl", 0.42, 0.5, place, SWIRL)
		return Shapes.post(parent, "Bun", 0.4, 0.95, place, BUN, Material.Sand)
	end,
	coffee_cup = function(parent: Instance, place: CFrame): BasePart
		Shapes.post(parent, "Coffee", 0.72, 0.42, place, COFFEE)
		return Shapes.post(parent, "Mug", 0.7, 0.55, place, MUG)
	end,
}

--[[
	What each food looks like on Mirja's shelf: the finished one, or one out of plain
	shapes as long as its file is not there. Each builds one that stands on place, and
	gives back the piece that carries the button.
]]
local Module = {} :: { [string]: Build }

for id, build in PLAIN do
	Module[id] = function(parent: Instance, place: CFrame): BasePart
		if FinishedBody.has(id) then
			return FinishedBody.stand(id, place, parent).PrimaryPart :: BasePart
		end
		return build(parent, place)
	end
end

return Module
