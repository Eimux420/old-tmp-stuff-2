--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const KettuSeatSharedService = require("./KettuSeatSharedService")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")
const standBeside = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/standBeside"
)
const watchSeat = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/watchSeat"
)

const create, source = Vide.create, Vide.source

--[[
	Sitting in the Kettu while it can't drive yet: the view behind the wheel, the
	button to get out, and the place beside the car where the player stands then.
]]
local Module = {}

-- The same as in the van
const LEAVE, LEAVE_ON_PAD = Enum.KeyCode.X, Enum.KeyCode.ButtonY
const BUTTON = Vector2.new(136, 52)
-- The middle of a sitting body over its seat, in studs
const USUAL_HEIGHT, MOST_HEIGHT = 1.6, 3
-- Ahead, and down to the gauges
const LOOK = CFrame.Angles(math.rad(-20), 0, 0)
-- Beside the driver's door, from the middle of the car
const BESIDE = CFrame.new(-5.5, 3.5, 0)

const isSitting = source(false)
local sitter: Humanoid? = nil
-- Gives the player the view back that they walk with
local endView: (() -> ())? = nil

local function getOut()
	if sitter then
		sitter.Sit = false
	end
end

-- Roblox's own camera sits this high over the middle of a body.
local function headOver(root: BasePart): number
	return 1.5 + (root.Size.Y - 2) / 2
end

-- Puts a player beside the car they sat in. With its farm the whole car goes, and
-- a new one can come right where they are.
local function standOutside(humanoid: Humanoid, seat: BasePart, place: CFrame?)
	local character = humanoid.Parent
	if seat:FindFirstAncestorOfClass("Model") then
		standBeside(humanoid, seat)
	elseif place and character and character:IsA("Model") and humanoid.Health > 0 then
		character:PivotTo(place)
	end
end

-- Looks through the player's own eyes, at the same height for a tall and a small
-- one.
local function beginView(humanoid: Humanoid, seat: BasePart)
	local player = Players.LocalPlayer
	local mode, nearest = player.CameraMode, player.CameraMinZoomDistance
	player.CameraMinZoomDistance = 0.5
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	local root = humanoid.RootPart
	if root then
		local eyes = seat.CFrame * KettuSeatSharedService.Eyes
		-- A body that just sat down can still be on its way.
		local height = seat.CFrame:PointToObjectSpace(root.Position).Y
		if height < 0 or height > MOST_HEIGHT then
			height = USUAL_HEIGHT
		end
		local middle = seat.CFrame * Vector3.new(0, height + headOver(root), 0)
		humanoid.CameraOffset = seat.CFrame:VectorToObjectSpace(eyes - middle)
	end
	-- They came in from the side, and what glows is in front of them.
	local camera = workspace.CurrentCamera
	if camera then
		camera.CFrame = seat.CFrame * CFrame.new(KettuSeatSharedService.Eyes) * LOOK
	end
	endView = function()
		humanoid.CameraOffset = Vector3.zero
		player.CameraMode = mode
		player.CameraMinZoomDistance = nearest
	end
end

local function stopView()
	local stop = endView
	if stop then
		endView = nil
		stop()
	end
end

local function watchAsync(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 30)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	local left: BasePart? = nil
	local place: CFrame? = nil
	watchSeat(humanoid, function(seat: BasePart?)
		if left and seat == nil then
			-- The cabin would hold them, or push them through its roof.
			standOutside(humanoid, left, place)
		end
		local isMine = seat ~= nil and seat:HasTag(KettuSeatSharedService.Tag)
		left = if isMine then seat else nil
		sitter = if isMine then humanoid else nil
		isSitting(isMine)
		stopView()
		if isMine and seat then
			local car = seat:FindFirstAncestorOfClass("Model")
			place = if car then car:GetPivot() * BESIDE else nil
			beginView(humanoid, seat)
		end
	end)
	humanoid.Died:Connect(function()
		left = nil
		sitter = nil
		isSitting(false)
		stopView()
	end)
end

local function mountButton(playerGui: Instance)
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "KettuSeat",
			ResetOnSpawn = false,
			Enabled = isSitting,
			create("UIScale")({ Scale = Screen.scale }),
			create("TextButton")({
				Name = "GetOut",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -Theme.Edge),
				Size = UDim2.fromOffset(BUTTON.X, BUTTON.Y),
				BackgroundColor3 = Theme.Raised,
				BackgroundTransparency = function()
					return Screen.seeThrough(0.1)
				end,
				Text = "",
				-- The gamepad has a button of its own for it.
				Selectable = false,
				Activated = getOut,
				create("UICorner")({ CornerRadius = Theme.Corner }),
				create("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, Theme.Gap),
				}),
				KeyHint.keyHint({ Key = LEAVE, PadKey = LEAVE_ON_PAD }),
				create("TextLabel")({
					Name = "Words",
					LayoutOrder = 2,
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromScale(0, 1),
					BackgroundTransparency = 1,
					Font = Theme.Bold,
					TextSize = 18,
					TextColor3 = Theme.Words,
					Text = "Get out",
				}),
			}),
		} :: any)
	end, playerGui)
end

local function connectKeys()
	local context = Instance.new("InputContext")
	context.Name = "KettuSeat"
	context.Priority = 600
	context.Enabled = false
	local leave = Instance.new("InputAction")
	leave.Name = "GetOut"
	leave.Type = Enum.InputActionType.Bool
	for _, key in { LEAVE, LEAVE_ON_PAD } do
		local binding = Instance.new("InputBinding")
		binding.Name = key.Name
		binding.KeyCode = key
		binding.Parent = leave
	end
	leave.Parent = context
	context.Parent = ReplicatedStorage
	-- It hears the key in the van too, where nobody sits in this seat.
	UseClientService:AddKeys(context, { "Sitting" })
	leave.Pressed:Connect(getOut)
end

function Module:Start()
	local player = Players.LocalPlayer
	connectKeys()
	mountButton(player:WaitForChild("PlayerGui"))
	player.CharacterAdded:Connect(watchAsync)
	if player.Character then
		-- It can wait for the humanoid, and that must not hold up the other modules.
		task.spawn(watchAsync, player.Character)
	end
end

return Module
