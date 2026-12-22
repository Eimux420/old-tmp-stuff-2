--!strict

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

local function lookOf(ground: GroundCatalog.Ground, season: Season): GroundCatalog.Look
	return GroundCatalog.getLook(ground, season, SeasonSharedService:GetMud(ground.Id))
end

local function fillSlot(slot: number, ground: GroundCatalog.Ground, look: GroundCatalog.Look)
	local material: Enum.Material? = workspace.Terrain:GetMaterialSlot(slot)
	-- Another material can crash every device that draws terrain, also when
	-- nothing is painted with the slot.
	assert(
		not material or material == ground.Material,
		`Terrain slot {slot} has another material than {ground.Id} needs. Clear it in Studio.`
	)
	workspace.Terrain:SetMaterialSlot(slot, ground.Material, look.Variant or "", look.Colour)
end

--[[
	Gives every ground its look of the season. For the server only: its slots
	travel to every device, also to those that join later, and overwrite what a
	device has changed by itself.
]]
function Module.restyle(season: Season)
	for _, ground in GroundCatalog.List do
		fillSlot(ground.Slot, ground, lookOf(ground, season))
	end
end

--[[
	Lets every device load the ground's patterns of the season that comes next,
	for the server only. A pattern that no slot holds takes a second or more to
	show, and ContentProvider:PreloadAsync can't load variants.
]]
function Module.loadNext(season: Season)
	for _, ground in GroundCatalog.List do
		local look = GroundCatalog.getLook(ground, season, 0)
		fillSlot(GroundCatalog.getNextSlot(ground), ground, look)
	end
end

-- Whether every ground looks like the season here.
function Module.isStyled(season: Season): boolean
	for _, ground in GroundCatalog.List do
		local material: Enum.Material?, variant: string?, colour: Color3? =
			workspace.Terrain:GetMaterialSlot(ground.Slot)
		local look = lookOf(ground, season)
		-- A slot stores its colour in whole steps of 1/255.
		local isRight = material == ground.Material
			and (variant or "") == (look.Variant or "")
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
