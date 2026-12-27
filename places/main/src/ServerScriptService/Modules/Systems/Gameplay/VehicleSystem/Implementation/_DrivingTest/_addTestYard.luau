--!strict

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const TestGroundCatalog = require("../TestGroundCatalog")
const VehicleServerService = require("../../SystemPackage/VehicleServerService")
const buildStandInKettu = require("../buildStandInKettu")

const POST = Color3.fromRGB(226, 88, 34)
-- Studs from the test car's nose to that of the car it pulls
const TOWED_BEHIND = 26

type Loop = {
	Radius: number,
	Cars: number,
	-- m/s
	Speed: number,
}

-- Cars to drive into, across the asphalt lane and along it
const PARKED = {
	CFrame.new(230, 0, -220) * CFrame.Angles(0, math.rad(90), 0),
	CFrame.new(214, 0, -300),
	CFrame.new(246, 0, -380) * CFrame.Angles(0, math.rad(180), 0),
	CFrame.new(230, 0, -460) * CFrame.Angles(0, math.rad(45), 0),
}
-- Cars that go round by themselves, on packed snow, fresh snow and slush
const LOOP_MIDDLE = Vector3.new(384, 0, 0)
const LOOPS: { Loop } = {
	{ Radius = 70, Cars = 4, Speed = 5.5 },
	{ Radius = 100, Cars = 6, Speed = 7 },
}

local function addCar(frame: CFrame, paint: Color3): Model
	local car = buildStandInKettu(paint)
	car:PivotTo(CFrame.new(0, TestGroundCatalog.Top, 0) * frame)
	car.Parent = workspace
	VehicleServerService:AddCar(car)
	return car
end

local function addParkedCars(cars: { Model })
	for _, frame in PARKED do
		table.insert(cars, addCar(frame, Color3.fromRGB(70, 104, 150)))
	end
end

local function addRobotCars(cars: { Model })
	for _, loop in LOOPS do
		for index = 1, loop.Cars do
			local angle = index / loop.Cars * 2 * math.pi
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local ahead = Vector3.new(-out.Z, 0, out.X)
			local frame = CFrame.lookAlong(LOOP_MIDDLE + out * loop.Radius, ahead)
			local car = addCar(frame, Color3.fromRGB(236, 196, 60))
			car:SetAttribute("RobotSpeed", loop.Speed)
			car:SetAttribute("RobotLoop", Vector3.new(LOOP_MIDDLE.X, loop.Radius, LOOP_MIDDLE.Z))
			table.insert(cars, car)
		end
	end
end

local function isTaken(car: Model): boolean
	for _, child in car:GetChildren() do
		if child:IsA("Seat") and child.Occupant then
			return true
		end
	end
	return false
end

-- A post with a button that brings some cars out, and clears them away again.
-- A car with somebody in it stays.
local function addPost(
	parent: Instance,
	frame: CFrame,
	text: string,
	bringOut: (cars: { Model }) -> ()
)
	local post = Instance.new("Part")
	post.Name = "Post"
	post.Anchored = true
	post.CanCollide = false
	post.Size = Vector3.new(0.8, 4, 0.8)
	post.CFrame = frame * CFrame.new(0, 2, 0)
	post.Color = POST
	post.Material = Enum.Material.SmoothPlastic
	post.Parent = parent

	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = text
	prompt.ActionText = "Bring out"
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = post

	local cars: { Model } = {}
	prompt.Triggered:Connect(function(player: Player)
		if not DevToolsServerService:IsDeveloper(player) then
			return
		end
		if #cars == 0 then
			bringOut(cars)
			prompt.ActionText = "Clear away"
			return
		end
		for index = #cars, 1, -1 do
			if not isTaken(cars[index]) then
				cars[index]:Destroy()
				table.remove(cars, index)
			end
		end
		if #cars == 0 then
			prompt.ActionText = "Bring out"
		end
	end)
end

--[[
	Builds two posts beside the car, for developers only. One brings out 14 other cars, and the other
	one a car on a tow rope behind the test car.
]]
local function addTestYard(parent: Instance, getTestCar: () -> Model)
	local ground = CFrame.new(208, TestGroundCatalog.Top, 0)
	addPost(parent, ground * CFrame.new(6, 0, -14), "14 other cars", function(cars: { Model })
		addParkedCars(cars)
		addRobotCars(cars)
	end)
	addPost(parent, ground * CFrame.new(6, 0, 14), "A car on a rope", function(cars: { Model })
		local testCar = getTestCar()
		local behind = testCar:GetPivot() * CFrame.new(0, 0, TOWED_BEHIND)
		local frame = CFrame.new(0, -TestGroundCatalog.Top, 0) * behind
		local towed = addCar(frame, Color3.fromRGB(120, 150, 96))
		table.insert(cars, towed)
		VehicleServerService:Tow(testCar, towed)
	end)
end

return addTestYard
