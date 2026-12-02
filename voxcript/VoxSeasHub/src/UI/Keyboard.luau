-- F6 moves a visible control into focus. Return activates it without a pointer.
local Keyboard = {}
Keyboard.__index = Keyboard

function Keyboard.new()
	return setmetatable({actions = setmetatable({}, {__mode = "k"})},Keyboard)
end

function Keyboard:clear()
	if self.mark then self.mark:Destroy() self.mark = nil end
	self.focus = nil
end

function Keyboard:bind(scope, button, action)
	self.actions[button] = action
	scope:listen(button.Activated,action)
	scope:add(function() self.actions[button] = nil end)
end

function Keyboard:advance(window, backwards)
	local controls = {}
	local function collect(node)
		if node:IsA("GuiObject") and not node.Visible then return end
		if self.actions[node] or node:IsA("TextBox") then table.insert(controls,node) end
		for _, child in ipairs(node:GetChildren()) do collect(child) end
	end
	collect(window.safe)
	if #controls == 0 then self:clear() return end
	local index = table.find(controls,self.focus) or (if backwards then 1 else 0)
	self:clear()
	self.focus = controls[(index-1+(if backwards then -1 else 1))%#controls+1]
	self.mark = Instance.new("UIStroke")
	self.mark.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	self.mark.Color = window.app:accent()
	self.mark.Thickness = 2
	self.mark.Parent = self.focus
	local scroll = self.focus:FindFirstAncestorWhichIsA("ScrollingFrame")
	if scroll then
		local top = self.focus.AbsolutePosition.Y - scroll.AbsolutePosition.Y
		local bottom = top + self.focus.AbsoluteSize.Y - scroll.AbsoluteSize.Y
		local delta = if top < 0 then top else math.max(0,bottom)
		scroll.CanvasPosition = Vector2.new(0,math.max(0,scroll.CanvasPosition.Y + delta/window.scale.Scale))
	end
end

function Keyboard:activate()
	local control = self.focus
	if not control or not control.Parent then return end
	if control:IsA("TextBox") then control:CaptureFocus() elseif self.actions[control] then self.actions[control]() end
end

return Keyboard
