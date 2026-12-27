--!strict

const TweenService = game:GetService("TweenService")

const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const KettuPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/KettuPlaces"
)
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

--[[
	The farm's own Kettu. It is out of plain blocks, and the finished body and parts
	go over them as soon as their files are there. The blocks still collide then.
]]
local Module = {}

-- The folder in it with what it stands on
Module.Blocks = "Blocks"
-- The left door in it, which turns
Module.Door = "Door"

const ORANGE = rgb(214, 92, 32)
const INSIDE = rgb(150, 66, 26)
const RUBBER = rgb(28, 28, 30)
const RUST = rgb(108, 74, 58)
const STEEL = rgb(120, 122, 128)
const WOOD = rgb(126, 82, 48)
const DIAL = rgb(206, 204, 194)
const NEEDLE = rgb(150, 34, 26)
const GLASS = rgb(186, 208, 216)

-- On its blocks the car stands so much higher than on its wheels.
const LIFT = 1.1
-- Of one finished piece of wood
const WOOD_HEIGHT = 0.616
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
	seat_d = CFrame.new(-1.38, 0.8, 0.3),
	battery = CFrame.new(1.75, 1.95, -5.8),
}

-- The left door turns on its front edge, away from the car.
const DOOR = CFrame.new(-2.64, 1.95, -0.62)
const HINGE = CFrame.new(-2.64, 1.95, -2.32)
const OPEN = CFrame.Angles(0, math.rad(-85), 0)
-- The finished door has its hinge further back, and opens less far.
const FINISHED_HINGE = CFrame.new(-2.8, 2, -1.97)
const FINISHED_OPEN = CFrame.Angles(0, math.rad(-65), 0)
const SWING = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
-- The weld in the door that holds it to the car
const HINGE_NAME = "Hinge"
-- Where it holds the door, from the middle of the car
const SHUT, OPENED = "Shut", "Opened"

-- Where somebody in the driver's seat sits. It is a little in the cushion, or a
-- head would go through the roof.
const SITTING = CFrame.new(-1.38, 1.15, 0.2)

-- What glows on the dashboard, and the colour of its light. DIM is a lamp that is
-- off.
const GAUGE, LAMP, LIGHT = "Gauge", "Lamp", "DashLight"
const GLOW = "Glow"
const DIAL_LIGHT = rgb(255, 206, 128)
const DIM = rgb(58, 54, 50)
-- The lamps sit along the lower edge of the finished gauges, clear of the dials.
const FINISHED_LAMP = Vector3.new(0.1, 0.05, 0.03)
const FINISHED_LAMPS = {
	CFrame.new(-1.95, 2.67, -1.18),
	CFrame.new(-1.5, 2.67, -1.18),
	CFrame.new(-1.26, 2.67, -1.18),
	CFrame.new(-0.81, 2.67, -1.18),
}
const FINISHED_SHINE = CFrame.new(-1.38, 2.95, -0.85)
const LAMPS = { rgb(255, 58, 44), rgb(255, 176, 40), rgb(96, 230, 110), rgb(255, 58, 44) }

type Add = (
	name: string,
	size: Vector3,
	place: CFrame,
	colour: Color3,
	material: Enum.Material?
) -> Part

