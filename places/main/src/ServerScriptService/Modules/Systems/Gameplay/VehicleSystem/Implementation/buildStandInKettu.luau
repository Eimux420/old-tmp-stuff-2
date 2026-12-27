--!strict

const CarBuilder = require("./CarBuilder")
const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const KettuPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/KettuPlaces"
)
const VehicleCatalog = require("./VehicleCatalog")
const VehicleSharedService = require("../SystemPackage/VehicleSharedService")
const WheelRig = require("../SystemPackage/WheelRig")

const ORANGE = Color3.fromRGB(214, 92, 32)
const RUBBER = Color3.fromRGB(28, 28, 30)
const CHROME = Color3.fromRGB(196, 200, 206)
const VINYL = Color3.fromRGB(104, 68, 44)
const WOOD = Color3.fromRGB(126, 82, 48)
const STEEL_WHITE = Color3.fromRGB(236, 236, 230)
const GLASS = Color3.fromRGB(186, 208, 216)

-- The big parts, which throw the shadow for the whole car
const SHADOW_PARTS: { [string]: boolean } = {
	Door = true,
	Nose = true,
	Pillar = true,
	Roof = true,
	Tail = true,
	Tyre = true,
	Wing = true,
}

const MASS_BLOCK_SIZE = Vector3.new(1.6, 0.9, 3.7)
const WHEEL_SIZE = Vector3.new(0.58, 2.07, 2.07)

-- What every Kettu needs before it looks finished
const NEEDED = { "kettu_shell", "wheel_steel", "seat_front", "seat_front_r" }
-- The roof of the finished one is lower than a head on a seat of the plain one.
const SEATS: { [string]: Vector3? } = {
	DriverSeat = Vector3.new(-1.38, 0.9, 0.3),
	PassengerSeat = Vector3.new(1.38, 0.9, 0.3),
	RearSeatLeft = Vector3.new(-1, 0.9, 2.4),
	RearSeatRight = Vector3.new(1, 0.9, 2.4),
}
const SEAT_WIDTH = 1.5
-- What takes its colour from the paint
const PAINTED: { [string]: boolean? } = { Bonnet = true, Door = true, Shell = true }

local function isOnTyre(part: BasePart): boolean
	local weld = part:FindFirstChildOfClass("WeldConstraint")
	local holder = if weld then weld.Part0 else nil
	return holder ~= nil and holder.Name == "Tyre"
end

-- Only the farm's own car has a broken windscreen.
local function hideCracks(windscreen: Model?)
	local cracks = if windscreen then windscreen:FindFirstChild("Cracks") else nil
	if cracks then
		cracks:Destroy()
	end
end

-- Puts the finished car over the hulls, the seats and the wheels' motors.
local function dress(car: CarBuilder.CarBuilder, paint: Color3?)
	for _, part in car.Model:GetChildren() do
		if part:IsA("Seat") then
			local place = SEATS[part.Name]
			if place then
				part.Size = Vector3.new(SEAT_WIDTH, part.Size.Y, part.Size.Z)
				car:MoveTo(part, CFrame.new(place))
			end
			part.Transparency = 1
		elseif part:IsA("Part") and part.Name ~= "Tyre" and part ~= car.Block then
			if not part.CanCollide and not isOnTyre(part) then
				part:Destroy()
			end
		end
	end
	local parts = { { Name = "kettu_shell", At = CFrame.identity } }
	for _, place in KettuPlaces.Places :: { [string]: KettuPlaces.Place } do
		if FinishedBody.has(place.Model) then
			table.insert(parts, { Name = place.Model, At = place.At })
		end
	end
	local dressed = car:DressBody(parts)
	for _, model in dressed do
		for _, piece in model:GetChildren() do
			if paint and piece:IsA("BasePart") and PAINTED[piece.Name] then
				piece.Color = paint
			end
		end
	end
	hideCracks(dressed.windscreen)
	car:JoinBody(dressed)
	car:SwapWheels("wheel_steel")
end

