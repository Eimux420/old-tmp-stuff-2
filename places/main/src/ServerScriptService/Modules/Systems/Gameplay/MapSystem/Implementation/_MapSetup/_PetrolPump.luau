--!strict

const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const MapSharedService = require("../../SystemPackage/MapSharedService")
const Shapes = require("../../SystemPackage/Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

const RED = rgb(178, 46, 38)
const WHITE = rgb(238, 236, 228)
const DARK = rgb(34, 36, 40)
const IRON = rgb(60, 64, 70)
const CONCRETE = rgb(150, 152, 156)

const MODEL = "petrol_pump"
const DISPLAY = "Display"

-- It is low, so that wheels roll over its edge.
const ISLAND = Vector3.new(7, 0.6, 3.2)
const BODY = Vector3.new(2.6, 5.4, 1.6)
const FOOT = ISLAND.Y / 2
const PLATE = Vector3.new(2.1, 1.7, 0.12)
const PLATE_UP = 4.6
const HOSE_WIDTH = 0.22
-- From the top of the pump down along its side, and up again to the nozzle
const HOSE = {
	Vector3.new(1.3, 5.3, 0),
	Vector3.new(2, 4.7, 0),
	Vector3.new(2.3, 3, 0),
	Vector3.new(2.2, 1.6, 0),
	Vector3.new(1.9, 1.2, 0),
	Vector3.new(1.7, 1.7, 0),
	Vector3.new(1.6, 3, 0),
}
-- So high that a van drives under it
const SIGN_HEIGHT = 13.5
const SIGN = Vector2.new(8, 2.4)
const SIGN_ASIDE = -2.8

--[[
	A petrol pump in plain shapes, with a high sign that both ways of the street
	read. The system that sells the petrol writes on its part Display.
]]
local Module = {}

local function addHose(pump: Model, place: CFrame)
	for index = 2, #HOSE do
		local from, to = place * HOSE[index - 1], place * HOSE[index]
		Shapes.bar(
			pump,
			"Hose",
			(to - from).Magnitude + HOSE_WIDTH / 2,
			HOSE_WIDTH,
			CFrame.lookAt((from + to) / 2, to) * CFrame.Angles(0, math.pi / 2, 0),
			DARK
		)
	end
	local hook = Vector3.new(0.3, 0.9, 0.7)
	Shapes.box(pump, "Hook", hook, place * CFrame.new(BODY.X / 2 + 0.15, 3.5, 0), DARK)
	local nozzle = place * CFrame.new(BODY.X / 2 + 0.4, 3.6, 0)
	Shapes.box(pump, "Nozzle", Vector3.new(0.3, 1.1, 0.4), nozzle, IRON, Material.Metal)
end

local function addSign(pump: Model, place: CFrame)
	local foot = place * CFrame.new(SIGN_ASIDE, 0, 0)
	Shapes.post(pump, "SignPost", SIGN_HEIGHT, 0.5, foot, IRON, Material.Metal)
	for _, way in { -1, 1 } do
		local face = foot * CFrame.Angles(0, way * math.pi / 2, 0)
		Shapes.board(pump, "PETROL", face * CFrame.new(0, SIGN_HEIGHT - SIGN.Y / 2, -0.4), SIGN)
	end
end

--[[
	Builds one that stands on the ground at place and looks where it looks.
]]
function Module.build(parent: Instance, place: CFrame): Model
	local pump = Instance.new("Model")
	pump.Name = "PetrolPump"
	Shapes.box(pump, "Island", ISLAND, place, CONCRETE, Material.Concrete)
	local middle = CFrame.new(0, FOOT + BODY.Y / 2, 0)
	local body = Shapes.box(pump, "Body", BODY, place * middle, RED)
	-- On the ground, as the pivot of a finished model is
	body.PivotOffset = middle:Inverse()
	pump.PrimaryPart = body
	local belt = Vector3.new(BODY.X + 0.04, 0.5, BODY.Z + 0.04)
	Shapes.box(pump, "Belt", belt, place * CFrame.new(0, 2.7, 0), WHITE)
	local lid = Vector3.new(BODY.X + 0.2, 0.3, BODY.Z + 0.2)
	Shapes.box(pump, "Lid", lid, place * CFrame.new(0, FOOT + BODY.Y + lid.Y / 2, 0), WHITE)
	addHose(pump, place)
	if FinishedBody.has(MODEL) then
		FinishedBody.cover(pump:GetChildren())
		FinishedBody.stand(MODEL, place, pump)
	end
	Shapes.box(pump, DISPLAY, PLATE, place * CFrame.new(0, PLATE_UP, -(BODY.Z + PLATE.Z) / 2), DARK)
	addSign(pump, place)
	pump.Parent = parent
	pump:AddTag(MapSharedService.PetrolPumpTag)
	return pump
end

return Module
