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
	Sitting in the Kettu while it can't drive yet: the button to get out, and the
	place beside the car where the player stands then.
]]
local Module = {}

-- The same as in the van
const LEAVE, LEAVE_ON_PAD = Enum.KeyCode.X, Enum.KeyCode.ButtonY
const BUTTON = Vector2.new(136, 52)

const isSitting = source(false)
local sitter: Humanoid? = nil

local function getOut()
	if sitter then
		sitter.Sit = false
	end
end

local function watch(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 30)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	local left: BasePart? = nil
	watchSeat(humanoid, function(seat: BasePart?)
		if left and seat == nil then
			-- The cabin would hold them, or push them through its roof.
			standBeside(humanoid, left)
		end
		local isMine = seat ~= nil and seat:HasTag(KettuSeatSharedService.Tag)
		left = if isMine then seat else nil
		sitter = if isMine then humanoid else nil
		isSitting(isMine)
	end)
	humanoid.Died:Connect(function()
		left = nil
		sitter = nil
		isSitting(false)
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
	player.CharacterAdded:Connect(watch)
	if player.Character then
		watch(player.Character)
	end
end

return Module
