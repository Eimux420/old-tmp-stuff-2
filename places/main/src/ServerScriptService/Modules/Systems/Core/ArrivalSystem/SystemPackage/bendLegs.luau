--!strict

--[[
	Bends the legs of a body that sits, until the track that it gives stops. Roblox's own
	Animate script does that when it hears that its body sits down. A body that arrives in a
	seat sits before that script listens. It stood in the seat then, with its legs through the
	floor, and everybody saw it.

	Gives nil for a body without Roblox's animations.
]]
local function bendLegs(body: Model): AnimationTrack?
	local humanoid = body:FindFirstChildOfClass("Humanoid")
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	local animate = body:FindFirstChild("Animate")
	local poses = if animate then animate:FindFirstChild("sit") else nil
	local sitting = if poses then poses:FindFirstChildOfClass("Animation") else nil
	if animator == nil or sitting == nil then
		return nil
	end
	local track = animator:LoadAnimation(sitting)
	-- Over the way a body stands, which that script plays as Core, and under what the game
	-- plays itself
	track.Priority = Enum.AnimationPriority.Idle
	track.Looped = true
	track:Play()
	return track
end

return bendLegs
