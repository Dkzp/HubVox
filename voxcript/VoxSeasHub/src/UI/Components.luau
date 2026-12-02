local Theme = require(script.Parent.Theme)
local Components = {}
Components.__index = Components

function Components.make(class, parent, props)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	o.Parent = parent
	return o
end
local make = Components.make

function Components.round(o, radius)
	make("UICorner", o, {CornerRadius = UDim.new(0, radius or 7)})
end

function Components.padding(o, x, y)
	make("UIPadding", o, {PaddingLeft = UDim.new(0,x), PaddingRight = UDim.new(0,x),
		PaddingTop = UDim.new(0,y), PaddingBottom = UDim.new(0,y)})
end

function Components.stack(parent, spacing)
	return make("UIListLayout", parent, {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,spacing)})
end

function Components.label(parent, value, size, color)
	return make("TextLabel", parent, {Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = size or 14, TextColor3 = color or Theme.ink,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextWrapped = true,
		Text = value, RichText = false})
end

function Components.control(parent, value, color)
	local button = make("TextButton", parent, {Size = UDim2.new(1,0,0,44), AutoButtonColor = true,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextWrapped = true, BackgroundColor3 = color or Theme.card,
		BorderSizePixel = 0, TextColor3 = Theme.ink, Text = value})
	Components.round(button)
	return button
end

function Components.new(parent, scope, app)
	return setmetatable({parent = parent, scope = scope, app = app, order = 0}, Components)
end

function Components:place(o)
	self.order += 1
	o.LayoutOrder = self.order
	if self.app.model.config.largeText and (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) then o.TextSize += 2 end
	return o
end

function Components:section(title)
	local o = Components.label(self.parent, title, 17, Theme.brass)
	o.Font = Enum.Font.GothamBold
	return self:place(o)
end

function Components:card(title, body)
	local frame = self:place(make("Frame", self.parent, {Size = UDim2.new(1,-2,0,0),
		AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, BackgroundColor3 = Theme.deck}))
	Components.round(frame)
	Components.padding(frame,12,9)
	Components.stack(frame,4)
	local head = Components.label(frame,title,15,self.app:accent())
	head.Font = Enum.Font.GothamBold
	local detail = Components.label(frame,body,14,Theme.ink)
	detail.LayoutOrder = 1
	if self.app.model.config.largeText then head.TextSize=17 detail.TextSize=16 end
	if self.app.model.config.contrast then frame.BackgroundColor3=Theme.sea end
	make("UIStroke",frame,{Color=self.app:accent(),Thickness=1,Transparency=0.86})
	return detail
end

function Components:button(title, action)
	local button = self:place(Components.control(self.parent, title))
	self.app.window.keyboard:bind(self.scope, button, self.app:guard(action))
	return button
end

function Components:field(title, initial)
	self:place(Components.label(self.parent,title,13,Theme.muted))
	local input = self:place(make("TextBox", self.parent, {Size = UDim2.new(1,-2,0,44), ClearTextOnFocus = false,
		BackgroundColor3 = Theme.card, BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.ink, PlaceholderColor3 = Theme.muted,
		PlaceholderText = title, Text = tostring(initial or ""), MultiLine = false}))
	Components.round(input)
	Components.padding(input,10,0)
	return input
end

function Components:select(title, current, options, change, display)
	local function caption(v) return if display then display(v) else tostring(v) end
	local list, populated
	self:button(title .. "  ·  " .. caption(current) .. "  ▾", function()
		if not populated then
			for i, option in ipairs(options) do
				local b = Components.control(list, caption(option), Theme.deck)
				b.LayoutOrder = i
				self.app.window.keyboard:bind(self.scope, b, self.app:guard(function() change(option) end))
			end
			populated = true
		end
		list.Visible = not list.Visible
	end)
	list = self:place(make("Frame", self.parent, {Size = UDim2.new(1,-2,0,0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Visible = false}))
	Components.stack(list,2)
end

function Components:toggle(title, enabled, action)
	local flag = if enabled then self.app:t("Ligado","On") else self.app:t("Desligado","Off")
	self:button(title .. "  ·  " .. flag, function() action(not enabled) end)
end

function Components:slider(title, current, low, high, commit)
	local label = self:place(Components.label(self.parent, "", 14, Theme.muted))
	local rail = self:place(Components.control(self.parent, ""))
	local fill = make("Frame", rail, {AnchorPoint = Vector2.new(0,0.5), Position = UDim2.fromScale(0,0.5),
		BackgroundColor3 = self.app:accent(), BorderSizePixel = 0})
	Components.round(fill,3)
	local function paint(n)
		label.Text = title .. "  ·  " .. n .. "%"
		fill.Size = UDim2.new((n-low)/(high-low),0,0,5)
	end
	paint(current)
	local active, value
	local function move(input)
		local ratio = math.clamp((input.Position.X - rail.AbsolutePosition.X) / math.max(1,rail.AbsoluteSize.X),0,1)
		value = math.round(low + ratio*(high-low))
		paint(value)
	end
	self.scope:listen(rail.InputBegan, function(input)
		if active then return end
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			active = input
			move(input)
		end
	end)
	local inputService = self.app.env.input
	self.scope:listen(inputService.InputChanged, function(input)
		if active and (input == active or (active.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then move(input) end
	end)
	self.scope:listen(inputService.InputEnded, self.app:guard(function(input)
		if input == active then
			active = nil
			commit(value)
		end
	end))
	-- Keyboard/gamepad users can change the same setting in fixed increments.
	self:button("− 5%", function() commit(math.max(low,current-5)) end)
	self:button("+ 5%", function() commit(math.min(high,current+5)) end)
end

return Components
