local loaded, Main = pcall(function() return require(script.Parent.Main) end)
if not loaded then
	warn("[Vox Seas Hub] Core unavailable", Main)
	return
end
local hub, result = Main.start()
if not hub then
	warn("[Vox Seas Hub]",result)
elseif result == "started" then
	local link
	link = script.Destroying:Connect(function()
		link:Disconnect()
		hub:stop()
	end)
	hub.scope:add(function() link:Disconnect() end)
end
