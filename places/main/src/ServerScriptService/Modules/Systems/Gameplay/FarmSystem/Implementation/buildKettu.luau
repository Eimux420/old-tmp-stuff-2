--!strict

const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

--[[
	The farm's own Kettu, in plain blocks until the finished body comes.
]]
local Module = {}

-- The folder in it with what it stands on
Module.Blocks = "Blocks"

const ORANGE = rgb(214, 92, 32)
const INSIDE = rgb(150, 66, 26)
const RUBBER = rgb(28, 28, 30)
const RUST = rgb(108, 74, 58)
const STEEL = rgb(120, 122, 128)
const WOOD = rgb(126, 82, 48)
const DIAL = rgb(236, 236, 230)
const GLASS = rgb(186, 208, 216)

-- On its blocks the car stands so much higher than on its wheels.
const LIFT = 1.1
-- Where the middle of each wheel is, as on the finished models
-- (assets/models/upload/points.json)
const TRACK = 2.357
const AXLE = 4.286
const HUB = 1.036

-- A wheel's outer side is its +X, so those on the left are turned round.
const TURNED = CFrame.Angles(0, math.pi, 0)
const SLOTS: { [string]: CFrame? } = {
	wheel_fl = CFrame.new(-TRACK, HUB, -AXLE) * TURNED,
	wheel_fr = CFrame.new(TRACK, HUB, -AXLE),
	wheel_rl = CFrame.new(-TRACK, HUB, AXLE) * TURNED,
	wheel_rr = CFrame.new(TRACK, HUB, AXLE),
	corner_fl = CFrame.new(-TRACK, HUB, -AXLE) * TURNED,
	corner_fr = CFrame.new(TRACK, HUB, -AXLE),
}

type Add = (
	name: string,
	size: Vector3,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
) -> Part

local function buildBody(add: Add)
	add("Floor", Vector3.new(5, 0.2, 5.9), CFrame.new(0, 0.8, 0.3), INSIDE)
	-- Narrow between the wheels
	add("Frame", Vector3.new(3, 0.2, 13.8), CFrame.new(0, 0.79, 0), INSIDE)
	add("Boot", Vector3.new(5.2, 0.16, 3.4), CFrame.new(0, 2.88, 5.35), ORANGE)
	add("Tail", Vector3.new(5.2, 1.9, 0.2), CFrame.new(0, 1.85, 7), ORANGE)
	add("Face", Vector3.new(5.2, 1.2, 0.2), CFrame.new(0, 1.5, -7), ORANGE)
	add("Firewall", Vector3.new(5, 2, 0.2), CFrame.new(0, 1.8, -2.4), RUBBER)
	add("RearWall", Vector3.new(4, 2, 0.2), CFrame.new(0, 1.8, 3.6), RUBBER)
	add("Roof", Vector3.new(4.6, 0.18, 4.4), CFrame.new(0, 4.8, 0.7), ORANGE)
	for _, side in { -1, 1 } do
		local x = side * 2.62
		add("Wing", Vector3.new(0.42, 0.74, 4.5), CFrame.new(x, 2.48, -4.75), ORANGE)
		add("Wing", Vector3.new(0.42, 0.74, 4), CFrame.new(x, 2.48, 5.05), ORANGE)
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
		add("PillarFoot", Vector3.new(0.4, 2, 0.4), CFrame.new(x, 1.85, 3), ORANGE)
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

-- What a part looks like that is on the car but can't come off yet, by its
-- slot. The slots that aren't here hold parts that nobody can see on a car.
const FITTED: { [string]: (add: Add) -> () } = {
	axle = function(add: Add)
		local beam = add(
			"Axle",
			Vector3.new(3.6, 0.4, 0.4),
			CFrame.new(0, HUB, AXLE),
			RUBBER,
			Material.Metal
		)
		beam.Shape = Enum.PartType.Cylinder
	end,
	brakes_r = function(add: Add)
		for _, side in { -1, 1 } do
			local place = CFrame.new(side * (TRACK - 0.36), HUB, AXLE)
			local drum = add("Drum", Vector3.new(0.4, 1.1, 1.1), place, RUST, Material.Metal)
			drum.Shape = Enum.PartType.Cylinder
		end
	end,
	rack = function(add: Add)
		add(
			"Rack",
			Vector3.new(2.8, 0.2, 0.2),
			CFrame.new(0, 1.1, 0.6 - AXLE),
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

local function addSlots(root: BasePart)
	for slotId, place in SLOTS :: { [string]: CFrame } do
		local point = Instance.new("Attachment")
		point.Name = slotId
		point.CFrame = place
		point.Parent = root
	end
end

local function buildBlocks(model: Model, place: CFrame)
	local blocks = Shapes.folder(model, Module.Blocks)
	for _, x in { -1.7, 1.7 } do
		for _, z in { -2.3, 2.3 } do
			Shapes.box(
				blocks,
				"Block",
				Vector3.new(1.2, 1.79, 1.2),
				place * CFrame.new(x, 0.895, z),
				WOOD,
				Material.Wood
			)
		end
	end
end

--[[
	Where the car's PrimaryPart is: place is on the floor under its middle, with
	its nose to -Z.
]]
function Module.rootAt(place: CFrame, isOnBlocks: boolean): CFrame
	return if isOnBlocks then place * CFrame.new(0, LIFT, 0) else place
end

--[[
	The slots of this car where parts go on and come off.
]]
function Module.hasPlaceFor(slotId: string): boolean
	return if SLOTS[slotId] then true else false
end

--[[
	Builds the Kettu, on its blocks or on the floor. It shows the parts in the
	slots of builtIn. The others go on through PartSystem.

	Its PrimaryPart is anchored and holds all the rest, so the whole car goes where
	that part's CFrame is set.
]]
function Module.build(place: CFrame, builtIn: { string }, isOnBlocks: boolean): Model
	local model = Instance.new("Model")
	model.Name = "Kettu"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local at = Module.rootAt(place, isOnBlocks)
	local root = Shapes.box(model, "Root", Vector3.one, at, ORANGE)
	root.Transparency = 1
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	model.PrimaryPart = root
	addSlots(root)
	local function add(
		name: string,
		size: Vector3,
		on: CFrame,
		colour: Color3,
		material: Enum.Material?
	): Part
		local piece = Shapes.box(model, name, size, at * on, colour, material)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = piece
		weld.Parent = piece
		piece.Anchored = false
		return piece
	end
	buildBody(add)
	for _, slotId in builtIn do
		local build = FITTED[slotId]
		if build then
			build(add)
		end
	end
	if isOnBlocks then
		buildBlocks(model, place)
	end
	return model
end

return Module
