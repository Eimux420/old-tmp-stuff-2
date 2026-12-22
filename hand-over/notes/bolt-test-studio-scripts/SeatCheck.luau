-- Plays the moments around a seat without Studio. It runs a real
-- PartClientService/init.luau with stand-ins for everything that file requires:
--   lune run SeatCheck.luau <path of init.luau>
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local version = process.args[1]
local text = fs.readFile(version):gsub("\nconst ", "\nlocal "):gsub("\tconst ", "\tlocal ")

local now = 100
local function anything(known)
	return setmetatable(known or {}, { __index = function() return function() end end })
end
local function source(value)
	return function(...)
		if select("#", ...) > 0 then value = ... end
		return value
	end
end
local function signal()
	local heard = {}
	return {
		Connect = function(_, f) table.insert(heard, f) end,
		Once = function(_, f) table.insert(heard, f) return { Disconnect = function() end } end,
		Fire = function() for _, f in heard do f() end end,
	}
end

-- The player
local prompts = { Enabled = true }
local humanoid = { Health = 100, SeatPart = nil, RootPart = { Position = Vector3 and Vector3.zero or nil } }
humanoid.RootPart.Position = setmetatable({}, {
	__sub = function() return { Magnitude = 3 } end,
})
local character = { FindFirstChildOfClass = function() return humanoid end }
humanoid.RootPart.Parent = character
local player = {
	UserId = 7,
	Character = character,
	GetAttribute = function() return "wrench" end,
	WaitForChild = function() return {} end,
}

-- The world: one wheel
local wheel = {
	Uid = "w1", Type = "wheel_steel", At = "world", Bolts = "", Root = humanoid.RootPart,
	Model = { GetAttributeChangedSignal = signal },
}
local sent = {}
local mode = source("OnFoot")
local keys = "OnFoot"
local flashes = {} -- what the prompts were switched to
local offerKind = "PickUp"

local work = { isOpen = false, closed = nil }
local mocks = {
	Bolting = { score = function() return 0 end, state = function() return "Loose" end },
	exhaustiveMatch = function() end,
	NetClientService = { Fire = function(_, name) table.insert(sent, name) end },
	SchedulerSharedService = { Every = function(_, _, _, step) mocksLook = step end },
	_ClearView = anything(),
	_Feedback = anything(),
	_Ghost = anything(),
	_Hud = anything(),
	_HudState = anything({
		Mode = mode, Title = source(""), State = source(""), Score = source(0), Tool = source("wrench"),
		Way = source("Tighten"), UndoLeft = source(0), CanLiftOff = source(false), Fits = source(0),
	}),
	_Markers = anything(),
	_Palette = { Looks = {} },
	PartConfig = { Reach = 8, Tools = {}, UndoTime = 10, FitsForSizes = 1, FitsForAll = 3 },
	_TightenAll = anything(),
	_Turning = anything(),
	_WalkView = anything(),
	_PartWorld = {
		carParts = function() return { wheel } end,
		cars = function() return {} end,
		find = function() return nil end,
		isTaken = function() return false end,
	},
	PartSharedService = anything({
		AtHands = function(_, id) return `hands:{id}` end,
		AreaOf = function() return { "wheel_fl" } end,
		SlotName = function() return "Wheel" end,
		PartName = function() return "Wheel" end,
		FitsOf = function() return 0 end,
	}),
	_Offers = {
		onFoot = function()
			return { { Key = "k", Kind = offerKind, CarPart = wheel, SlotId = "", Place = {}, Text = "", Look = "Action" } }
		end,
		carrying = function() return nil end,
		best = function(offers) return offers[1] end,
	},
	_WorkMode = {
		SetUp = function() end,
		IsOpen = function() return work.isOpen end,
		Refresh = function() return { wheel } end,
		Open = function(_, _, _, _, closed)
			work.isOpen, work.closed = true, closed
			return true
		end,
		Close = function()
			if work.isOpen then
				work.isOpen = false
				work.closed()
			end
		end,
	},
}
local actions = setmetatable({ Tools = {} }, {
	__index = function(self, name)
		local new = { Pressed = signal(), Released = signal() }
		rawset(self, name, new)
		return new
	end,
})
mocks._Inputs = {
	Actions = function() return actions end,
	SetMode = function(_, new) keys = new end,
}
mocks.PartSharedService.__index = mocks.PartSharedService

