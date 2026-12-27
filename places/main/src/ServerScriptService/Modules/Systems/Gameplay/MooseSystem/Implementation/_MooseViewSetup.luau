--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const MooseCatalog = require("../SystemPackage/MooseCatalog")
const MooseModel = require("../SystemPackage/MooseModel")
const MooseSharedService = require("../SystemPackage/MooseSharedService")
const MooseTest = require("./MooseTest")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const getLampLight = require("./getLampLight")

const LOOKS_A_SECOND = 60
-- How much of the gap to its real place it closes in a second. The news that it
-- stands comes a moment late, and it doesn't jump back for that.
const CATCH_UP = 6
-- Seconds for a turn, and to begin and to end a walk
const TURN_SECONDS = 2
const PACE_SECONDS = 0.5
-- Studs before the forest's edge where it begins to show
const FADE = 8
-- How far above and below the road the ground is looked for
const REACH = 40

--[[
	Shows the moose that crosses the road, on every player's device.
]]
local Module = {}

type Shown = {
	Moose: MooseModel.MooseModel,
	Off: number,
	Walked: number,
	Pace: number,
	-- From 1 for the way across to -1 for the way back
	Facing: number,
}

local shown: Shown? = nil
local onlyLand = RaycastParams.new()

local function approach(from: number, to: number, most: number): number
	return from + math.clamp(to - from, -most, most)
end

local function stand(place: CFrame): CFrame?
	local hit = workspace:Raycast(
		place.Position + Vector3.new(0, REACH, 0),
		Vector3.new(0, -2 * REACH, 0),
		onlyLand
	)
	return if hit then place.Rotation + hit.Position else nil
end

local function show(state: MooseSharedService.State, dt: number)
	local now = workspace:GetServerTimeNow()
	local walked = if state.IsWalking
		then state.Facing * MooseCatalog.Speed * math.max(now - state.At, 0)
		else 0
	local off = state.Off + walked
	local own: Shown = shown
		or {
			Moose = MooseModel.new(),
			Off = off,
			Walked = 0,
			Pace = 0,
			Facing = state.Facing,
		}
	shown = own
	local before = own.Off
	own.Off = if state.IsWalking then before + state.Facing * MooseCatalog.Speed * dt else before
	own.Off += (off - own.Off) * math.min(CATCH_UP * dt, 1)
	own.Walked += math.abs(own.Off - before)
	own.Pace = approach(own.Pace, if state.IsWalking then 1 else 0, dt / PACE_SECONDS)
	own.Facing = approach(own.Facing, state.Facing, 2 * dt / TURN_SECONDS)

	local place = MooseSharedService:GetPlace(state.Road, own.Off, 1)
		* CFrame.Angles(0, (1 - own.Facing) / 2 * math.pi, 0)
	local ground = stand(place)
	-- The land there is not on this device yet.
	own.Moose.Model.Parent = if ground then workspace else nil
	if ground then
		own.Moose:Pose(ground, {
			Walked = own.Walked,
			Pace = own.Pace,
			IsShaking = now < state.ShakeUntil,
			Time = now,
		})
		local inForest = math.abs(own.Off) - (MooseCatalog.Start - FADE)
		local fade = math.clamp(inForest / FADE, 0, 1)
		own.Moose:SetFade(fade)
		local light, from = getLampLight(ground.Position)
		own.Moose:SetLight((1 - fade) * light, from)
	end
end

local function step(dt: number)
	local state = MooseSharedService:Read()
	if state then
		show(state, dt)
	elseif shown then
		shown.Moose:Destroy()
		shown = nil
	end
end

function Module:Init()
	if not MooseCatalog.IsOn then
		return
	end
	for _, button in
		{
			{ Text = "First drive", Command = MooseTest.FirstDrive },
			{ Text = "Near the moose", Command = MooseTest.Near },
		}
	do
		DevToolsClientService:AddButton({
			Group = "Moose",
			Text = button.Text,
			OnTap = function()
				DevToolsClientService:Send(button.Command)
			end,
		})
	end
end

function Module:Start()
	if MooseCatalog.IsOn then
		onlyLand.FilterType = Enum.RaycastFilterType.Include
		onlyLand.FilterDescendantsInstances = { workspace.Terrain }
		SchedulerSharedService:Every("Moose", LOOKS_A_SECOND, step)
	end
end

return Module
