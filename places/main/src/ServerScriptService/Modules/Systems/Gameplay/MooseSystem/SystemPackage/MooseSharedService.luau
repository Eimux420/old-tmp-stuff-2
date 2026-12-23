--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const NAME = "MooseCrossing"

--[[
	The moose that crosses a road now, the same on every device. The server writes
	down when it goes, stands or turns, and each device works out from the server's
	time where it is. So nothing is sent while it walks.
]]
local Module = {}

export type State = {
	-- The middle of the road, and it looks the way that the moose crosses.
	Road: CFrame,
	-- Studs from there at the server time At
	Off: number,
	At: number,
	-- 1 while it goes across, and -1 when it goes back
	Facing: number,
	IsWalking: boolean,
	-- The server time until which it shakes its head
	ShakeUntil: number,
}

-- The server only. Nil when the moose is gone.
function Module:Write(state: State?)
	local holder = ReplicatedStorage:FindFirstChild(NAME)
	if state == nil then
		if holder then
			holder:Destroy()
		end
		return
	end
	local written = holder or Instance.new("Configuration")
	written.Name = NAME
	for key, value in state :: { [string]: any } do
		written:SetAttribute(key, value)
	end
	written.Parent = ReplicatedStorage
end

-- The moose now, or nil while there is none.
function Module:Read(): State?
	local holder = ReplicatedStorage:FindFirstChild(NAME)
	return if holder then holder:GetAttributes() :: any else nil
end

-- Where it stands so many studs from the middle of the road, at the height of the
-- road.
function Module:GetPlace(road: CFrame, off: number, facing: number): CFrame
	return road * CFrame.new(0, 0, -off) * CFrame.Angles(0, if facing < 0 then math.pi else 0, 0)
end

return Module