--[[
	Builds a stand-in Kettu out of simple parts, with its zero point on the
	ground under its middle and its nose towards -z. It gets the finished models as
	soon as their files are there.
]]
local function buildStandInKettu(paint: Color3?): Model
	local bodyColour = paint or ORANGE
	local car = CarBuilder.new({
		Name = "Kettu",
		Vehicle = VehicleCatalog.Kettu,
		MassBlockSize = MASS_BLOCK_SIZE,
		ShadowParts = SHADOW_PARTS,
		HullColour = bodyColour,
	})
	car:AddHull("HullLow", Vector3.new(5.4, 2, 14.1), Vector3.new(0, 1.8, 0))
	car:AddHull("HullTop", Vector3.new(4.6, 2, 5.4), Vector3.new(0, 3.85, 0.6))

	-- The body
	car:Add("Nose", Vector3.new(4, 2, 4.6), CFrame.new(0, 1.8, -4.7), bodyColour)
	car:Add("Tail", Vector3.new(4, 2, 3.3), CFrame.new(0, 1.8, 5.35), bodyColour)
	car:Add("Floor", Vector3.new(4.6, 0.2, 6.2), CFrame.new(0, 0.7, 0.6), RUBBER)
	car:Add("Bonnet", Vector3.new(5.2, 0.16, 4.7), CFrame.new(0, 2.88, -4.72), bodyColour)
	car:Add("Boot", Vector3.new(5.2, 0.16, 3.4), CFrame.new(0, 2.88, 5.35), bodyColour)
	car:Add("Firewall", Vector3.new(5, 2, 0.2), CFrame.new(0, 1.8, -2.4), RUBBER)
	for _, side in { -1, 1 } do
		local x = side * 2.62
		car:Add("Wing", Vector3.new(0.42, 0.62, 14.1), CFrame.new(x, 2.52, 0), bodyColour)
		car:Add("NoseSide", Vector3.new(0.42, 1.5, 1.4), CFrame.new(x, 1.6, -6.35), bodyColour)
		car:Add("Door", Vector3.new(0.42, 1.65, 5.9), CFrame.new(x, 1.45, 0), bodyColour)
		car:Add("TailSide", Vector3.new(0.42, 1.5, 1.4), CFrame.new(x, 1.6, 6.35), bodyColour)
		car:Add("Trim", Vector3.new(0.06, 0.12, 13.6), CFrame.new(side * 2.85, 2.2, 0), CHROME)
		car:Add("Handle", Vector3.new(0.1, 0.12, 0.6), CFrame.new(side * 2.88, 2.45, 0.9), CHROME)
		car:Add("Mirror", Vector3.new(0.5, 0.4, 0.15), CFrame.new(side * 3.0, 3.1, -1.9), CHROME)

		local belt, roof = side * 2.5, side * 2.15
		car:AddBeam(
			"Pillar",
			Vector3.new(belt, 2.9, -2.35),
			Vector3.new(roof, 4.72, -1.35),
			0.2,
			bodyColour
		)
		car:AddBeam(
			"Pillar",
			Vector3.new(belt, 2.9, 1.1),
			Vector3.new(roof, 4.72, 1.0),
			0.2,
			bodyColour
		)
		car:AddBeam(
			"Pillar",
			Vector3.new(belt, 2.9, 3.75),
			Vector3.new(roof, 4.72, 2.75),
			0.26,
			bodyColour
		)
	end
	car:Add("Roof", Vector3.new(4.6, 0.18, 4.4), CFrame.new(0, 4.8, 0.7), bodyColour)

	car:AddGlass(
		"Windscreen",
		Vector3.new(4.5, 2.05, 0.06),
		CFrame.new(0, 3.8, -1.85) * CFrame.Angles(math.rad(-28.8), 0, 0),
		GLASS
	)
	car:AddGlass(
		"RearWindow",
		Vector3.new(4.5, 2.05, 0.06),
		CFrame.new(0, 3.8, 3.25) * CFrame.Angles(math.rad(28.8), 0, 0),
		GLASS
	)

	-- The face and the tail
	car:Add("Grille", Vector3.new(4.9, 0.9, 0.12), CFrame.new(0, 2.05, -7.06), CHROME)
	car:Add("Bumper", Vector3.new(5.7, 0.34, 0.4), CFrame.new(0, 1.1, -7.2), CHROME)
	car:Add("Bumper", Vector3.new(5.7, 0.34, 0.4), CFrame.new(0, 1.1, 7.2), CHROME)
	car:Add("Plate", Vector3.new(1.6, 0.4, 0.1), CFrame.new(0, 1.65, 7.1), STEEL_WHITE)
	for _, side in { -1, 1 } do
		local lamp = car:AddRound(
			"Headlight",
			Vector3.new(0.16, 0.86, 0.86),
			CFrame.new(side * 1.9, 2.05, -7.12) * CFrame.Angles(0, math.rad(90), 0),
			Color3.fromRGB(255, 246, 214)
		)
		lamp.Material = Enum.Material.Neon
		car:Add(
			"TailLight",
			Vector3.new(0.9, 0.5, 0.12),
			CFrame.new(side * 2.05, 2.2, 7.08),
			Color3.fromRGB(176, 24, 24)
		)
	end

	-- What the driver sees: the dashboard with three gauges, and the wheel
	car:Add("Dashboard", Vector3.new(4.7, 0.55, 0.7), CFrame.new(0, 2.68, -2.0), RUBBER)
	car:Add("DashWood", Vector3.new(4.4, 0.2, 0.06), CFrame.new(0, 2.62, -1.63), WOOD)
	for index = -1, 1 do
		car:AddRound(
			"Gauge",
			Vector3.new(0.06, 0.42, 0.42),
			CFrame.new(-1.15 + index * 0.5, 2.78, -1.62) * CFrame.Angles(0, math.rad(90), 0),
			STEEL_WHITE
		)
	end
	local wheelMiddle = CFrame.new(-1.15, 2.55, -1.2) * CFrame.Angles(math.rad(-22), 0, 0)
	for index = 1, 12 do
		car:Add(
			"SteeringWheel",
			Vector3.new(0.4, 0.1, 0.1),
			wheelMiddle * CFrame.Angles(0, 0, index * math.pi / 6) * CFrame.new(0, 0.68, 0),
			RUBBER
		)
	end
	car:Add("SteeringWheel", Vector3.new(1.3, 0.12, 0.08), wheelMiddle, RUBBER)

	local function addSeat(name: string, x: number, z: number, action: string)
		car:AddSeat(name, Vector3.new(x, 1.15, z), VINYL, "Kettu", action)
		car:Add("SeatBack", Vector3.new(1.7, 2, 0.35), CFrame.new(x, 2.2, z + 0.95), VINYL)
	end
	addSeat(VehicleSharedService.DriverSeat, -1.15, 0.35, "Drive")
	addSeat("PassengerSeat", 1.15, 0.35, "Ride along")
	addSeat("RearSeatLeft", -1.15, 2.7, "Ride along")
	addSeat("RearSeatRight", 1.15, 2.7, "Ride along")

	for index in WheelRig.Slots do
		local tyre = car:AddTyre(index, WHEEL_SIZE, RUBBER)
		local middle = tyre.CFrame
		car:AddRound("Rim", Vector3.new(0.6, 1.34, 1.34), middle, STEEL_WHITE, tyre)
		car:AddRound("Hub", Vector3.new(0.68, 0.44, 0.44), middle, CHROME, tyre)
		for spoke = 0, 3 do
			car:Add(
				"RimHole",
				Vector3.new(0.62, 0.24, 0.24),
				middle * CFrame.Angles(spoke * math.pi / 2, 0, 0) * CFrame.new(0, 0.46, 0),
				RUBBER,
				tyre
			)
		end
	end
	if FinishedBody.has(table.unpack(NEEDED)) then
		dress(car, paint)
	end
	return car.Model
end

return buildStandInKettu
