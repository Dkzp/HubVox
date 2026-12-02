local Scope = require(script.Parent.Core.Scope)
local Model = require(script.Parent.Core.Model)
local Registry = require(script.Parent.Core.Registry)
local Compatibility = require(script.Parent.Core.Compatibility)
local Window = require(script.Parent.UI.Window)
local C = require(script.Parent.UI.Components)
local Theme = require(script.Parent.UI.Theme)
local Storage = require(script.Parent.Core.Storage)

local Main = {}
local App = {}
App.__index = App
local rootName = "VoxSeasHubJournal"
local current
App.version = "2.0.0"

function App:persist()
	if not self.storage or not self.storage.enabled then return end
	if self.saveTask then task.cancel(self.saveTask) end
	self.saveTask = task.delay(0.4,function()
		self.saveTask = nil
		local ok = self.storage:save(self.model)
		if not ok and self.scope.alive then
			self.window:notice(self:t("Falha ao salvar. Os dados continuam nesta sessão.","Save failed. Data remains in this session."),true)
		end
	end)
end

function App:favorite(id)
	if self.model.saved[id] then self.model.saved[id]=nil else
		self.model.favoriteSequence+=1
		self.model.saved[id]=self.model.favoriteSequence
	end
	self:persist()
	self:render(true)
end

function App:openEntry(id)
	self.detail = id
	self:render(false)
end

function App:t(pt, en)
	return if self.model.config.language == "en" then en else pt
end

function App:accent()
	return Theme.accents[self.model.config.accent]
end

function App:choice(key, default)
	return self.model.choices[self.tab .. "/" .. key] or default
end

function App:choose(key, value)
	self.model.choices[self.tab .. "/" .. key] = value
	self:render(true)
end

function App:issue(area, err)
	self.model:diagnose(area)
	warn("[Vox Seas Hub]",area,err)
end

function App:guard(action)
	return function(...)
		if not self.scope.alive then return end
		local tab = self.tab
		local ok, err = pcall(action,...)
		if not ok then
			self:issue(tab,err)
			self.status[tab] = "error"
			self.window:notice(self:t("Falha nesta aba. Reabra para tentar novamente.","Tab error. Reopen to retry."),true)
		end
	end
end

function App:snapshot()
	local data, ok = Compatibility.snapshot(self.env,self.readProfile)
	if not ok and not self.profileFailed then self:issue("profile","snapshot unavailable") end
	self.profileFailed = not ok
	return data
end

function App:submit(ok)
	if not ok then
		self.window:notice(self:t("Confira o valor, o limite e o saldo disponível.","Check the value, limit and remaining balance."),true)
		return
	end
	self:persist()
	self:render(true)
	self.window:notice(self:t("Registrado nesta sessão.","Recorded for this session."))
end

function App:setting(key, value)
	if self.model:setting(key,value) then self:persist() self:render(true) end
end

function App:clearPage()
	if self.window then self.window.keyboard:clear() end
	if self.pageScope then self.pageScope:close() self.pageScope = nil end
end

function App:page()
	local scope = Scope.new()
	self.pageScope = scope
	local frame = C.make("Frame",self.window.page,{Name = self.tab, Size = UDim2.new(1,-4,0,0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1})
	scope:add(function() frame:Destroy() end)
	C.stack(frame,7)
	return C.new(frame,scope,self)
end

function App:render(keepScroll)
	self:clearPage()
	if not self.scope.alive or self.minimized then return end
	local scroll = if keepScroll then self.window.page.CanvasPosition else Vector2.zero
	self.window:sync()
	self.window.header.Text ..= " · …"
	local ui = self:page()
	local id = self.tab
	local ok, err = pcall(function()
		if self.detail then
			require(script.Parent.Modules.Database).detail(self,ui,self.detail)
			return
		end
		local render = self.cache[id] or self.loader(id)
		assert(type(render) == "function","Invalid renderer")
		self.cache[id] = render
		self.status[id] = "ready"
		render(self,ui)
	end)
	if not ok then
		self:issue(id,err)
		self.status[id] = "error"
		self.cache[id] = nil
		self:clearPage()
		ui = self:page()
		ui:card(self:t("Aba indisponível","Tab unavailable"),self:t("Consulte a saída de diagnóstico do Studio.","See Studio Output for diagnostics."))
		ui:button(self:t("Tentar novamente","Retry"),function() self:render() end)
	end
	self.window.page.CanvasPosition = scroll
	self.window:sync()
end

function App:navigate(id)
	if self.status[id] == nil or not self.scope.alive then return false end
	self.window:cancelNotice()
	self.detail = nil
	self.tab = id
	self:render(false)
	self.window:animate()
	return true
end

function App:minimize(value)
	if not self.scope.alive or value == self.minimized then return end
	self.minimized = value
	self.window.shell.Visible = not value
	self.window.float.Visible = value
	self.window:cancelNotice()
	self:render(false)
end

function App:stop()
	if not self.scope.alive or self.stopping then return end
	self.stopping = true
	if self.saveTask then task.cancel(self.saveTask) self.saveTask=nil end
	if self.storage then self.storage:save(self.model) end
	self:clearPage()
	self.scope:close()
	table.clear(self.cache)
	if current == self then current = nil end
end

function Main.start(options)
	if current and current.scope.alive then return current, "active" end
	options = options or {}
	if type(options) ~= "table" then return nil,"Expected options table" end
	local ok, env = pcall(function()
		return options.env or Compatibility.connect(function(name) return game:GetService(name) end)
	end)
	if not ok then return nil,tostring(env) end
	if type(env) ~= "table" or not (env.gui and env.run and env.input and env.player and type(env.clock) == "function") then
		return nil,"Missing client dependency"
	end
	if env.gui:FindFirstChild(rootName) then return nil,"Journal already mounted" end
	local self = setmetatable({
		env = env, scope = Scope.new(), model = Model.new(), cache = {}, status = {}, tabs = Registry.tabs,
		tab = "Dashboard", minimized = false, loader = options.loader or Registry.get,
		readProfile = options.readProfile, started = env.clock(),query="",storage=Storage.new(options.storage),
	},App)
	for _, tab in ipairs(self.tabs) do self.status[tab[1]] = "idle" end
	local mounted, err = pcall(function()
		local root = Instance.new("ScreenGui")
		self.scope:add(function() root:Destroy() end)
		root.Name = rootName
		root.ResetOnSpawn = false
		root.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		pcall(function() root.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets end)
		root.Parent = env.gui
		self.scope:listen(root.Destroying,function() self:stop() end)
		self.model = self.storage:load() or self.model
		self.window = Window.new(self,root)
		if self.storage.status=="corrupt" then
			self.window:notice(self:t("Preferências inválidas. Usando memória da sessão.","Invalid preferences. Using session memory."),true)
		end
		if env.input.TouchEnabled and not env.input.KeyboardEnabled then
			self:minimize(true)
		else
			self:navigate("Dashboard")
		end
	end)
	if not mounted then self:stop() return nil,tostring(err) end
	current = self
	return self,"started"
end

return Main
