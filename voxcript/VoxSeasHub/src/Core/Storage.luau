local Model = require(script.Parent.Model)
local Storage = {}
Storage.__index = Storage
local paths = {"vox_seas_companion_a.json","vox_seas_companion_b.json"}
local limit = 512000

function Storage.new(adapter)
	local supported = type(adapter) == "table"
	for _, key in ipairs({"read","write","encode","decode"}) do supported = supported and type(adapter[key]) == "function" end
	return setmetatable({adapter=adapter,enabled=supported,status=if supported then "ready" else "session",generation=0,busy=false},Storage)
end

-- Whitelist fields and bound counts before restoring untrusted JSON.
function Storage.restore(value)
	if type(value) ~= "table" or value.schema ~= 2 or type(value.data) ~= "table" then return nil end
	local data = value.data
	local model = Model.new()
	if type(data.config) == "table" then
		for key,v in pairs(data.config) do if type(key) == "string" then model:setting(key,v) end end
	end
	model.budget = Model.integer(data.budget,0,Model.limit) or 100
	if type(data.builds) == "table" then
		for _, slot in ipairs({"A","B"}) do
			if type(data.builds[slot]) == "table" then
				for _, stat in ipairs(Model.stats) do model:allocate(slot,stat,data.builds[slot][stat]) end
			end
		end
	end
	if data.level ~= nil then model:record("level",data.level) end
	model.xp = Model.integer(data.xp,0,1e12) or 0
	if type(data.objectives) == "table" then
		for i=1,math.min(#data.objectives,20) do model:record("objective",data.objectives[i]) end
	end
	for _, key in ipairs({"saved","obtained","favorites","defeats"}) do
		if type(data[key]) == "table" then
			local count = 0
			for name,v in pairs(data[key]) do
				if count >= 600 then break end
				if type(name) == "string" and #name <= 160 then
					if (key == "saved" or key == "defeats") and Model.integer(v,0,1e12) then model[key][name]=v count+=1 end
					if (key == "obtained" or key == "favorites") and type(v) == "boolean" then model[key][name]=v count+=1 end
				end
			end
		end
	end
	model.favoriteSequence = Model.integer(data.favoriteSequence,0,1e12) or 0
	for _, n in pairs(model.saved) do model.favoriteSequence = math.max(model.favoriteSequence,n) end
	if type(data.stock) == "table" then
		local count = 0
		for name,v in pairs(data.stock) do
			if count >= 600 then break end
			if type(name) == "string" and #name <= 160 and type(v) == "table" and model:collect(name,v.held,v.target) then count += 1 end
		end
	end
	-- History and voyages are bounded scalar records.
	if type(data.history) == "table" then
		model.history = {}
		for i=math.max(1,#data.history-29),#data.history do
			local event = data.history[i]
			if type(event) == "table" then
				local kind,v = event.kind,event.value
				if (kind == "done" and type(v) == "string" and #v <= 240)
					or ((kind == "xp" or kind == "level") and Model.integer(v,0,Model.limit)) then
					table.insert(model.history,{kind=kind,value=v})
				end
			end
		end
	end
	if type(data.voyages) == "table" then
		for i=math.max(1,#data.voyages-29),#data.voyages do
			local v=data.voyages[i]
			if type(v)=="string" and #v<=160 then model:voyage(v) end
		end
	end
	return model
end

function Storage.export(model)
	local data = {}
	for _, key in ipairs({"config","builds","budget","level","xp","objectives","saved","obtained","favorites","defeats","stock","history","voyages","favoriteSequence"}) do
		data[key] = model[key]
	end
	return {schema=2,data=data}
end

function Storage:load()
	if not self.enabled then return nil end
	local best,found = nil,false
	for _, path in ipairs(paths) do
		local ok,text = pcall(self.adapter.read,path)
		if ok and type(text)=="string" and #text>0 then
			found = true
			if #text <= limit then
				local decoded, envelope = pcall(self.adapter.decode,text)
				if decoded and type(envelope)=="table" then
					local generation = Model.integer(envelope.generation,1,1e12)
					local model = Storage.restore(envelope)
					if generation and model and generation>self.generation then best,self.generation=model,generation end
				end
			end
		end
	end
	if found and not best then self.enabled=false self.status="corrupt" end
	if best then self.status="loaded" end
	return best
end

function Storage:save(model)
	if not self.enabled then return false,self.status end
	if self.busy then return false,"busy" end
	self.busy = true
	local ok = pcall(function()
		local value = Storage.export(model)
		value.generation = self.generation+1
		local text = self.adapter.encode(value)
		assert(type(text)=="string" and #text<=limit,"Invalid JSON output")
		local slot = paths[(value.generation-1)%2+1]
		self.adapter.write(slot,text)
		assert(self.adapter.read(slot)==text,"Write verification failed")
		self.generation = value.generation
	end)
	self.busy=false
	self.status=if ok then "saved" else "failed"
	return ok,self.status
end
return Storage
