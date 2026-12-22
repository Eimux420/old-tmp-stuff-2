--!strict

--[[
	How a system tells others that something happened, such as a stove that was
	lit. The system keeps the signal on its service and fires it. Others listen
	there and never touch its folder:

		HomeServerService.StoveLit:Connect(function(farmId: string) ... end)

	Only one side hears it. What happens on the server reaches a player's
	device through Net, a tag or an attribute.
]]
local Module = {}

export type Signal<T...> = {
	-- Calls listener every time from now on. Returns what stops it.
	Connect: (self: Signal<T...>, listener: (T...) -> ()) -> () -> (),
	-- Tells every listener, in the order they came. Each runs until it is done
	-- or waits, and an error in one does not reach the others.
	Fire: (self: Signal<T...>, T...) -> (),
}

type Listener = { Hear: (...any) -> (), IsGone: boolean }

function Module.new<T...>(): Signal<T...>
	local listeners: { Listener } = {}
	local signal = {}

	function signal.Connect(_self: any, hear: (...any) -> ()): () -> ()
		local listener = { Hear = hear, IsGone = false }
		table.insert(listeners, listener)
		return function()
			listener.IsGone = true
			local index = table.find(listeners, listener)
			if index then
				table.remove(listeners, index)
			end
		end
	end

	function signal.Fire(_self: any, ...: any)
		-- A copy, because a listener may leave or bring another while it hears.
		for _, listener in table.clone(listeners) do
			if not listener.IsGone then
				task.spawn(listener.Hear, ...)
			end
		end
	end

	return signal :: any
end

return Module
