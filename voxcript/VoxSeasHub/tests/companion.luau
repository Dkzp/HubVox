local Main=loadModule("Main")
local DB=loadModule("Data/Database")
local Search=loadModule("Core/Search")
local Storage=loadModule("Core/Storage")
local M=loadModule("Core/Model")
local Compatibility=loadModule("Core/Compatibility")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	assert(ok,name..": "..tostring(err))
	passed+=1
	print("PASS",name)
end
local function descend(node,match)
	if node:IsA("GuiObject") and not node.Visible then return end
	if match(node) then return node end
	for _,child in ipairs(node:GetChildren()) do
		local found=descend(child,match)
		if found then return found end
	end
end
local app
local function press(text,exact)
	local b=assert(descend(app.window.safe,function(o) return o.ClassName=="TextButton" and (if exact then o.Text==text else string.sub(o.Text,1,#text)==text) end),text)
	b.Activated:fire()
end
local function pending()
	-- Only run timers present at the start, excluding callbacks added during a tick.
	for token,fn in pairs(table.clone(timers)) do
		if timers[token] then task.cancel(token) fn() end
	end
end
local function label(text)
	return descend(app.window.page,function(o) return o.ClassName=="TextLabel" and string.find(o.Text,text,1,true) end)
end
local function query(text)
	app.window.search.Text=text
	pending()
end
local base=counts.nodes
local function teardown()
	app:stop()
	assert(counts.nodes==base and counts.connections==0 and counts.timers==0 and counts.tweens==0)
end
-- Codec adapter uses deep copies so save/load tests cannot pass through table aliasing.
-- Real JSON syntax is handled by Roblox HttpService and requires Studio integration.
local disk,encoded={},{}
local serial=0
local function clone(v)
	if type(v)~="table" then return v end
	local out={}
	for k,x in pairs(v) do out[k]=clone(x) end
	return out
end
local adapter={
	read=function(path) return disk[path] end,
	write=function(path,body) disk[path]=body end,
	encode=function(value) serial+=1 encoded[tostring(serial)]=clone(value) return tostring(serial) end,
	decode=function(text) assert(encoded[text],"invalid JSON fixture") return clone(encoded[text]) end,
}
test("database uniqueness, provenance and published roster coverage",function()
	local count={}
	for _,r in ipairs(DB.rows) do
		assert(DB.byId[r.id]==r and #r.sources>0 and r.search)
		count[r.category]=(count[r.category] or 0)+1
	end
	assert(count.fruits==17 and count.weapons==23 and count.races==5 and count.styles==4 and count.npcs==14 and count.islands==19)
	assert(DB.byId["fruits/Elastic"].status=="conflict")
	print("Catalog",#DB.rows,"entries")
end)
test("accent-insensitive literal search, combined filters and stable sorting",function()
	assert(#Search.filter(DB.rows,"NERUVIA","islands","all","az")==1)
	assert(#Search.filter(DB.rows,"%[","all","all","az")==0)
	assert(#Search.filter(DB.rows,"mirror","fruits","Legendary","az")==1)
	local rows=Search.filter(DB.rows,"","weapons","all","za")
	assert(rows[1].sort>rows[#rows].sort)
end)
test("all database categories and detail fields render",function()
	app=assert(Main.start())
	for _,id in ipairs({"Database","Favorites","Weapons","Races","Styles","NPCs","Quests","Equipment","Atlas"}) do
		assert(app:navigate(id) and app.status[id]=="ready",id)
	end
	for _,row in ipairs(DB.rows) do
		app:openEntry(row.id)
		assert(label(row.name) and label("Documentado") or row.status=="conflict",row.id)
		assert(app.status[app.tab]~="error",row.id)
	end
	teardown()
end)
test("instant global search keeps textbox alive and replaces previous debounce",function()
	app=assert(Main.start())
	app:navigate("Stats")
	local textbox=app.window.search
	textbox.Text="mi"
	textbox.Text="mirror"
	assert(counts.timers==1)
	pending()
	assert(app.window.search==textbox and app.tab=="Database" and label("Mirror"))
	press("Abrir ficha  ·  Mirror",true)
	assert(app.detail=="fruits/Mirror" and label("Mirror Prison"))
	teardown()
end)
test("favorites, obtained checklist, recent order and restart persistence",function()
	app=assert(Main.start({storage=adapter}))
	app:navigate("Database")
	app:openEntry("fruits/Mirror")
	press("Favorito  ·")
	press("Obtido /")
	assert(app.model.saved["fruits/Mirror"] and app.model.obtained["fruits/Mirror"])
	app.model:allocate("A","Sword",33)
	app:persist()
	pending()
	app:navigate("Favorites")
	assert(label("Mirror"))
	query("absent")
	assert(app.tab=="Favorites" and label("Nenhuma ficha"))
	query("mirror")
	app:navigate("Progression")
	assert(label("1 /"))
	teardown()
	app=assert(Main.start({storage=adapter}))
	assert(app.model.saved["fruits/Mirror"] and app.model.obtained["fruits/Mirror"] and app.model.builds.A.Sword==33)
	teardown()
end)
test("double-buffer recovery after interrupted writes and schema rejection",function()
	local s=Storage.new(adapter)
	local m=s:load()
	assert(m)
	m:record("level",55)
	assert(s:save(m))
	local latest="vox_seas_companion_"..(if s.generation%2==1 then "a" else "b")..".json"
	disk[latest]="truncated"
	local recovery=Storage.new(adapter)
	assert(recovery:load() and recovery.generation<s.generation)
	local bad=Storage.new({read=function() return "broken" end,write=adapter.write,encode=adapter.encode,decode=adapter.decode})
	assert(not bad:load() and bad.status=="corrupt" and not bad.enabled)
	assert(not Storage.restore({schema=9,data={}}))
	local safe=Storage.restore({schema=2,data={budget=-10,config={scale=math.huge,language={}},obtained={valid="wrong"},builds={A={Sword=99999999}}}})
	assert(safe.budget==100 and safe.config.scale==100 and safe:total("A")==0 and not safe.obtained.valid)
end)
test("write errors are isolated and reentrant saves rejected",function()
	local s
	local once=false
	local custom=table.clone(adapter)
	custom.write=function()
		if not once then
			once=true
			local ok,why=s:save(M.new())
			assert(not ok and why=="busy")
		end
		error("disk full")
	end
	s=Storage.new(custom)
	assert(not s:save(M.new()) and s.status=="failed" and not s.busy)
	assert(not s:save(M.new()) and not s.busy)
end)
test("optional storage and animation unavailable; close button releases all resources",function()
	local env=Compatibility.connect(function(name) return game:GetService(name) end)
	env.tween=nil
	app=assert(Main.start({env=env}))
	assert(app.storage.status=="session")
	app:navigate("Database")
	press("×")
	press("?")
	assert(not app.scope.alive and counts.nodes==base and counts.connections==0 and counts.timers==0)
end)
test("accessibility toggles and database pagination",function()
	app=assert(Main.start())
	app:navigate("Settings")
	press("Texto ampliado")
	press("Alto contraste")
	press("Animações")
	assert(app.model.config.largeText and app.model.config.contrast and not app.model.config.animations)
	app:navigate("Database")
	press("Próxima")
	assert(label("página 2/"))
	teardown()
end)
test("optional animation service throws without preventing startup",function()
	local env=Compatibility.connect(function(name) return game:GetService(name) end)
	env.tween={Create=function() error("animation unavailable") end}
	app=assert(Main.start({env=env}))
	assert(app:navigate("Database") and app.status.Database=="ready")
	teardown()
end)
print(passed.." companion checks passed")
