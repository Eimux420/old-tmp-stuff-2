--!strict

const DirtServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/DirtSystem/SystemPackage/DirtServerService"
)

const SprayServerService = require("../SystemPackage/SprayServerService")

const SprayTypes = require("../SystemPackage/SprayTypes")

local Module = {}

local function onSprayed(hit: SprayTypes.SprayHit, deltaTime: number)
	DirtServerService:ApplySpray(hit.Part, {
		Origin = hit.Origin,
		Center = hit.Center,
		Radius = hit.Radius,
		Strength = hit.Strength,
		EdgeStrength = hit.EdgeStrength,
	}, deltaTime)
end

function Module:Init()
	SprayServerService:OnSprayed(onSprayed)
end

return Module
