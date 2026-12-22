--!strict

const LogService = game:GetService("LogService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const Stats = game:GetService("Stats")
const StudioTestService = game:GetService("StudioTestService")

const ArrivedThings = require("../../SystemPackage/ArrivedThings")
const SeasonClientService = require("../../SystemPackage/SeasonClientService")
const SeasonReport = require("../SeasonReport")
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTest = require("../SeasonTest")
const VehicleClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleClientService"
)
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)
const measureFrames = require("./measureFrames")

type Send = (report: SeasonReport.Report) -> ()

-- Seconds
const FRAMES_BEFORE = 2
const FRAMES_AFTER = 10
const ERROR_PAUSE = 1
const MOST_WAITING = 3
const MOST_ARRIVING = 20
-- The car settles on its springs before the wheels count.
const SETTLE = 0.3
-- What a wheel feels that has no ground under it for a moment
const IN_THE_AIR = "Air"

--[[
	Measures the season on this player's device, and tells the season test's
	server (SeasonReport).
]]
local Module = {}

local send: Send?

local function report(
	kind: SeasonReport.Kind,
	id: number,
	first: number,
	second: number,
	text: string
)
	if send then
		send({ Kind = kind, Id = id, First = first, Second = second, Text = text })
	end
end

local function namesOfWrong(checks: { [string]: boolean }): string
	local names: { string } = {}
	for name, isRight in checks do
		if not isRight then
			table.insert(names, name)
		end
	end
	return SeasonReport.join(names)
end

local function onShown(shown: SeasonClientService.Shown)
	local left = ArrivedThings.countLeft(SeasonSharedService:GetSeason())
	report("Shown", shown.Turn, shown.Late, left, namesOfWrong(shown.Checks))
end

local function watchErrors()
	local count = 0
	local last = ""
	local isWaiting = false
	LogService.MessageOut:Connect(function(message: string, kind: Enum.MessageType)
		if kind ~= Enum.MessageType.MessageError then
			return
		end
		count += 1
		last = message
		if not isWaiting then
			isWaiting = true
			task.delay(ERROR_PAUSE, function()
				isWaiting = false
				report("Error", count, 0, 0, last)
			end)
		end
	end)
end

-- The length of every frame of the next seconds
local function readFramesAsync(seconds: number): { number }
	local frames: { number } = {}
	local from = os.clock()
	local last = from
	while last - from < seconds do
		RunService.PreRender:Wait()
		local now = os.clock()
		table.insert(frames, now - last)
		last = now
	end
	return frames
end

-- Measures every frame from the start of a fade until some seconds after it.
local function watchFramesAsync(midnight: number, turn: number)
	local wait = midnight - FRAMES_BEFORE - workspace:GetServerTimeNow()
	local before = "?"
	if wait > 0 then
		task.wait(wait)
		before = tostring(math.round(#readFramesAsync(FRAMES_BEFORE) / FRAMES_BEFORE))
	end
	local frames = readFramesAsync(SeasonSharedService.Fade + FRAMES_AFTER)
	local measured = measureFrames(frames, SeasonSharedService.Fade)
	report("Frames", turn, measured.Longest, measured.SmoothAfter, before)
end

local function onMidnightSet()
	local midnight, turn = SeasonSharedService:GetMidnight()
	if not midnight then
		return
	end
	task.spawn(watchFramesAsync, midnight, turn)
	local wait = midnight + SeasonSharedService.Fade - workspace:GetServerTimeNow()
	task.delay(wait + SeasonTest.MemoryAfter, function()
		report("Memory", turn, Stats:GetTotalMemoryUsageMb(), 0, "")
	end)
end

-- The car that this device drives, once the server has let go of it.
local function getFreeCar(): Model?
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	local car = if seat and seat.Name == VehicleSharedService.DriverSeat
		then seat:FindFirstAncestorOfClass("Model")
		else nil
	local block = car and car.PrimaryPart
	local isMine = block ~= nil and not block.Anchored and block.ReceiveAge == 0
	return if isMine and VehicleClientService:GetReadings() then car else nil
end

local function rideAsync(ride: number)
	local ends = os.clock() + MOST_WAITING
	local car = getFreeCar()
	while not car and os.clock() < ends do
		task.wait()
		car = getFreeCar()
	end
	local block = car and car.PrimaryPart
	if not (car and block) then
		report("Wheels", ride, 0, 0, "no car")
		return
	end
	block.AssemblyLinearVelocity = SeasonTest.RollSpeed * car:GetPivot().LookVector
	task.wait(SETTLE)

	local isFelt: { [string]: boolean } = {}
	ends = os.clock() + SeasonTest.RollSeconds
	while os.clock() < ends do
		local readings = VehicleClientService:GetReadings()
		if readings then
			for _, wheel in readings.Wheels do
				if wheel.Surface ~= IN_THE_AIR then
					isFelt[wheel.Surface] = true
				end
			end
		end
		RunService.PostSimulation:Wait()
	end
	local names: { string } = {}
	for name in isFelt do
		table.insert(names, name)
	end
	local speed = block.AssemblyLinearVelocity.Magnitude
	report("Wheels", ride, speed, 0, SeasonReport.join(names))
end

local function watchOrders(player: Player)
	player:GetAttributeChangedSignal(SeasonTest.Ride):Connect(function()
		local ride = player:GetAttribute(SeasonTest.Ride)
		if typeof(ride) == "number" then
			rideAsync(ride)
		end
	end)
	player:GetAttributeChangedSignal(SeasonTest.LeaveGame):Connect(function()
		StudioTestService:LeaveTest()
	end)
end

-- Says whether a player who just came to the map sees it right.
function Module.reportArrivalAsync()
	local ends = os.clock() + MOST_ARRIVING
	local wrong = ""
	repeat
		task.wait(0.5)
		wrong = namesOfWrong(SeasonClientService:RunChecks())
	until not SeasonClientService:IsFading() and wrong == "" or os.clock() > ends
	report("Arrived", SeasonSharedService:GetTurn(), 0, 0, wrong)
end

function Module.start(sendReport: Send)
	send = sendReport
	SeasonClientService:OnShown(onShown)
	SeasonSharedService:OnMidnightSet(onMidnightSet)
	watchErrors()
	watchOrders(Players.LocalPlayer)
end

return Module
