--!strict

const CollectionService = game:GetService("CollectionService")

--[[
	Calls add for every part with this tag that is on this device, now and later,
	and what add gave back when the part goes away again.
]]
local function followTag(tag: string, add: (part: BasePart) -> (() -> ())?)
	const cleaners: { [Instance]: (() -> ())? } = {}

	local function onAdded(part: Instance)
		if part:IsA("BasePart") then
			cleaners[part] = add(part)
		end
	end

	CollectionService:GetInstanceAddedSignal(tag):Connect(onAdded)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(part: Instance)
		local clean = cleaners[part]
		cleaners[part] = nil
		if clean then
			clean()
		end
	end)
	for _, part in CollectionService:GetTagged(tag) do
		onAdded(part)
	end
end

return followTag
