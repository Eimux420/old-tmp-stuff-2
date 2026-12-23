--!strict

const CollectionService = game:GetService("CollectionService")

const Ice =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Ice")
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTestMap = require("../SeasonTestMap")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

const WOOD = rgb(126, 100, 74)
const DARK_WOOD = rgb(82, 64, 48)
const STONE = rgb(142, 142, 140)
const RAMP_THICKNESS = 1.4

--[[
	What lies on the lake: its ice in winter, and all year the jetty and the
	boat ramp.
]]
local Module = {}

function Module.buildIce(parent: Instance): Folder
	local ice = Shapes.folder(parent, "LakeIce")
	local size = SeasonTestMap.IceSize
	local half = SeasonTestMap.Half
	for east = -half + size / 2, -size / 2, size do
		for south = -half + size / 2, half - size / 2, size do
			local place = Vector2.new(east, south)
			Ice.lay(ice, SeasonTestMap.toWorld(place, SeasonTestMap.Ice), size, place)
		end
	end
	CollectionService:AddTag(ice, SeasonSharedService.Tags.Winter.Things)
	return ice
end

local function buildJetty(parent: Instance)
	local jetty = SeasonTestMap.Jetty
	local size = jetty.To - jetty.From
	local middle = (jetty.From + jetty.To) / 2
	Shapes.box(
		parent,
		"Planks",
		Vector3.new(size.X, 0.5, size.Y),
		CFrame.new(SeasonTestMap.toWorld(middle, jetty.Top - 0.25)),
		WOOD,
		Material.WoodPlanks
	)
	for east = jetty.From.X + 2, jetty.To.X - 2, 18 do
		for _, south in { jetty.From.Y + 0.6, jetty.To.Y - 0.6 } do
			local foot = SeasonTestMap.toWorld(Vector2.new(east, south), -14)
			Shapes.post(parent, "Pile", 18.4, 1, CFrame.new(foot), DARK_WOOD, Material.Wood)
		end
	end
end

local function buildRamp(parent: Instance)
	local ramp = SeasonTestMap.Ramp
	local south = (ramp.From.Y + ramp.To.Y) / 2
	local width = ramp.To.Y - ramp.From.Y
	local ends = { ramp.From.X, ramp.Edge, ramp.To.X }
	for index = 1, 2 do
		local low, high = ends[index], ends[index + 1]
		local from =
			SeasonTestMap.toWorld(Vector2.new(low, south), SeasonTestMap.getRampHeight(low))
		local to =
			SeasonTestMap.toWorld(Vector2.new(high, south), SeasonTestMap.getRampHeight(high))
		local slab = Shapes.box(
			parent,
			"Ramp",
			Vector3.new(width, RAMP_THICKNESS, (to - from).Magnitude),
			CFrame.lookAt((from + to) / 2, to) * CFrame.new(0, -RAMP_THICKNESS / 2, 0),
			STONE,
			Material.Concrete
		)
		slab:SetAttribute("Surface", "DryAsphalt")
	end
end

function Module.build(parent: Instance)
	buildJetty(parent)
	buildRamp(parent)
end

return Module
