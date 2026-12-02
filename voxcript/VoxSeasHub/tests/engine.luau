-- Test double for the engine boundary. No rendering, input synthesis or external services.
local counts = {nodes = 0, connections = 0, timers = 0, tweens = 0}
local function signal()
	local listeners = {}
	return {
		Connect = function(_, callback)
			local token = {}
			listeners[token] = callback
			counts.connections += 1
			function token:Disconnect()
				if listeners[self] then listeners[self] = nil counts.connections -= 1 end
			end
			return token
		end,
		fire = function(_, ...)
			for token, handler in pairs(table.clone(listeners)) do
				if listeners[token] then handler(...) end
			end
		end,
		clear = function()
			for token in pairs(table.clone(listeners)) do token:Disconnect() end
		end,
	}
end
local Enum = setmetatable({}, {__index = function(self, name)
	local group = setmetatable({}, {__index = function(_, k) return k end})
	self[name] = group
	return group
end})
local Vector2 = {new = function(x,y) return {X=x,Y=y} end,zero = {X=0,Y=0}}
local UDim = {new = function(s,o) return {Scale=s,Offset=o} end}
local UDim2 = {new = function(a,b,c,d) return {X=UDim.new(a,b),Y=UDim.new(c,d)} end}
function UDim2.fromScale(x,y) return UDim2.new(x,0,y,0) end
function UDim2.fromOffset(x,y) return UDim2.new(0,x,0,y) end
local Color3 = {fromRGB = function(r,g,b) return {r,g,b} end}
local TweenInfo = {new = function(n) return {n} end}
local timers = {}
local task = {}
function task.delay(_, fn)
	local handle = {}
	timers[handle] = fn
	counts.timers += 1
	return handle
end
function task.cancel(handle)
	assert(timers[handle],"stale timer")
	timers[handle] = nil
	counts.timers -= 1
end

local methods = {}
local events = {Activated=true, InputBegan=true, FocusLost=true, Destroying=true}
local Instance = {}
function Instance.new(class)
	counts.nodes += 1
	local props = {ClassName=class,Name=class,Visible=true,AbsoluteSize=Vector2.new(1000,700),
		AbsolutePosition=Vector2.zero,CanvasPosition=Vector2.zero}
	local self = {_props=props, _children={}, _signals={}, _dead=false}
	return setmetatable(self, {
		__index = function(o,k)
			if methods[k] then return methods[k] end
			if events[k] then return o:GetPropertyChangedSignal(k) end
			if props[k] ~= nil then return props[k] end
			return methods.FindFirstChild(o,k)
		end,
		__newindex = function(o,k,v)
			if k == "Parent" then
				if props.Parent then
					local siblings = props.Parent._children
					table.remove(siblings,assert(table.find(siblings,o)))
				end
				if v then table.insert(v._children,o) end
			end
			props[k] = v
			if o._signals[k] then o._signals[k]:fire() end
		end,
	})
end
function methods:GetPropertyChangedSignal(name)
	if not self._signals[name] then self._signals[name] = signal() end
	return self._signals[name]
end
function methods:FindFirstChild(name)
	for _,child in ipairs(self._children) do if child.Name == name then return child end end
end
function methods:FindFirstChildOfClass(class)
	for _,child in ipairs(self._children) do if child.ClassName == class then return child end end
end
function methods:WaitForChild(name) return self:FindFirstChild(name) end
function methods:GetChildren() return table.clone(self._children) end
function methods:IsA(cls)
	if self.ClassName == cls then return true end
	return cls == "GuiObject" and table.find({"TextBox","TextLabel","TextButton","Frame","ScrollingFrame"},self.ClassName) ~= nil
end
function methods:FindFirstAncestorWhichIsA(cls)
	local p = self.Parent
	while p do
		if p:IsA(cls) then return p end
		p = p.Parent
	end
end
function methods:CaptureFocus() self.focused = true end
function methods:Destroy()
	if self._dead then return end
	self._dead = true
	self.Destroying:fire()
	for _, child in ipairs(self:GetChildren()) do child:Destroy() end
	for _, event in pairs(self._signals) do event.clear() end
	self.Parent = nil
	counts.nodes -= 1
end

local player = Instance.new("Player")
local gui = Instance.new("PlayerGui")
gui.Parent = player
local run = {RenderStepped=signal(),IsClient=function() return true end}
local input = {InputBegan=signal(),InputChanged=signal(),InputEnded=signal(),GetFocusedTextBox=function() return nil end}
function input:IsKeyDown() return false end
local tween = {Create=function()
	counts.tweens += 1
	return {Play=function(self) self.played = true end,Cancel=function(self) self.played = false end,
		Destroy=function() counts.tweens -= 1 end}
end}
local game = {GetService=function(_,name)
	return ({Players={LocalPlayer=player},RunService=run,UserInputService=input,TweenService=tween})[name]
end}
local script = Instance.new("LocalScript")
local function warn(...) print("diagnostic",...) end
