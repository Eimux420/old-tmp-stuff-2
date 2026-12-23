--!strict

const DoorServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorServerService"
)
const buildHouse = require("../buildHouse")
const buildLeaf = require("./buildLeaf")

type Leaf = buildHouse.Leaf

export type Door = {
	FarmId: string,
	-- "House" or "Barn"
	Name: string,
	-- One leaf, or two that open together
	Leaves: { Leaf },
	Colour: Color3,
	-- Seconds until it shuts by itself, or nil for as long as other doors take
	ShutAfter: number?,
}

--[[
	Hangs a door into a building of a farm. Its id is the farm's and its name,
	such as "4ldqpds:Barn".
]]
local function addDoor(building: Model, place: CFrame, door: Door)
	local leaves: { BasePart } = {}
	for _, leaf in door.Leaves do
		table.insert(leaves, buildLeaf(building, place, leaf, door.Colour))
	end
	DoorServerService:Add({
		Id = `{door.FarmId}:{door.Name}`,
		Leaves = leaves,
		FarmId = door.FarmId,
		ShutAfter = door.ShutAfter,
	})
end

return addDoor
