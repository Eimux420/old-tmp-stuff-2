--!strict

const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

const ORANGE = rgb(214, 92, 32)
const INSIDE = rgb(150, 66, 26)
const RUBBER = rgb(28, 28, 30)
const RUST = rgb(108, 74, 58)
const STEEL = rgb(120, 122, 128)
const WOOD = rgb(126, 82, 48)
const DIAL = rgb(236, 236, 230)
const GLASS = rgb(186, 208, 216)

-- The car stands so much higher than on its wheels.
const LIFT = 1.1
-- Where its corners are, as on the Kettu that drives
const TRACK = 2.35
const FRONT_AXLE = -4.35
const REAR_AXLE = 4.3

type Add = (
	name: string,
	size: Vector3,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
) -> Part

local function buildBody(add: Add)
	add("Floor", Vector3.new(5, 0.2, 12.6), CFrame.new(0, 0.8, 0), INSIDE)
	add("Boot", Vector3.new(5.2, 0.16, 3.4), CFrame.new(0, 2.88, 5.35), ORANGE)
	add("Tail", Vector3.new(5.2, 1.9, 0.2), CFrame.new(0, 1.85, 7), ORANGE)
	add("Face", Vector3.new(5.2, 1.2, 0.2), CFrame.new(0, 1.5, -7), ORANGE)
	add("Firewall", Vector3.new(5, 2, 0.2), CFrame.new(0, 1.8, -2.4), RUBBER)
	add("RearWall", Vector3.new(5, 2, 0.2), CFrame.new(0, 1.8, 3.6), RUBBER)
	add("Roof", Vector3.new(4.6, 0.18, 4.4), CFrame.new(0, 4.8, 0.7), ORANGE)
	for _, side in { -1, 1 } do
		local x = side * 2.62
		add("Wing", Vector3.new(0.42, 1, 4.5), CFrame.new(x, 2.35, -4.75), ORANGE)
		add("Wing", Vector3.new(0.42, 1, 4), CFrame.new(x, 2.35, 5.05), ORANGE)
		add("NoseSide", Vector3.new(0.42, 1.1, 1.2), CFrame.new(x, 1.4, -6.45), ORANGE)
		add("TailSide", Vector3.new(0.42, 1.1, 1.2), CFrame.new(x, 1.4, 6.45), ORANGE)
		add("Sill", Vector3.new(0.42, 0.4, 5.9), CFrame.new(x, 0.9, 0.3), ORANGE)
		for _, post in { { -2.35, -1.35 }, { 1.1, 1 }, { 3.75, 2.75 } } do
			local from = Vector3.new(side * 2.5, 2.8, post[1])
			local to = Vector3.new(side * 2.15, 4.75, post[2])
			add(
				"Pillar",
				Vector3.new(0.22, 0.22, (to - from).Magnitude),
				CFrame.lookAt((from + to) / 2, to),
				ORANGE
			)
		end
		add("PillarFoot", Vector3.new(0.4, 2, 0.5), CFrame.new(x, 1.85, 3.2), ORANGE)
		for _, z in { -3, 2.6 } do
			add(
				"Trestle",
				Vector3.new(1.2, 1.75, 1.2),
				CFrame.new(side * 1.7, -0.2, z),
				WOOD,
				Material.Wood
			)
		end
	end
	local rear = add(
		"RearWindow",
		Vector3.new(4.5, 2.05, 0.06),
		CFrame.new(0, 3.8, 3.25) * CFrame.Angles(math.rad(28.8), 0, 0),
		GLASS,
		Material.Glass
	)
	rear.Transparency = 0.6
end

local function buildCorner(add: Add, side: number, z: number, isBroken: boolean)
	local turn = CFrame.Angles(0, 0, math.pi / 2)
	local hub = add(
		"Hub",
		Vector3.new(0.5, 0.7, 0.7),
		CFrame.new(side * TRACK, 1, z),
		STEEL,
		Material.Metal
	)
	hub.Shape = Enum.PartType.Cylinder
	local disc = add(
		"Disc",
		Vector3.new(0.12, 1.3, 1.3),
		CFrame.new(side * (TRACK - 0.1), 1, z),
		STEEL,
		Material.Metal
	)
	disc.Shape = Enum.PartType.Cylinder
	local strut = add(
		"Strut",
		Vector3.new(1.4, 0.3, 0.3),
		CFrame.new(side * (TRACK - 0.5), 1.9, z) * turn,
		if isBroken then RUST else RUBBER,
		Material.Metal
	)
	strut.Shape = Enum.PartType.Cylinder
