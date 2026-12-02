-- A scope owns connections, instances and cancellations for one lifetime.
local Scope = {}
Scope.__index = Scope

function Scope.new()
	return setmetatable({ alive = true, cleanups = {} }, Scope)
end

function Scope:add(cleanup)
	if self.alive then
		table.insert(self.cleanups, cleanup)
	else
		cleanup()
	end
end

function Scope:listen(signal, handler)
	local connection = signal:Connect(handler)
	self:add(function() connection:Disconnect() end)
	return connection
end

function Scope:close()
	if not self.alive then return end
	self.alive = false
	for i = #self.cleanups, 1, -1 do
		local ok, err = pcall(self.cleanups[i])
		if not ok then warn("[Vox Seas Hub] cleanup", err) end
	end
	table.clear(self.cleanups)
end

return Scope