local function buildBody(add: Add)
	add("Floor", Vector3.new(5, 0.2, 5.9), CFrame.new(0, 0.7, 0.3), INSIDE)
	add("Tray", Vector3.new(1.1, 0.1, 0.9), CFrame.new(1.8, 1.9, -5.8), RUBBER, Material.Metal)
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
		-- So low that the bolts of the seats show over it
		add("Sill", Vector3.new(0.42, 0.3, 5.9), CFrame.new(x, 0.85, 0.3), ORANGE)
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
		local column = CFrame.new(-1.38, 2.35, -1.6) * CFrame.Angles(math.rad(-22), 0, 0)
		add("Column", Vector3.new(0.2, 0.2, 1), column, RUBBER)
	end,
	heater = function(add: Add)
		add("Heater", Vector3.new(1.4, 0.7, 0.5), CFrame.new(0.3, 1.9, -2.05), RUBBER)
	end,
	dash = function(add: Add)
		add("Dashboard", Vector3.new(4.7, 0.55, 0.7), CFrame.new(0, 2.68, -2), RUBBER)
		add("DashWood", Vector3.new(4.4, 0.2, 0.06), CFrame.new(0, 2.62, -1.63), WOOD)
		for index = -1, 1 do
			local middle = CFrame.new(-1.38 + index * 0.5, 2.8, -1.62)
			local dial = add(
				GAUGE,
				Vector3.new(0.06, 0.42, 0.42),
				middle * CFrame.Angles(0, math.pi / 2, 0),
				DIAL
			)
			dial.Shape = Enum.PartType.Cylinder
			dial:SetAttribute(GLOW, DIAL_LIGHT)
			local needle = middle * CFrame.Angles(0, 0, math.rad(50)) * CFrame.new(0, 0.08, 0.035)
			add("Needle", Vector3.new(0.03, 0.2, 0.02), needle, NEEDLE)
		end
		for index, colour in LAMPS do
			local place = CFrame.new(-0.72 + index * 0.22, 2.84, -1.63)
			local lamp = add(LAMP, Vector3.new(0.14, 0.1, 0.06), place, DIM)
			lamp:SetAttribute(GLOW, colour)
		end
		local shine = add("Shine", Vector3.one * 0.1, CFrame.new(-1.38, 2.9, -1.2), DIAL)
		shine.Transparency = 1
		shine.CanCollide = false
		local light = Instance.new("PointLight")
		light.Name = LIGHT
		light.Color = DIAL_LIGHT
		light.Brightness = 1.1
		light.Range = 6
		light.Enabled = false
		light.Parent = shine
	end,
	door_l = function(add: Add)
		local door = add(Module.Door, Vector3.new(0.4, 1.9, 3.4), DOOR, ORANGE)
		local handle = add(
			"Handle",
			Vector3.new(0.1, 0.12, 0.6),
			CFrame.new(-2.88, 2.5, 0.6),
			STEEL,
			Material.Metal
		)
		-- It would stick out of an open door, which is air.
		handle.CanCollide = false
		(handle:FindFirstChildOfClass("WeldConstraint") :: WeldConstraint).Part0 = door
		-- One that turns, in place of the one that holds everything else
		local held = door:FindFirstChildOfClass("WeldConstraint") :: WeldConstraint
		local hinge = Instance.new("Weld")
		hinge.Name = HINGE_NAME
		hinge.Part0 = held.Part0
		hinge.Part1 = door
		hinge.C0 = HINGE
		hinge.C1 = DOOR:ToObjectSpace(HINGE)
		hinge:SetAttribute(SHUT, HINGE)
		hinge:SetAttribute(OPENED, HINGE * OPEN)
		held:Destroy()
		hinge.Parent = door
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

-- The four stacks of wood, over the plain ones. One piece is lower than the car
-- stands, so each stack has three, and the lowest is a little in the floor.
local function stackWood(blocks: Folder, place: CFrame)
	for _, stand in KettuPlaces.Stands do
		for layer = 0, 2 do
			local height = LIFT - layer * WOOD_HEIGHT
			local wood = FinishedBody.new("block_wood", place * stand * CFrame.new(0, height, 0))
			for _, piece in wood:GetDescendants() do
				if piece:IsA("BasePart") then
					piece.Anchored = true
				end
			end
			wood.Parent = blocks
		end
	end
end

-- Moves a small thing of the car, which is on a weld.
local function moveTo(piece: BasePart, root: BasePart, at: CFrame)
	local weld = piece:FindFirstChildOfClass("WeldConstraint")
	if weld then
		weld:Destroy()
	end
	piece.CFrame = root.CFrame * at
	local new = Instance.new("WeldConstraint")
	new.Part0 = root
	new.Part1 = piece
	new.Parent = piece
end

