--!strict

--[[
	Where the finished parts go that are built into a Kettu, and the model of each,
	by its slot. In studs from the ground under the middle of the car, with
	its nose to -Z. The numbers are the model maker's (assets/models/upload/
	points.json), and a spec holds them against it.
]]
local Module = {}

export type Place = { Model: string, At: CFrame }

const Places: { [string]: Place? } = {
	axle = { Model = "axle_rear", At = CFrame.new(0, 1.036, 4.286) },
	bumper_f = { Model = "bumper_front", At = CFrame.new(0, 1.19, -6.665) },
	bumper_r = { Model = "bumper_rear", At = CFrame.new(0, 1.19, 7.352) },
	bonnet = { Model = "bonnet_steel", At = CFrame.new(0, 3.22, -2.26) },
	brakes_r = { Model = "brakes_rear", At = CFrame.new(0, 1.036, 4.286) },
	dash = { Model = "dash", At = CFrame.new(0, 2.68, -2.09) },
	door_l = { Model = "door_l", At = CFrame.new(-2.8, 2, -1.97) },
	door_r = { Model = "door_r", At = CFrame.new(2.8, 2, -1.97) },
	headlights = { Model = "headlights", At = CFrame.new(0, 2.17, -6.48) },
	heater = { Model = "heater", At = CFrame.new(0, 2, -2.215) },
	rack = { Model = "rack", At = CFrame.new(0, 0.78, -4.12) },
	rearlights = { Model = "rearlights", At = CFrame.new(0, 2.25, 7.302) },
	seat_d = { Model = "seat_front", At = CFrame.new(-1.38, 0.8, 0.3) },
	seat_p = { Model = "seat_front_r", At = CFrame.new(1.38, 0.8, 0.3) },
	seat_r = { Model = "seat_rear", At = CFrame.new(0, 0.965, 3) },
	wheel_steer = { Model = "wheel_steer", At = CFrame.new(-1.38, 2.47, -0.85) },
	windscreen = { Model = "windscreen", At = CFrame.new(0, 3.22, -1.953) },
}
Module.Places = Places

-- The four stacks of wood that it stands on
Module.Stands = {
	CFrame.new(-2.2, 0, -2.35),
	CFrame.new(2.2, 0, -2.35),
	CFrame.new(-2.2, 0, 2.35),
	CFrame.new(2.2, 0, 2.35),
}

return Module
