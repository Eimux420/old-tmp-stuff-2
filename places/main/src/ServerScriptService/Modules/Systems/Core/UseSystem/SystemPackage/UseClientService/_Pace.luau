--!strict

const Players = game:GetService("Players")

const PlayerControls = require("@game/ServerScriptService/Modules/Utilities/PlayerControls")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const RunSwitch = require("../RunSwitch")
const SpeedRules = require("../SpeedRules")
const StateRules = require("../StateRules")
const UseSharedService = require("../UseSharedService")

const PLAYER = UseSharedService.PlayerAttributes

--[[
	How fast this player walks. Nothing else sets WalkSpeed, so that ice, a
	heavy part and running never overwrite each other.
]]
local Module = {}

-- Who borrows jumping while a slow-down stops it
const BORROWER = "Slow-down"
-- How far under the feet the ground may be, in studs.
const STEP = 1.5
-- A stick that is pushed less than this does not move the body.
const LEAST_MOVE = 0.1

const localPlayer = Players.LocalPlayer
const run = RunSwitch.new()
-- What the ray to the ground goes through.
const ownBody = RaycastParams.new()
local isOnIce = false

-- For the button on a touch screen: whether the player could run now, and
-- whether they do.
Module.CanRun = Vide.source(false)
Module.IsRunning = Vide.source(false)

-- What the server has written on the player.
local function readSlowDowns(): SpeedRules.Total
	local factor = localPlayer:GetAttribute(PLAYER.Factor)
	return {
		Factor = if typeof(factor) == "number" then factor else 1,
		NoRun = localPlayer:GetAttribute(PLAYER.NoRun) == true,
		NoJump = localPlayer:GetAttribute(PLAYER.NoJump) == true,
	}
end

-- In the air the last ground still counts.
local function feelGround(humanoid: Humanoid, body: BasePart)
	ownBody.FilterDescendantsInstances = { humanoid.Parent :: Instance }
	local reach = humanoid.HipHeight + body.Size.Y / 2 + STEP
	local ground = workspace:Raycast(body.Position, Vector3.new(0, -reach, 0), ownBody)
	if ground then
		isOnIce = UseSharedService:IsIce(ground.Material, ground.Instance:GetAttribute("Surface"))
	end
end

--[[
	Sets the speed for what the player does now. dt is the time since the last
	time, and 0 when a key just changed.
]]
function Module:Update(dt: number, humanoid: Humanoid, state: StateRules.State)
	local body = humanoid.RootPart
	if body then
		feelGround(humanoid, body)
	end
	local total = readSlowDowns()
	local canRun = StateRules.Rules[state].CanRun and not total.NoRun
	run:Update(dt, humanoid.MoveDirection.Magnitude > LEAST_MOVE, canRun)
	local isRunning = canRun and run:IsWanted()
	Module.CanRun(canRun)
	Module.IsRunning(isRunning)
	humanoid.WalkSpeed = SpeedRules.speed(UseSharedService:GetSpeeds(), isRunning, isOnIce, total)
	if total.NoJump then
		PlayerControls:Borrow(BORROWER, { "Jump" })
	else
		PlayerControls:GiveBack(BORROWER)
	end
end

function Module:HoldRun(isHeld: boolean)
	run:Hold(isHeld)
end

function Module:PressRun()
	run:Press()
end

return Module
