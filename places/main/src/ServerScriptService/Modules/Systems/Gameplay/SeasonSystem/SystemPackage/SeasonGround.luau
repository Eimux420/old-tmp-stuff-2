--!strict

const MaterialService = game:GetService("MaterialService")

const GroundCatalog = require("./GroundCatalog")
const SeasonSharedService = require("./SeasonSharedService")

type Season = SeasonSharedService.Season

const VOXEL = 4
-- Terrain stands half a voxel above its last full voxel, so the voxel that the
-- ground is made of lies this many studs under what a ray hits.
const UNDER = Vector3.new(0, 3, 0)

--[[
	The terrain's slots, one for each kind of ground: gives them the look of a
	season, and reads which ground a wheel stands on.
]]
local Module = {}

-- The name of the variant that a look needs. A slot without one is drawn with
-- the pattern of its material.
local function getVariantName(ground: GroundCatalog.Ground, look: GroundCatalog.Look): string
	return if look.IsPlain then `Plain{ground.Material.Name}` else ""
end

-- A variant that names no picture is drawn in one colour.
local function addPlainVariants()
	for _, ground in GroundCatalog.List do
		local name = `Plain{ground.Material.Name}`
		if not MaterialService:FindFirstChild(name) then
			local variant = Instance.new("MaterialVariant")
			variant.Name = name
			variant.BaseMaterial = ground.Material
			variant.Parent = MaterialService
		end
	end
end

local function lookOf(ground: GroundCatalog.Ground, season: Season): GroundCatalog.Look
	return GroundCatalog.getLook(ground, season, SeasonSharedService:GetMud(ground.Id))
end

-- Whether blades of grass stand on the ground.
local function hasBlades(season: Season): boolean
	return season == "Summer"
end

--[[
	Gives every ground its look of the season. For the server only: its slots
	travel to every device, also to those that join later, and overwrite what a
	device has changed by itself.
]]
function Module.restyle(season: Season)
	addPlainVariants()
	workspace.Terrain.Decoration = hasBlades(season)
	for _, ground in GroundCatalog.List do
		local look = lookOf(ground, season)
		local variant = getVariantName(ground, look)
		workspace.Terrain:SetMaterialSlot(ground.Slot, ground.Material, variant, look.Colour)
	end
end

-- Whether every ground looks like the season here.
function Module.isStyled(season: Season): boolean
	if workspace.Terrain.Decoration ~= hasBlades(season) then
		return false
	end
	for _, ground in GroundCatalog.List do
		local material: Enum.Material?, variant: string?, colour: Color3? =
			workspace.Terrain:GetMaterialSlot(ground.Slot)
		local look = lookOf(ground, season)
		-- A slot stores its colour in whole steps of 1/255.
		local isRight = material == ground.Material
			and (variant or "") == getVariantName(ground, look)
			and colour ~= nil
			and colour:ToHex() == look.Colour:ToHex()
		if not isRight then
			return false
		end
	end
	return true
end

-- The ground that a ray hit, or nil for anything but our own ground.
function Module.getGround(result: RaycastResult): GroundCatalog.Ground?
	local terrain = workspace.Terrain
	if result.Instance ~= terrain then
		return nil
	end
	local corner = ((result.Position - UNDER) / VOXEL):Floor() * VOXEL
	local voxel = Region3.new(corner, corner + Vector3.one * VOXEL)
	local read = terrain:ReadVoxelChannels(voxel, VOXEL, { "SolidMaterialIndex" })
	return GroundCatalog.getBySlot(read.SolidMaterialIndex[1][1][1])
end

--[[
	What wheels feel on the ground that their ray hit, by its name in
	GripCatalog, or nil for anything but our own ground.
]]
function Module.getSurface(result: RaycastResult): string?
	local ground = Module.getGround(result)
	return if ground then lookOf(ground, SeasonSharedService:GetSeason()).Surface else nil
end

return Module