-- What the finished parts need beside their models, by their slots
const FINISHERS: { [string]: ((pieces: { BasePart }, root: BasePart) -> BasePart?)? } = {
	-- The finished door hangs on the plain one, which swings.
	door_l = function(pieces: { BasePart }): BasePart?
		for _, piece in pieces do
			local hinge = piece:FindFirstChild(HINGE_NAME)
			if hinge and hinge:IsA("Weld") then
				hinge.C0 = FINISHED_HINGE
				hinge.C1 = DOOR:ToObjectSpace(FINISHED_HINGE)
				hinge:SetAttribute(SHUT, FINISHED_HINGE)
				hinge:SetAttribute(OPENED, FINISHED_HINGE * FINISHED_OPEN)
				return piece
			end
		end
		return nil
	end,
	dash = function(pieces: { BasePart }, root: BasePart): BasePart?
		local index = 0
		for _, piece in pieces do
			if piece.Name == LAMP then
				index += 1
				piece.Transparency = 0
				piece.Size = FINISHED_LAMP
				moveTo(piece, root, FINISHED_LAMPS[index])
			elseif piece:FindFirstChild(LIGHT) then
				moveTo(piece, root, FINISHED_SHINE)
			end
		end
		return nil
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
	if FinishedBody.has("block_wood") then
		FinishedBody.hide(blocks:GetChildren())
		stackWood(blocks, place)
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
	-- What the builders below have made since the last look
	local pieces: { BasePart } = {}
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
		table.insert(pieces, piece)
		return piece
	end
	-- Lays the finished model over the plain pieces, if it is there.
	local function finish(name: string, on: CFrame, slotId: string?)
		if FinishedBody.has(name) then
			FinishedBody.hide(pieces)
			local finisher = if slotId then FINISHERS[slotId] else nil
			local holder = if finisher then finisher(pieces, root) else nil
			FinishedBody.join(FinishedBody.new(name, at * on), holder or root, model)
		end
		pieces = {}
	end
	buildBody(add)
	finish("kettu_shell", CFrame.identity)
	for _, slotId in builtIn do
		local build = FITTED[slotId]
		if build then
			build(add)
			local finished = KettuPlaces.Places[slotId]
			if finished then
				finish(finished.Model, finished.At, slotId)
			end
		end
	end
	if isOnBlocks then
		buildBlocks(model, place)
	end
	return model
end

--[[
	Swings the left door open or shut. An open one is air, so nobody is caught
	between it and a wall.
]]
function Module.turnDoor(model: Model, isOpen: boolean)
	local door = model:FindFirstChild(Module.Door)
	local hinge = if door then door:FindFirstChild(HINGE_NAME) else nil
	if door and door:IsA("BasePart") and hinge and hinge:IsA("Weld") then
		door.CanCollide = not isOpen
		-- A few times in a farm's life, so the server may move it.
		local goal = { C0 = hinge:GetAttribute(if isOpen then OPENED else SHUT) :: CFrame }
		TweenService:Create(hinge, SWING, goal):Play()
	end
end

--[[
	Lets the gauges and the warning lamps glow, or turns them off.
]]
function Module.setGlow(model: Model, isOn: boolean)
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") and (piece.Name == GAUGE or piece.Name == LAMP) then
			local off = if piece.Name == GAUGE then DIAL else DIM
			piece.Material = if isOn then Material.Neon else Material.SmoothPlastic
			piece.Color = if isOn then piece:GetAttribute(GLOW) :: Color3 else off
		elseif piece:IsA("PointLight") and piece.Name == LIGHT then
			piece.Enabled = isOn
		end
	end
end

--[[
	Puts what holds somebody in the driver's place of a car. It takes nobody by
	itself: who sits down is asked for with Seat:Sit.
]]
function Module.addSeat(model: Model): Seat
	local root = model.PrimaryPart :: BasePart
	local seat = Instance.new("Seat")
	seat.Name = "DriverPlace"
	seat.Size = Vector3.new(1.4, 0.2, 1.4)
	seat.CFrame = root.CFrame * SITTING
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanTouch = false
	seat.CanQuery = false
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = seat
	weld.Parent = seat
	seat.Parent = model
	return seat
end

return Module
