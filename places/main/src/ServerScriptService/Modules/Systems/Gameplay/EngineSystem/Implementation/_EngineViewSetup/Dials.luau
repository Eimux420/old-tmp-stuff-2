--!strict

const Players = game:GetService("Players")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const EngineClientService = require("../../SystemPackage/EngineClientService")
const Units =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/Units")
const VehicleClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleClientService"
)
const dialPanel = require("./dialPanel")
const nameGear = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/nameGear"
)

const create, source = Vide.create, Vide.source

type Engine = EngineClientService.Engine

export type Dials = {
	Step: (engine: Engine) -> (),
	Destroy: () -> (),
}

const PIXELS_PER_STUD = 200
const KMH_PER_STUD = Units.MetresPerStud * 3.6

-- The starter pulls the lights down, more so with a weak battery.
const DIMMEST = 0.35

local Module = {}

-- km/h along the van's nose, forwards or backwards. The van's own movement says it
-- to everybody, and the driver reads the same on the driving screen.
local function getSpeed(model: Model): number
	local block = model.PrimaryPart
	if not block then
		return 0
	end
	local forwards = block.AssemblyLinearVelocity:Dot(block.CFrame.LookVector)
	return math.abs(forwards) * KMH_PER_STUD
end

--[[
	Draws the van's dials on a part: revs, speed, the petrol in the tank, the
	engine's temperature and three warning lamps.
]]
function Module.new(panel: BasePart): Dials
	local rpm, speed, temperature, fuel = source(0), source(0), source(0), source(0)
	local gear = source("")
	local isOn, isCharging, isChokeOut = source(false), source(false), source(false)
	local brightness = source(1)
	local gui: SurfaceGui

	local unmount = Vide.mount(function()
		gui = create("SurfaceGui")({
			Name = "VanDials",
			Adornee = panel,
			Face = Enum.NormalId.Back,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = PIXELS_PER_STUD,
			LightInfluence = 0.2,
			Brightness = brightness,
			ResetOnSpawn = false,
			dialPanel({
				IsOn = isOn,
				Rpm = rpm,
				Speed = speed,
				Gear = gear,
				Temperature = temperature,
				Fuel = fuel,
				IsCharging = isCharging,
				IsChokeOut = isChokeOut,
			}),
		} :: any) :: SurfaceGui
		-- Unmounting alone would leave it in the PlayerGui.
		Vide.cleanup(gui)
		return gui
	end, Players.LocalPlayer:WaitForChild("PlayerGui"))

	return {
		Step = function(engine: Engine)
			local state = engine.State
			-- Nobody sees a needle turn by a hair, and every turn draws the dials.
			rpm(math.round(engine.Rpm / 10) * 10)
			speed(math.round(getSpeed(engine.Model)))
			temperature(math.round(state.Temperature))
			fuel(engine.Fuel)
			-- Only the driver's device works out the gearbox.
			gear(if engine.IsDriven then nameGear(VehicleClientService:GetGear()) else "")
			isOn(EngineClientService:IsIgnitionOn(engine))
			isCharging(state.Phase == "Running")
			isChokeOut(state.Choke > 0)
			-- A battery that turns the starter fast has more left for the lamps.
			local isStarting = state.Phase == "Cranking" or state.Phase == "Clicking"
			brightness(
				if isStarting then DIMMEST + (0.85 - DIMMEST) * engine.Readings.CrankSpeed else 1.1
			)
		end,
		Destroy = unmount,
	}
end

return Module
