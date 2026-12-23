--!strict

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JobSharedService = require("./JobSharedService")

const source = Vide.source

--[[
	What this player's device knows of their letters. The server tells it.
]]
local Module = {}

-- The numbers of the houses that still wait, or nil without letters. All are
-- posted when it is empty, and then the pay is on its way.
Module.Left = source(nil :: { number }?)
-- When the pay comes, on os.clock, or nil while letters are left.
Module.PayAt = source(nil :: number?)

--[[
	Asks the server to post the letter for a house.
]]
function Module:Post(house: number)
	NetClientService:Fire("Job", JobSharedService.Letters, JobSharedService.postAction(house))
end

function Module:Init()
	NetClientService:Listen("Delta", function(name: string, left: { number }?, seconds: number?)
		if name == JobSharedService.LettersMessage then
			Module.Left(left)
			Module.PayAt(if seconds then os.clock() + seconds else nil)
		end
	end)
end

return Module
