local Model = {}
Model.__index = Model

Model.stats = {"Strength", "Sword", "Gun", "Vox Fruit", "Endurance"}
Model.limit = 1000000 -- Notebook input limit, unrelated to game rules.
local defaults = {language = "pt", accent = "Lagoon", scale = 100, transparency = 6, quiet = false, economy = false,
	animations=true,largeText=false,contrast=false}
local options = {language = {pt = true, en = true}, accent = {Lagoon = true, Amber = true, Coral = true, Violet=true, Blue=true}}

function Model.integer(value, low, high)
	if type(value) ~= "number" and type(value) ~= "string" then return nil end
	local n = tonumber(value)
	if n and n >= low and n <= high and n % 1 == 0 then return n end
	return nil
end

function Model.new()
	return setmetatable({
		config = table.clone(defaults), level = nil, xp = 0, history = {}, objectives = {},
		favorites = {}, defeats = {}, stock = {}, voyages = {}, choices = {},
		builds = {A = {}, B = {}}, budget = 100, hits = 0, dummy = 100, log = {},
		saved={},obtained={},favoriteSequence=0,
	}, Model)
end

function Model:setting(key, value)
	if options[key] then
		if not options[key][value] then return false end
	elseif key == "scale" or key == "transparency" then
		local min, max = 0, 60
		if key == "scale" then min, max = 80, 125 end
		value = Model.integer(value, min, max)
		if value == nil then return false end
	elseif type(defaults[key]) ~= "boolean" or type(value) ~= "boolean" then
		return false
	end
	self.config[key] = value
	return true
end

function Model:resetSettings()
	self.config = table.clone(defaults)
end

local function append(list, value, max)
	table.insert(list, value)
	if #list > max then table.remove(list, 1) end
end

function Model:diagnose(area)
	append(self.log, {at = os.clock(), area = area}, 20)
end

function Model:record(kind, value)
	if kind == "objective" then
		if type(value) ~= "string" then return false end
		value = string.match(value, "^%s*(.-)%s*$")
		if value == "" or #value > 240 or #self.objectives >= 20 then return false end
		table.insert(self.objectives, value)
		return true
	end
	local n = Model.integer(value, if kind == "xp" then 1 else 0, Model.limit)
	if n == nil then return false end
	if kind == "xp" then
		if self.xp + n > 1e12 then return false end
		self.xp += n
	elseif kind == "level" then
		self.level = n
	else
		return false
	end
	append(self.history, {kind = kind, value = n}, 30)
	return true
end

function Model:finish(index)
	if not self.objectives[index] then return false end
	local goal = table.remove(self.objectives, index)
	append(self.history, {kind = "done", value = goal}, 30)
	return true
end

function Model:collect(name, held, target)
	held = Model.integer(held, 0, Model.limit)
	target = Model.integer(target, 0, Model.limit)
	if not held or not target then return false end
	self.stock[name] = {held = held, target = target}
	return true
end

function Model:total(slot)
	local sum = 0
	for _, points in pairs(self.builds[slot]) do sum += points end
	return sum
end

function Model:setBudget(value)
	local n = Model.integer(value, 0, Model.limit)
	if not n or n < math.max(self:total("A"), self:total("B")) then return false end
	self.budget = n
	return true
end

function Model:allocate(slot, stat, value)
	local build = self.builds[slot]
	local n = Model.integer(value, 0, self.budget)
	if not build or not table.find(Model.stats, stat) or not n then return false end
	if self:total(slot) - (build[stat] or 0) + n > self.budget then return false end
	build[stat] = n
	return true
end

function Model:train(damage)
	if damage ~= 10 and damage ~= 25 then return false end
	if self.dummy <= 0 then return false end
	self.dummy = math.max(0, self.dummy - damage)
	self.hits += 1
	return true
end

function Model:voyage(name)
	append(self.voyages, name, 30)
end

return Model
