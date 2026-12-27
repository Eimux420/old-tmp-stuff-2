--!strict

-- A farm as schema 1 saved it: every drawer, all 55 parts of the Kettu, and each kind
-- of place that a thing can be in.
return [[
{
	"schema": 1,
	"player": {
		"money": {"cash":1234.5},
		"needs": {"warmth":71.5,"hunger":42.25,"played":3605},
		"backpack": {"places":[{"id":"rye_bread","left":3},{"id":"coffee_cup","left":1}]},
		"knowhow": {"wheel_steel":4,"battery_std":1},
		"jobs": {"starter":{"n":1,"back":1797990000}},
		"engine": {"hasStarted":true}
	},
	"farms": {
		"main": {
			"ids": {"made":136},
			"story": {"note":"parts","facts":{"stove":true,"wheel_fl":true,"food":true,"bought_battery_std":true,"letters":true}},
			"parts": [
				{"u":"4ldqpds.29","t":"block_1300","at":"stand:4ldqpds.stand:block","b":"583","c":4.48,"x":{"fp":1}},
				{"u":"4ldqpds.2a","t":"pistons_1300","at":"box:4ldqpds.seats","c":76.07,"q":0,"x":{"crk":1}},
				{"u":"4ldqpds.2b","t":"cam_stock","at":"lost","c":89.51,"q":2},
				{"u":"4ldqpds.2c","t":"oilpump","at":"stand:4ldqpds.stand:oilpump","b":"333","c":18.87,"q":2},
				{"u":"4ldqpds.2d","t":"oilpan","at":"cargo:4ldqpds.2:1","c":46.24,"q":0,"x":{"crk":1,"dirt":74.22,"oil":3.45}},
				{"u":"4ldqpds.2e","t":"headgasket","at":"box:4ldqpds.seats","c":72.63,"q":0},
				{"u":"4ldqpds.2f","t":"head_1300","at":"lost","c":44.5,"x":{"crk":1}},
				{"u":"4ldqpds.2g","t":"valvecover","at":"box:4ldqpds.motor","c":70.05,"q":2,"x":{"crk":1}},
				{"u":"4ldqpds.2h","t":"carb_single","at":"world","c":95.05,"q":0,"x":{"air":61.21,"crk":1,"mix":14.59},"p":[37.32,4,-39.5]},
				{"u":"4ldqpds.2i","t":"exmani_stock","at":"cargo:4ldqpds.2:4","c":93.16,"q":0},
				{"u":"4ldqpds.2j","t":"exhaust_stock","at":"ground","c":18.91,"q":0,"p":[1522.5,9.25,-2962.75]},
				{"u":"4ldqpds.2k","t":"dist_stock","at":"world","c":7.94,"q":2,"x":{"pl":1,"tim":8.96},"p":[17.25,3.17,-4.05]},
				{"u":"4ldqpds.2l","t":"plugs","at":"world","c":13.97,"q":0,"p":[-29.15,1.55,11.63]},
				{"u":"4ldqpds.2m","t":"clutch_stock","at":"box:4ldqpds.body","c":67.47},
				{"u":"4ldqpds.2n","t":"gearbox_4","at":"ground","c":6.09,"q":0,"x":{"gox":0.82},"p":[1523.5,9.25,-2963.75,135]},
				{"u":"4ldqpds.2o","t":"driveshaft","at":"car:4ldqpds.1:driveshaft","b":"4556","c":35.32,"q":0,"x":{"crk":1}},
				{"u":"4ldqpds.2p","t":"axle_rear","at":"car:4ldqpds.1:axle","b":"1414","c":94.05,"q":2,"x":{"fd":3.7,"gox":0.93,"qc":1}},
				{"u":"4ldqpds.2q","t":"fuelpump","at":"box:4ldqpds.body","c":68.25,"q":2,"x":{"crk":1}},
				{"u":"4ldqpds.2r","t":"fuellines","at":"box:4ldqpds.body","c":8.77,"x":{"crk":1}},
				{"u":"4ldqpds.2s","t":"tank_40","at":"car:4ldqpds.1:tank","b":"7586","c":98.32,"q":0,"x":{"crk":1,"fuel":21.37}},
				{"u":"4ldqpds.2t","t":"waterpump","at":"stand:4ldqpds.stand:waterpump","b":"3157","c":51.8,"q":0},
				{"u":"4ldqpds.2u","t":"thermostat","at":"box:4ldqpds.motor","c":77.92,"q":0},
				{"u":"4ldqpds.2v","t":"radiator","at":"lost","c":49.28,"q":2,"x":{"af":85.88,"cool":1.21}},
				{"u":"4ldqpds.2w","t":"heater","at":"box:4ldqpds.motor","c":78.24,"q":0},
				{"u":"4ldqpds.2x","t":"battery_std","at":"car:4ldqpds.1:battery","b":"586","c":12.67,"x":{"chg":19.19}},
				{"u":"4ldqpds.2y","t":"loom","at":"lost","c":15.76,"x":{"crk":1}},
				{"u":"4ldqpds.2z","t":"starter","at":"lost","c":98.02,"q":2,"x":{"pl":1}},
				{"u":"4ldqpds.30","t":"alternator","at":"car:4ldqpds.1:alternator","b":"25","c":63.91,"q":2,"x":{"belt":80.54,"crk":1}},
				{"u":"4ldqpds.31","t":"headlights","at":"lost","c":41.9,"q":0,"x":{"crk":1,"out":2,"pl":1}},
				{"u":"4ldqpds.32","t":"rearlights","at":"lost","c":98.44,"q":0,"x":{"out":1,"pl":1}},
				{"u":"4ldqpds.33","t":"wipers","at":"car:4ldqpds.1:wipers","b":"78","c":11.35,"q":2,"x":{"blade":61.64,"crk":1,"pl":1,"wash":0.18,"wmix":31.24}},
				{"u":"4ldqpds.34","t":"master_cyl","at":"car:4ldqpds.1:master","b":"22","c":82.98,"q":2,"x":{"bf":44.18,"crk":1}},
				{"u":"4ldqpds.35","t":"brakelines","at":"box:4ldqpds.seats","c":13.82,"q":0,"x":{"crk":1}},
				{"u":"4ldqpds.36","t":"brakes_rear","at":"world","c":24.57,"x":{"crk":1,"shoe":69.64},"p":[-24.32,3.94,25.36]},
				{"u":"4ldqpds.37","t":"handbrake","at":"world","c":22.15,"q":2,"p":[-39.14,2.34,-3.24]},
				{"u":"4ldqpds.38","t":"corner_front","at":"car:4ldqpds.1:corner_fl","b":"31836","c":38.39,"q":0,"x":{"pads":97.03}},
				{"u":"4ldqpds.39","t":"corner_front","at":"world","c":68.54,"q":0,"x":{"crk":1,"pads":48.51},"p":[24.41,1.67,-19.15]},
				{"u":"4ldqpds.3a","t":"shocks_rear","at":"lost","c":75.86,"q":2,"x":{"crk":1}},
				{"u":"4ldqpds.3b","t":"rack","at":"world","c":77.14,"q":2,"p":[10.44,5.91,35.16]},
				{"u":"4ldqpds.3c","t":"wheel_steer","at":"car:4ldqpds.1:wheel_steer","b":"1","c":88.6,"q":2,"x":{"crk":1}},
				{"u":"4ldqpds.3d","t":"bonnet_steel","at":"car:4ldqpds.1:bonnet","b":"7308","c":46.08,"q":2,"x":{"crk":1}},
				{"u":"4ldqpds.3e","t":"door","at":"car:4ldqpds.1:door_l","b":"5208","c":77.72,"q":2},
				{"u":"4ldqpds.3f","t":"door","at":"car:4ldqpds.1:door_r","b":"8036","c":29.04,"q":2,"x":{"crk":1}},
				{"u":"4ldqpds.3g","t":"bumper_front","at":"car:4ldqpds.1:bumper_f","b":"360","c":49.71},
				{"u":"4ldqpds.3h","t":"bumper_rear","at":"car:4ldqpds.1:bumper_r","b":"02","c":42.86},
				{"u":"4ldqpds.3i","t":"windscreen","at":"car:4ldqpds.1:windscreen","c":50.01,"q":0},
				{"u":"4ldqpds.3j","t":"seat_front","at":"lost","c":32.31},
				{"u":"4ldqpds.3k","t":"seat_front","at":"car:4ldqpds.1:seat_p","b":"5678","c":59.49,"q":0,"x":{"crk":1}},
				{"u":"4ldqpds.3l","t":"seat_rear","at":"world","c":23.96,"x":{"crk":1},"p":[-13.69,1.92,19.42]},
				{"u":"4ldqpds.3m","t":"dash","at":"world","c":78.44,"p":[39.87,1.47,-28.44]},
				{"u":"4ldqpds.3n","t":"radio","at":"car:4ldqpds.1:radio","b":"20","c":54.57,"q":0,"x":{"crk":1,"pl":1}},
				{"u":"4ldqpds.3o","t":"wheel_steel","at":"box:4ldqpds.motor","c":34.27,"q":0,"x":{"bar":1.8,"chain":1,"tread":82.63,"tyre":2}},
				{"u":"4ldqpds.3p","t":"wheel_steel","at":"car:4ldqpds.1:wheel_fr","b":"6485","c":98.45,"q":0,"x":{"bar":2.2,"chain":1,"crk":1,"tread":29.94}},
				{"u":"4ldqpds.3q","t":"wheel_steel","at":"car:4ldqpds.1:wheel_rl","b":"6573","c":5.95,"x":{"bar":1.65,"chain":1,"crk":1,"tread":44.09,"tyre":3}},
				{"u":"4ldqpds.3r","t":"wheel_steel","at":"lost","c":64.62,"x":{"bar":2.08,"chain":1,"tread":15.61}}
			],
			"vehicles": [
				{"v":"4ldqpds.1","k":"kettu","x":{"blk":1,"frost":60,"odo":48211.37,"stk":11.25,"sunk":0,"te":-12.5,"tet":1797957600}},
				{"v":"4ldqpds.2","k":"van","x":{"fuel":18.4,"odo":61244.8}}
			]
		}
	}
}
]]