end

-- What each slot looks like once something is fitted there. The slots that
-- aren't here hold parts that nobody can see on a car.
const FITTED: { [string]: (add: Add) -> () } = {
	corner_fl = function(add: Add)
		buildCorner(add, -1, FRONT_AXLE, false)
	end,
	corner_fr = function(add: Add)
		buildCorner(add, 1, FRONT_AXLE, true)
	end,
	axle = function(add: Add)
		local beam = add(
			"Axle",
			Vector3.new(4.4, 0.4, 0.4),
			CFrame.new(0, 1, REAR_AXLE),
			RUBBER,
			Material.Metal
		)
		beam.Shape = Enum.PartType.Cylinder
	end,
	brakes_r = function(add: Add)
		for _, side in { -1, 1 } do
			local place = CFrame.new(side * TRACK, 1, REAR_AXLE)
			local drum = add("Drum", Vector3.new(0.4, 1.1, 1.1), place, RUST, Material.Metal)
			drum.Shape = Enum.PartType.Cylinder
		end
	end,
	rack = function(add: Add)
		add(
			"Rack",
			Vector3.new(4, 0.2, 0.2),
			CFrame.new(0, 1.1, FRONT_AXLE + 0.6),
			STEEL,
			Material.Metal
		)
		local column = CFrame.new(-1.15, 2.4, -1.6) * CFrame.Angles(math.rad(-22), 0, 0)
		add("Column", Vector3.new(0.2, 0.2, 1), column, RUBBER)
	end,
	heater = function(add: Add)
		add("Heater", Vector3.new(1.4, 0.7, 0.5), CFrame.new(0.3, 1.9, -2.05), RUBBER)
	end,
	dash = function(add: Add)
		add("Dashboard", Vector3.new(4.7, 0.55, 0.7), CFrame.new(0, 2.68, -2), RUBBER)
		add("DashWood", Vector3.new(4.4, 0.2, 0.06), CFrame.new(0, 2.62, -1.63), WOOD)
		for index = -1, 1 do
			local place = CFrame.new(-1.15 + index * 0.5, 2.78, -1.62)
				* CFrame.Angles(0, math.pi / 2, 0)
			add("Gauge", Vector3.new(0.06, 0.42, 0.42), place, DIAL).Shape = Enum.PartType.Cylinder
		end
	end,
	door_l = function(add: Add)
		add("Door", Vector3.new(0.4, 1.9, 3.4), CFrame.new(-2.64, 1.95, -0.62), ORANGE)
		add(
			"Handle",
			Vector3.new(0.1, 0.12, 0.6),
			CFrame.new(-2.88, 2.5, 0.6),
			STEEL,
			Material.Metal
		)
	end,
	windscreen = function(add: Add)
		local place = CFrame.new(0, 3.8, -1.85) * CFrame.Angles(math.rad(-28.8), 0, 0)
		local glass = add("Windscreen", Vector3.new(4.5, 2.05, 0.06), place, GLASS, Material.Glass)
		glass.Transparency = 0.5
		-- The icicle hit it here, and five cracks run from there.
		for index = 0, 4 do
			local crack = place
				* CFrame.new(0.7, 0.3, 0)
				* CFrame.Angles(0, 0, index * 1.3)
				* CFrame.new(0, 0.45, 0)
			add("Crack", Vector3.new(0.03, 0.9, 0.09), crack, DIAL)
		end
	end,
}

--[[
	Builds the Kettu as it stands on its four blocks in the barn, with its zero
	point on the floor under its middle and its nose to -Z. It shows the parts in
	the slots of fitted, and nothing of the others.

	It only stands there. The Kettu that can be worked on comes with
	kettu-on-blocks, and this goes.
]]
local function buildKettuShell(
	parent: Instance,
	place: CFrame,
	fitted: { [string]: boolean }
): Model
	local model = Instance.new("Model")
	model.Name = "KettuShell"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local function add(
		name: string,
		size: Vector3,
		at: CFrame,
		colour: Color3,
		material: Enum.Material?
	): Part
		return Shapes.box(model, name, size, place * CFrame.new(0, LIFT, 0) * at, colour, material)
	end
	buildBody(add)
	for slot in fitted do
		local build = FITTED[slot]
		if build then
			build(add)
		end
	end
	model.WorldPivot = place
	model.Parent = parent
	return model
end

return buildKettuShell