local promptProxy = setmetatable({}, {
	__index = prompts,
	__newindex = function(_, key, value)
		prompts[key] = value
		table.insert(flashes, tostring(value))
	end,
})
local services = { Players = { LocalPlayer = player }, ProximityPromptService = promptProxy }
local chunk = luau.load(luau.compile(text), {
	debugName = version,
	environment = {
		game = { GetService = function(_, name) return services[name] end },
		require = function(path)
			local name = path:match("([%w_]+)$")
			return mocks[name] or error(`no stand-in for {path}`)
		end,
		task = { spawn = function(f, ...) f(...) end },
		os = { clock = function() return now end },
		debug = { profilebegin = function() end, profileend = function() end },
		setmetatable = setmetatable, table = table, math = math, string = string,
		typeof = function(v) return type(v) end, tostring = tostring, print = print,
	},
})
local service = chunk()
service:Start()
local look = mocksLook

local function tick()
	now += 0.1
	look()
end
-- What the Kettu does when a player sits down in it, and gets out
local hadPrompts
local function sit()
	humanoid.SeatPart = {}
	hadPrompts = prompts.Enabled
	prompts.Enabled = false
end
local function getOut()
	humanoid.SeatPart = nil
	prompts.Enabled = hadPrompts
end
local function press(name)
	now += 0.5
	-- A key only reaches the action whose context is on.
	local context = ({ Use = "OnFoot", Leave = "Working", Drop = "Carrying" })[name]
	if keys == context then
		actions[name].Pressed:Fire()
	end
end
local function reset(kind, at)
	humanoid.SeatPart, humanoid.Health = nil, 100
	mocks._WorkMode.Close()
	offerKind, wheel.At = kind, at
	wheel.CarUid, wheel.SlotId = if kind == "Work" then "v1" else nil, if kind == "Work" then "wheel_fl" else nil
	prompts.Enabled = true
	now += 5
	tick()
	tick()
	table.clear(sent)
	table.clear(flashes)
end
local wrong = 0
local function want(what, got, wanted)
	local ok = got == wanted
	if not ok then wrong += 1 end
	print(`  {if ok then "ok   " else "WRONG"} {what}: {got}`)
end

print(`=== {version}`)
print("walk, sit, get out")
reset("PickUp", "world")
sit() tick()
want("keys of walking are off in the seat", keys ~= "OnFoot", true)
want("the car's own choice for prompts stays", prompts.Enabled, false)
getOut() tick()
want("mode after getting out", mode(), "OnFoot")
want("prompts after getting out", prompts.Enabled, true)

print("E again in the seat, before the next look")
reset("PickUp", "world")
sit() press("Use")
want("picks nothing up", #sent, 0)
reset("Work", "car:v1:wheel_fl")
sit() press("Use")
want("Work mode stays shut", work.isOpen, false)
tick()
want("prompts stay the car's", prompts.Enabled, false)

print("a part in the hands")
reset("PickUp", "hands:7")
want("mode", mode(), "Carrying")
want("no seat to take", prompts.Enabled, false)
wheel.At = "world" tick()
want("prompts are back after Drop", prompts.Enabled, true)

print("Work mode")
reset("Work", "car:v1:wheel_fl")
press("Use")
want("mode", mode(), "Working")
want("no seat to take", prompts.Enabled, false)
press("Leave")
want("mode right after Back", mode(), "OnFoot")
want("prompts right after Back", prompts.Enabled, true)

print("the seat comes while Work mode is open")
reset("Work", "car:v1:wheel_fl")
press("Use")
sit() table.clear(flashes) tick()
want("Work mode closes", work.isOpen, false)
want("mode is not a walking one", mode() ~= "OnFoot" and mode() ~= "Carrying", true)
want("prompts stay off for the drive", prompts.Enabled, false)
getOut() tick()
want("mode after getting out", mode(), "OnFoot")
want("prompts after getting out", prompts.Enabled, true)

print("the seat comes with a part in the hands")
reset("PickUp", "hands:7")
sit() tick()
want("mode is not a walking one", mode() ~= "OnFoot" and mode() ~= "Carrying", true)
getOut() tick()
want("still carries it outside", mode(), "Carrying")
want("no seat to take", prompts.Enabled, false)
wheel.At = "world" tick()
want("prompts are back after Drop", prompts.Enabled, true)

print("dying with a part in the hands")
reset("PickUp", "hands:7")
humanoid.Health = 0 tick()
wheel.At = "world" humanoid.Health = 100 tick()
want("mode after respawning", mode(), "OnFoot")
want("prompts after respawning", prompts.Enabled, true)
print(`{version}: {wrong} wrong`)
