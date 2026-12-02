local C = require(script.Parent.Components)
local Theme = require(script.Parent.Theme)
local Layout = require(script.Parent.Layout)
local Keyboard = require(script.Parent.Keyboard)
local Window = {}
Window.__index = Window
local make = C.make
local offset = UDim2.fromOffset

local function scroller(parent)
	local o = make("ScrollingFrame",parent,{BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
		ScrollBarImageColor3 = Theme.muted, ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.fromOffset(0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y})
	C.padding(o,4,4)
	C.stack(o,6)
	return o
end

function Window.new(app, root)
	local self = setmetatable({app = app, navButtons = {}, drawer = false, compact = false},Window)
	local scope = app.scope
	self.keyboard = Keyboard.new()
	scope:add(function() self.keyboard:clear() end)
	self.safe = make("Frame",root,{Size = UDim2.fromScale(1,1), BackgroundTransparency = 1})
	self.shell = make("Frame",self.safe,{Name = "Journal", BackgroundColor3 = Theme.sea,
		BorderSizePixel = 0, ClipsDescendants = true, Active = true})
	C.round(self.shell,12)
	pcall(function()
		make("UIGradient",self.shell,{Color=ColorSequence.new(Theme.sea,Theme.deck),Rotation=35})
	end)
	self.scale = make("UIScale",self.shell)
	self.stroke = make("UIStroke",self.shell,{Thickness = 1, Color = Theme.brass, Transparency = 0.35})
	local top = make("Frame",self.shell,{Size = UDim2.new(1,0,0,48), BackgroundColor3 = Theme.deck, BorderSizePixel = 0})
	self.menu = C.control(top,"☰")
	self.menu.Size = offset(44,42)
	self.menu.Position = offset(3,3)
	local title = C.label(top,"Vox Seas Hub",20,Theme.brass)
	self.title = title
	title.Font = Enum.Font.GothamBold
	title.AutomaticSize = Enum.AutomaticSize.None
	title.Size = UDim2.new(1,-150,0,26)
	title.TextSize = 16
	title.Position = offset(54,0)
	title.Active = true
	local subtitle=C.label(top,"COMPANION  ·  "..app.version,10,Theme.muted)
	subtitle.AutomaticSize=Enum.AutomaticSize.None
	subtitle.Size=UDim2.new(1,-150,0,18)
	subtitle.Position=offset(54,27)
	local minimize = C.control(top,"−")
	minimize.AnchorPoint = Vector2.new(1,0)
	minimize.Position = UDim2.new(1,-50,0,3)
	minimize.Size = offset(44,42)
	local close=C.control(top,"×")
	close.AnchorPoint=Vector2.new(1,0)
	close.Position=UDim2.new(1,-4,0,3)
	close.Size=offset(44,42)
	local closing=false
	self.keyboard:bind(scope,close,app:guard(function()
		if closing then app:stop() else
			closing=true
			close.Text="?"
			self:notice(app:t("Toque novamente em ? para fechar o Hub.","Press ? again to close the Hub."),true)
		end
	end))
	self.search=make("TextBox",self.shell,{Name="GlobalSearch",Size=UDim2.new(1,-24,0,44),Position=offset(12,56),
		ClearTextOnFocus=false,Text="",PlaceholderText="Pesquisar em todo o catálogo",
		Font=Enum.Font.Gotham,TextSize=14,TextColor3=Theme.ink,PlaceholderColor3=Theme.muted,
		TextXAlignment=Enum.TextXAlignment.Left,BackgroundColor3=Theme.card,BorderSizePixel=0})
	C.round(self.search,8)
	C.padding(self.search,12,0)
	local searchTask
	scope:listen(self.search:GetPropertyChangedSignal("Text"),function()
		if searchTask then task.cancel(searchTask) end
		searchTask=task.delay(0.12,app:guard(function()
			searchTask=nil
			app.query=string.sub(self.search.Text,1,120)
			local target=if app.tab=="Favorites" then "Favorites" else "Database"
			if app.tab~="Database" and app.tab~="Favorites" then
				app.model.choices["Database/dbCategory"]="all"
				app.model.choices["Database/dbRarity"]="all"
				app.model.choices["Database/dbObtained"]="all"
			end
			app.model.choices[target.."/dbPage"]=1
			self.drawer=false
			app:navigate(target)
		end))
	end)
	scope:add(function() if searchTask then task.cancel(searchTask) end end)
	self.float = C.control(self.safe,"⚓")
	self.float.Name = "Restore"
	self.float.TextSize = 23
	self.float.Size = offset(48,48)
	self.float.AnchorPoint = Vector2.new(1,0.5)
	self.float.Position = UDim2.new(1,-8,0.5,0)
	self.float.Visible = false
	self.nav = scroller(self.shell)
	self.nav.Name = "Navigation"
	self.nav.Position = offset(6,108)
	self.header = C.label(self.shell,"",18,Theme.ink)
	self.header.Font = Enum.Font.GothamBold
	self.header.AutomaticSize = Enum.AutomaticSize.None
	self.page = scroller(self.shell)
	self.page.Name = "Page"
	self.toast = C.label(self.safe,"",15,Theme.ink)
	self.toast.BackgroundColor3 = Theme.card
	self.toast.BackgroundTransparency = 0
	self.toast.AnchorPoint = Vector2.new(0.5,0)
	self.toast.Position = UDim2.new(0.5,0,0,3)
	self.toast.Size = UDim2.new(0.88,0,0,36)
	self.toast.TextXAlignment = Enum.TextXAlignment.Center
	self.toast.Visible = false
	self.toast.ZIndex = 5
	C.round(self.toast)

	for i, entry in ipairs(app.tabs) do
		local b = C.control(self.nav, entry[1])
		b.Name = entry[1]
		b.LayoutOrder = i
		self.navButtons[entry[1]] = b
		self.keyboard:bind(scope,b,app:guard(function()
			self.drawer = false
			app:navigate(entry[1])
		end))
	end
	self.keyboard:bind(scope,minimize, function() app:minimize(true) end)
	self.keyboard:bind(scope,self.float, function() app:minimize(false) end)
	self.keyboard:bind(scope,self.menu, function()
		if self.compact then
			self.keyboard:clear()
			self.drawer = not self.drawer
			self:layout()
		end
	end)
	local drag, start, origin
	scope:listen(title.InputBegan, function(i)
		if drag or (i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1) then return end
		drag, start, origin = i, i.Position, Vector2.new(self.x,self.y)
	end)
	scope:listen(app.env.input.InputChanged,function(i)
		if not drag or (i ~= drag and (drag.UserInputType ~= Enum.UserInputType.MouseButton1 or i.UserInputType ~= Enum.UserInputType.MouseMovement)) then return end
		self.x = origin.X + i.Position.X-start.X
		self.y = origin.Y + i.Position.Y-start.Y
		self:layout()
	end)
	scope:listen(app.env.input.InputEnded,function(i) if i == drag then drag = nil end end)
	scope:listen(app.env.input.InputBegan,app:guard(function(i,processed)
		if processed or app.env.input:GetFocusedTextBox() then return end
		if i.KeyCode == Enum.KeyCode.F6 then
			self.keyboard:advance(self,app.env.input:IsKeyDown(Enum.KeyCode.LeftShift))
		elseif i.KeyCode == Enum.KeyCode.Return then self.keyboard:activate() end
		if i.KeyCode == Enum.KeyCode.RightShift then app:minimize(not app.minimized) end
		if not app.minimized and (i.KeyCode == Enum.KeyCode.LeftBracket or i.KeyCode == Enum.KeyCode.RightBracket) then
			local step = if i.KeyCode == Enum.KeyCode.RightBracket then 1 else -1
			for ix, entry in ipairs(app.tabs) do
				if entry[1] == app.tab then
					self.drawer = false
					app:navigate(app.tabs[(ix-1+step)%#app.tabs+1][1])
					break
				end
			end
		end
	end))
	scope:listen(self.safe:GetPropertyChangedSignal("AbsoluteSize"),function() self:layout() end)
	scope:add(function()
		self:cancelNotice()
		if self.animation then self.animation:Cancel() self.animation:Destroy() end
		if self.pageAnimation then self.pageAnimation:Cancel() self.pageAnimation:Destroy() end
	end)
	self:layout()
	return self
end

function Window:layout()
	if self.pageAnimation then self.pageAnimation:Cancel() self.pageAnimation:Destroy() self.pageAnimation=nil end
	local view = self.safe.AbsoluteSize
	if view.X < 1 or view.Y < 1 then return end
	local config = self.app.model.config
	local w,h,s,compact = Layout.fit(view.X,view.Y,config.scale)
	self.compact = compact
	self.title.Text=if compact then "Vox Seas" else "Vox Seas Hub"
	self.scale.Scale = s
	self.shell.Size = offset(w,h)
	self.shell.BackgroundTransparency = config.transparency/100
	self.x,self.y = Layout.position(self.x or (view.X-w*s)/2,self.y or (view.Y-h*s)/2,view.X,view.Y,w*s,h*s)
	self.shell.Position = offset(self.x,self.y)
	self.menu.Visible = compact
	local navWidth = if compact then w-12 else 158
	self.nav.Size = UDim2.new(0,navWidth,1,-116)
	self.nav.Visible = not compact or self.drawer
	local left = if compact then 8 else navWidth+18
	self.header.Position = offset(left+4,105)
	self.header.Size = UDim2.new(1,-left-12,0,28)
	self.page.Position = offset(left,137)
	self.page.Size = UDim2.new(1,-left-8,1,-145)
	self.page.Visible = not (compact and self.drawer)
	self.header.Visible = self.page.Visible
end

function Window:sync()
	self.search.PlaceholderText=self.app:t("Pesquisar em todo o catálogo","Search the entire catalog")
	for _, entry in ipairs(self.app.tabs) do
		local id = entry[1]
		local button = self.navButtons[id]
		button.Text = self.app:t(entry[2],entry[3])
		button.BackgroundColor3 = if id == self.app.tab then self.app:accent() else Theme.deck
		button.TextColor3 = if id == self.app.tab then Theme.sea else Theme.ink
		if id == self.app.tab then self.header.Text = button.Text end
	end
	self:layout()
end

function Window:animate()
	if self.animation then self.animation:Cancel() self.animation:Destroy() self.animation = nil end
	self.stroke.Transparency = 0.35
	if self.app.model.config.economy or not self.app.model.config.animations or not self.app.env.tween then return end
	self.stroke.Transparency = 0.92
	local destination=self.page.Position
	local ok=pcall(function()
		self.animation = self.app.env.tween:Create(self.stroke,TweenInfo.new(0.22),{Transparency = 0.35})
		self.animation:Play()
		self.page.Position=UDim2.new(destination.X.Scale,destination.X.Offset,destination.Y.Scale,destination.Y.Offset+6)
		self.pageAnimation=self.app.env.tween:Create(self.page,TweenInfo.new(0.16),{Position=destination})
		self.pageAnimation:Play()
	end)
	if not ok then
		if self.animation then self.animation:Cancel() self.animation:Destroy() self.animation=nil end
		if self.pageAnimation then self.pageAnimation:Cancel() self.pageAnimation:Destroy() self.pageAnimation=nil end
		self.stroke.Transparency=0.35
		self.page.Position=destination
	end
end

function Window:cancelNotice()
	if self.noticeTask then task.cancel(self.noticeTask) self.noticeTask = nil end
	self.toast.Visible = false
end

function Window:notice(message, force)
	self:cancelNotice()
	if self.app.model.config.quiet and not force then return end
	self.toast.Text = message
	self.toast.Visible = true
	self.noticeTask = task.delay(2.5,function()
		self.noticeTask = nil
		self.toast.Visible = false
	end)
end

return Window
