--!strict

const PartSharedService = require("../SystemPackage/PartSharedService")
const SurvivalSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalSharedService"
)

--[[
	The Kettu's own places for the part system: what is worked on together, the
	words for slots that take the same part, from where to look at those whose
	bolts face up, what Halvor says about each kind of part, and how much the
	cold slows a player's hands.
]]
local Module = {}

const AREAS = {
	{ "wheel_fl", "corner_fl" },
	{ "wheel_fr", "corner_fr" },
}

const SIDES: { [string]: string? } = {
	corner_fl = "left",
	corner_fr = "right",
	wheel_fl = "front left",
	wheel_fr = "front right",
	wheel_rl = "rear left",
	wheel_rr = "rear right",
}

const VIEWS: { [string]: Vector3? } = {
	-- Through the left door, under the seat
	seat_d = Vector3.new(-1, 0.21, 0.1),
	-- Over the nose, steep enough that it hides nothing of the battery
	battery = Vector3.new(0.15, 1.9, -1),
	-- From the front of the engine. The bolts of the first three look down, so
	-- the camera goes as low as it can. It looks at the pistons past the cover
	-- of the camshaft, and at the pan so that its drain plug shows.
	pistons = Vector3.new(0.4, -0.32, -1),
	oilpump = Vector3.new(0.2, -0.3, -1),
	oilpan = Vector3.new(0.12, -0.3, -1),
	cam = Vector3.new(-0.3, 0.15, -1),
	head = Vector3.new(0.3, 1.2, -1),
}

const ADVICE: { [string]: PartSharedService.Advice? } = {
	wheel_steel = { Where = "On a corner of the orange car. All four are the same." },
	corner_front = { Where = "Behind a front wheel of the orange car, left or right." },
	battery_std = { Where = "At the very front of the orange car, on the right." },
	seat_front = { Where = "In the orange car, on the left. Open the door." },
	pistons_1300 = { Where = "In the engine on the stand, in the four holes." },
	cam_stock = { Where = "On the front of the engine, on the stand." },
	oilpump = { Where = "Under the engine on the stand.", First = "The pistons" },
	oilpan = {
		Where = "Under the engine on the stand. It closes the bottom.",
		First = "The oil pump",
	},
	headgasket = {
		Where = "Flat on top of the engine on the stand.",
		First = "The pistons and the camshaft",
	},
	head_1300 = {
		Where = "On top of the engine, over the gasket.",
		First = "The head gasket",
	},
}

-- File 01, section 5.3
const COLD_HANDS: PartSharedService.Slowness = {
	Attribute = SurvivalSharedService.StageAttribute,
	Factors = { Shivering = 1.3, Frostnip = 1.6 },
}

function Module:Init()
	PartSharedService:SetSlowness(COLD_HANDS)
	PartSharedService:SetAdvice(ADVICE)
	PartSharedService:SetAreas(AREAS)
	PartSharedService:SetSides(SIDES)
	PartSharedService:SetViews(VIEWS)
end

return Module
