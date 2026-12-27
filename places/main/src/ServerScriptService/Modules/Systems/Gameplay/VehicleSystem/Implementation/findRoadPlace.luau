--!strict

const Ice =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Ice")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")

-- Studs from a car to the edge of a road that is close by (file 01, section 9.2)
const REACH = 25
-- Studs that a car's middle stays away from the edge of the road
const FROM_EDGE = 7
-- How far above the car and below it the ground can be, at a road close by and at
-- one behind the hills
type Span = { Above: number, Below: number }
const CLOSE: Span = { Above = 14, Below = 40 }
const FAR: Span = { Above = 200, Below = 200 }
-- So many places on the roads further away are tried, this many studs from each
-- other. The next one is for a car with a lake before the nearest one.
const FAR_PLACES, FAR_APART = 12, 80
-- Studs between two looks for ice on the way to the road
const ICE_STEP = 4
-- The room that has to be free, over the bumps of the road
const ROOM = Vector3.new(8, 6, 18)
const ROOM_MIDDLE = Vector3.new(0, 5, 0)
-- Studs before and behind the car's middle where the road has to be as high, but
-- for this many studs. The longest car is 16.
const LENGTH_LOOK = 10
const MOST_STEP = 3
-- Where on the road the car can stand if something is in the way, in studs
const ALONG = { 0, 20, -20 }

-- The car and everybody who sits in it
local function getOwn(model: Model): { Instance }
	local own: { Instance } = { model }
	for _, seat in model:GetChildren() do
		local occupant = if seat:IsA("Seat") then seat.Occupant else nil
		if occupant and occupant.Parent then
			table.insert(own, occupant.Parent)
		end
	end
	return own
end

local function newParams(own: { Instance }): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = own
	params.RespectCanCollide = true
	return params
end

local function findGround(place: Vector3, params: RaycastParams, span: Span): RaycastResult?
	return workspace:Raycast(
		place + span.Above * Vector3.yAxis,
		-(span.Above + span.Below) * Vector3.yAxis,
		params
	)
end

-- Whether a lake lies between the two places, or under one of them.
local function isAcrossIce(from: Vector3, to: Vector3, params: RaycastParams, span: Span): boolean
	local steps = math.ceil((to - from).Magnitude / ICE_STEP)
	for step = 0, steps do
		local hit = findGround(from:Lerp(to, step / math.max(steps, 1)), params, span)
		if hit and hit.Instance:HasTag(Ice.Tag) then
			return true
		end
	end
	return false
end

-- The ground there, or nil where the car would stand on something: a rock or
-- another car is higher than the road before it and behind it.
local function findRoad(place: Vector3, ahead: Vector3, params: RaycastParams, span: Span): Vector3?
	local middle = findGround(place, params, span)
	if middle == nil then
		return nil
	end
	for _, along in { -LENGTH_LOOK, LENGTH_LOOK } do
		local tip = findGround(place + along * ahead, params, span)
		if tip == nil or math.abs(tip.Position.Y - middle.Position.Y) > MOST_STEP then
			return nil
		end
	end
	return middle.Position
end

local function isFree(frame: CFrame, own: { Instance }): boolean
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = own
	params.RespectCanCollide = true
	for _, part in workspace:GetPartBoundsInBox(frame + ROOM_MIDDLE, ROOM, params) do
		if not part:IsA("Terrain") then
			return false
		end
	end
	return true
end

-- Where on the road around a spot the car can stand, or nil
local function findPlaceAt(
	spot: Roads.Spot,
	model: Model,
	own: { Instance },
	params: RaycastParams,
	span: Span
): CFrame?
	local pivot = model:GetPivot()
	local from = pivot.Position
	local aside = (Vector2.new(from.X, from.Z) - spot.Place).Unit
	local middle = spot.Place + math.max(spot.Piece.Width / 2 - FROM_EDGE, 0) * aside
	local way = Vector3.new(spot.Way.X, 0, spot.Way.Y)
	local ahead = if way:Dot(pivot.LookVector) < 0 then -way else way
	for _, along in ALONG do
		local flatPlace = middle + along * spot.Way
		local place = Vector3.new(flatPlace.X, from.Y, flatPlace.Y)
		local ground = findRoad(place, ahead, params, span)
		if ground == nil or isAcrossIce(from, place, params, span) then
			continue
		end
		local frame = CFrame.lookAlong(ground, ahead)
		if isFree(frame, own) then
			return frame
		end
	end
	return nil
end

--[[
	Where on the nearest road a stuck car can stand, on the ground and with its nose
	along the road. A car in the forest can be far from every road, and it hangs on
	a tree there, so no road is too far. Nil for a car that is on a road already, and
	for one that would come across a lake to each of the roads around it.
]]
local function findRoadPlace(model: Model): CFrame?
	local from = model:GetPivot().Position
	local flat = Vector2.new(from.X, from.Z)
	local own = getOwn(model)
	local params = newParams(own)
	local close = Roads.find(flat, REACH)
	if close then
		if close.Off <= close.Piece.Width / 2 then
			return nil
		end
		local place = findPlaceAt(close, model, own, params, CLOSE)
		if place then
			return place
		end
	end
	for _, spot in Roads.getNearest(flat, FAR_PLACES, FAR_APART) do
		local place = findPlaceAt(spot, model, own, params, FAR)
		if place then
			return place
		end
	end
	return nil
end

return findRoadPlace
