--!strict

const CollectionService = game:GetService("CollectionService")
const ProximityPromptService = game:GetService("ProximityPromptService")

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)

const UseLooks = require("../UseLooks")
const UseSharedService = require("../UseSharedService")

const USE = UseSharedService.UseAttributes

--[[
	The uses that a device finds by itself: those the server has put on things
	in the world, and Roblox's own prompts, such as those of the seats.
]]
local Module = {}

-- Something this player can do right here.
export type Use = {
	Key: string, -- stays the same while it is about the same thing
	-- What the button floats over.
	Place: BasePart | Attachment,
	Text: string,
	-- A few more words in small.
	Note: string?,
	Look: UseLooks.Look?, -- "Action" unless it says so
	-- Studs that count against it, for one the player means less often.
	Weight: number?,
	-- Whether it works with something in the hands too.
	WithFullHands: boolean?,
	-- Seconds that the button has to stay down before Press, or nil for a tap.
	Hold: number?,
	Press: () -> (),
	LetGo: (() -> ())?,
}

-- The prompts in reach and on the screen, each with a key of its own.
const prompts: { [ProximityPrompt]: string? } = {}
local promptCount = 0

local function textOf(thing: Instance, name: string): string?
	local value = thing:GetAttribute(name)
	return if typeof(value) == "string" and value ~= "" then value else nil
end

local function secondsOf(thing: Instance): number?
	local value = thing:GetAttribute(USE.Hold)
	return if typeof(value) == "number" then value else nil
end

--[[
	What the server lets a player at this place use.
]]
function Module.ofServer(from: Vector3): { Use }
	local uses: { Use } = {}
	for _, thing in CollectionService:GetTagged(UseSharedService.Tag) do
		local id, text = textOf(thing, USE.Id), textOf(thing, USE.Text)
		if not (id and text and (thing:IsA("BasePart") or thing:IsA("Attachment"))) then
			continue
		end
		local reach = thing:GetAttribute(USE.Reach)
		local most = if typeof(reach) == "number" then reach else UseSharedService.Reach
		if not UseSharedService.isInReach(thing, from, most) then
			continue
		end
		table.insert(uses, {
			Key = `use:{id}`,
			Place = thing,
			Text = text,
			Note = textOf(thing, USE.Note),
			WithFullHands = thing:GetAttribute(USE.WithFullHands) == true,
			Hold = secondsOf(thing),
			Press = function()
				NetClientService:Fire("Interact", id)
			end,
		})
	end
	return uses
end

--[[
	The prompts that Roblox would show now. Pressing one is the same for the
	server as if the player had pressed its own key.
]]
function Module.ofPrompts(): { Use }
	local uses: { Use } = {}
	for prompt, key in prompts do
		local place = prompt.Parent
		if key == nil or place == nil then
			continue
		end
		if not (place:IsA("BasePart") or place:IsA("Attachment")) then
			continue
		end
		table.insert(uses, {
			Key = key,
			Place = place,
			Text = prompt.ActionText,
			Note = if prompt.ObjectText ~= "" then prompt.ObjectText else nil,
			Press = function()
				prompt:InputHoldBegin()
			end,
			LetGo = function()
				prompt:InputHoldEnd()
			end,
		})
	end
	return uses
end

--[[
	Hears of the prompts from now on, and calls changed when one comes or goes.
]]
function Module.watchPrompts(changed: () -> ())
	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
		promptCount += 1
		prompts[prompt] = `prompt:{promptCount}`
		changed()
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
		prompts[prompt] = nil
		changed()
	end)
end

return Module
