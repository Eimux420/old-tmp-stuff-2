--!strict

--[[
	Every tuning number for washing a vehicle. The setups hand these to
	SpraySystem and DirtSystem, so neither system holds game-specific values.
	Dirt amounts run from 0 (clean) to 1 (fully dirty).
]]
return {
	Spray = {
		MaxRange = 14, -- studs from the nozzle to the spot
		FullStrengthRange = 3, -- studs; full strength up to here
		StrengthAtMaxRange = 0.25, -- fraction of full strength at MaxRange
		SpotRadiusNear = 0.6, -- studs, right at the nozzle
		SpotRadiusFar = 2.2, -- studs, at MaxRange
		EdgeStrength = 0.3, -- fraction of the spot's center strength at its rim
		CleanRate = 0.9, -- dirt removed per second at full strength
		AimsPerSecond = 10,
		AimTimeout = 0.5, -- seconds without an aim before spraying stops
		RateLimit = {
			PerSecond = 15,
			Burst = 5,
		},
		RangeSlack = 2, -- studs allowed past MaxRange for latency
		ZoneSlack = 0.5, -- studs allowed outside the bay zone for latency
	},
	Dirt = {
		CellSize = 0.5, -- studs between cells
		SplatScale = 1.7, -- splat width as a multiple of CellSize
		Dust = {
			MinAmount = 0.5,
			MaxAmount = 1,
			Hardness = 1, -- spray time multiplier
			Color = Color3.fromRGB(176, 150, 112),
		},
		Mud = {
			MinAmount = 0.9,
			MaxAmount = 1,
			Hardness = 3,
			Color = Color3.fromRGB(74, 52, 34),
		},
		MudPattern = {
			LowBias = 0.7, -- 0: mud anywhere, 1: mud only decided by height
			PatchSize = 3, -- studs across a noise patch
			Threshold = 0.55, -- higher means less mud
		},
		WashedAt = 0.98, -- fraction of the starting dirt removed
		ResetDelay = 5, -- seconds from washed to dirty again
		UpdatesPerSecond = 10,
	},
}
