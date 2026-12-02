local Main = loadModule("Main")
local M = loadModule("Core/Model")
local Layout = loadModule("UI/Layout")
local Compat = loadModule("Core/Compatibility")
local D = loadModule("Data/Catalog")
local Registry = loadModule("Core/Registry")
local runs = 0
local function check(name, fn)
	local ok, err = pcall(fn)
	assert(ok,name .. ": " .. tostring(err))
	runs += 1
	print("PASS",name)
end

local function find(node, predicate, visible)
	if visible and node:IsA("GuiObject") and not node.Visible then return nil end
	if predicate(node) then return node end
	for _, child in ipairs(node:GetChildren()) do
		local found = find(child,predicate,visible)
		if found then return found end
	end
end

local app
local function tab(id)
	assert(app:navigate(id))
	assert(app.status[id] == "ready",id)
end
local function button(prefix)
	return assert(find(app.window.safe,function(o)
		return o.ClassName == "TextButton" and string.sub(o.Text,1,#prefix) == prefix
	end,true),"visible button: " .. prefix)
end
local function click(prefix) button(prefix).Activated:fire() end
local function field(caption)
	return assert(find(app.window.page,function(o) return o.ClassName == "TextBox" and o.PlaceholderText == caption end,true),caption)
end
local function contains(needle)
	return find(app.window.page,function(o) return o.ClassName == "TextLabel" and string.find(o.Text,needle,1,true) ~= nil end,true)
end
local baseNodes = counts.nodes
local function released()
	assert(counts.connections == 0,"connections: " .. counts.connections)
	assert(counts.timers == 0 and counts.tweens == 0,"scheduled work")
	assert(counts.nodes == baseNodes,"live instances: " .. counts.nodes)
end

check("finite integers, config schema and reset",function()
	local m = M.new()
	for _, x in ipairs({"", "nan", 0/0,math.huge,-1,1.5,{},1000001}) do assert(not M.integer(x,0,M.limit)) end
	assert(M.integer("0",0,12) == 0)
	assert(not m:setting("language","de") and not m:setting("economy",1) and not m:setting("x",true))
	assert(m:setting("transparency",0) and m:setting("scale","125"))
	assert(not m:setting("scale",126))
	m:resetSettings()
	assert(m.config.scale == 100)
end)

check("bounded notebook, atomic counts and independent build budgets",function()
	local m = M.new()
	for _ = 1,42 do assert(m:record("xp",2)) end
	assert(m.xp == 84 and #m.history == 30)
	for _ = 1,20 do assert(m:record("objective"," test ")) end
	assert(not m:record("objective","another") and not m:record("objective"," "))
	assert(m:finish(1) and m.history[30].value == "test" and not m:finish(99))
	assert(m:collect("Wood",0,4) and not m:collect("Wood",9,-2) and m.stock.Wood.held == 0)
	assert(m:allocate("A","Sword",100) and not m:allocate("A","Gun",1))
	assert(m:allocate("B","Gun",70) and not m:setBudget(99))
	assert(m:allocate("A","Sword",0) and m:setBudget(70))
	assert(m:total("A") == 0 and m:total("B") == 70)
	for _ = 1,40 do m:voyage("Sea Beast") end
	assert(#m.voyages == 30)
end)

check("documented intervals, overlap and unknown gap",function()
	assert(#D.forLevel(D.islands,108) == 0 and #D.forLevel(D.islands,nil) == 0)
	assert(#D.forLevel(D.islands,330) == 2 and #D.forLevel(D.islands,10) == 2)
	assert(D.forLevel(D.quests,4)[1][1] == "Defeat Pirates")
end)

check("responsive bounds at five resolutions and three scales",function()
	for _, size in ipairs({{320,568},{390,844},{568,270},{1024,768},{1920,1080}}) do
		for _, percent in ipairs({80,100,125}) do
			local w,h,s,compact = Layout.fit(size[1],size[2],percent)
			assert(w*s <= size[1] and h*s <= size[2])
			local x,y = Layout.position(1e5,-9,size[1],size[2],w*s,h*s)
			assert(x+w*s <= size[1] and y == 0 and compact == (w<580))
		end
	end
end)

check("isolated missing dependencies, profile validation and respawn",function()
	local missing, why = Main.start({env={}})
	assert(not missing and why == "Missing client dependency")
	assert(not pcall(Compat.connect,function() error("missing service") end))
	local env = {player=player}
	local data,ok = Compat.snapshot(env,function() error("profile offline") end)
	assert(not ok and not data.level)
	local char = Instance.new("Model")
	local hum = Instance.new("Humanoid")
	hum.Health,hum.MaxHealth,hum.Parent = 32,100,char
	player.Character = char
	data,ok = Compat.snapshot(env,function() return {energy=20,level=0,xp=math.huge,Strength="nan",secret="excluded"} end)
	assert(ok and data.health == 32 and data.level == 0 and data.energy == 20 and not data.xp and not data.Strength and not data.secret)
	player.Character = nil
	char:Destroy()
	assert(Compat.snapshot(env).health == nil)
end)

check("mount, duplicate start and dashboard sampling",function()
	app = assert(Main.start())
	local same, reason = Main.start()
	assert(same == app and reason == "active")
	assert(app.cache.Dashboard and not app.cache.Combat)
	for _ = 1,61 do run.RenderStepped:fire(1/60) end
	assert(contains("FPS") and app.status.Dashboard == "ready")
end)

check("all navigation buttons, keyboard shortcuts and focus",function()
	for _, def in ipairs(app.tabs) do
		app.window.navButtons[def[1]].Activated:fire()
		assert(app.tab == def[1] and app.status[def[1]] == "ready",def[1])
	end
	input.InputBegan:fire({KeyCode="RightBracket"},false)
	assert(app.tab == "Dashboard")
	input.InputBegan:fire({KeyCode="F6"},false)
	assert(app.window.keyboard.focus)
	input.InputBegan:fire({KeyCode="Return"},false)
	assert(app.minimized)
	input.InputBegan:fire({KeyCode="RightShift"},false)
	assert(not app.minimized)
end)

check("progression forms, invalid input, objective completion",function()
	tab("Progression")
	field("Nível para planejar a rota").Text = "46"
	click("Registrar nível")
	assert(contains("Defeat Jester Pirates"))
	field("XP obtida nesta atividade").Text = "-1"
	click("Somar XP")
	assert(app.model.xp == 0 and app.window.toast.Visible)
	field("XP obtida nesta atividade").Text = "240"
	click("Somar XP")
	field("Novo objetivo pessoal").Text = "Revisitar o porto"
	click("Adicionar objetivo")
	click("✓  Revisitar")
	assert(app.model.xp == 240 and #app.model.objectives == 0 and contains("✓   Revisitar"))
end)

check("fruit search, empty state, rarity and independent comparison",function()
	tab("Fruits")
	click("A  ·")
	click("Weight")
	assert(app:choice("A") == "Weight" and contains("Weight Burst"))
	click("Raridade")
	click("Lendária")
	field("Pesquisar por nome").Text = "mir"
	field("Pesquisar por nome").FocusLost:fire(true)
	assert(contains("Página 1 / 1"))
	field("Pesquisar por nome").Text = "%[absent"
	click("Pesquisar")
	assert(contains("Nenhum resultado"))
end)

check("favorite filter, paginated island navigation",function()
	tab("Islands")
	click("Próxima")
	assert(contains("Página 2 /"))
	click("☆ Favoritar")
	click("Somente favoritas")
	assert(contains("Frost Island") and contains("Página 1 / 1"))
	click("★ Remover")
	assert(contains("Nenhum resultado"))
end)

check("inventory filters and collection target",function()
	tab("Inventory")
	click("Categoria")
	click("Material")
	click("Raridade")
	click("Rara")
	field("Quantidade anotada").Text = "3"
	field("Meta de coleta").Text = "11"
	click("Salvar contagem")
	assert(app.model.stock["Forge Ember"].held == 3 and contains("Faltam  8"))
end)

check("combat dummy, boss log and sea activity",function()
	tab("Combat")
	for _ = 1,5 do click("Golpe de treino   −25") end
	assert(app.model.dummy == 0 and app.model.hits == 4)
	click("Reiniciar alvo")
	assert(app.model.dummy == 100)
	tab("Bosses")
	click("Registrar vitória")
	assert(app.model.defeats[D.bosses[1][1]] == 1)
	tab("SeaEvents")
	click("Atividade observada")
	click("Travessia")
	click("Anotar no diário")
	assert(contains("1   Travessia"))
end)

check("build editor, comparison, locale and settings recovery",function()
	tab("Stats")
	field("Total desejado neste atributo").Text = "7"
	click("Salvar distribuição")
	assert(contains("Δ -7"))
	tab("Settings")
	click("Idioma")
	click("English")
	assert(contains("Diagnostics") and app.window.navButtons.Stats.Text == "Stats")
	click("Theme")
	click("Coral")
	assert(app.model.config.accent == "Coral")
	click("Restore default settings")
	assert(app.model.config.language == "pt" and app.model.builds.A.Strength == 7)
end)

check("mouse slider, low power timer, minimize and restore",function()
	local rail = assert(find(app.window.page,function(o) return o.ClassName == "TextButton" and o.Text == "" end,true))
	rail.AbsolutePosition,rail.AbsoluteSize = Vector2.zero,Vector2.new(100,44)
	local press = {UserInputType="MouseButton1",Position=Vector2.new(0,0)}
	rail.InputBegan:fire(press)
	input.InputChanged:fire({UserInputType="MouseMovement",Position=Vector2.new(100,0)})
	input.InputEnded:fire(press)
	assert(app.model.config.scale == 125)
	click("Modo econômico")
	tab("Dashboard")
	assert(counts.timers == 1)
	app:minimize(true)
	assert(counts.timers == 0 and not app.pageScope and app.window.float.Visible)
	app.window.float.Activated:fire()
	assert(counts.timers == 1 and app.window.shell.Visible)
end)

check("small-screen touch drawer, bounded drag and restore",function()
	app.window.safe.AbsoluteSize = Vector2.new(320,568)
	assert(app.window.compact and not app.window.nav.Visible)
	app.window.menu.Activated:fire()
	assert(app.window.nav.Visible and not app.window.page.Visible)
	app.window.navButtons.Islands.Activated:fire()
	assert(app.tab == "Islands" and app.window.page.Visible)
	local title = assert(find(app.window.shell,function(o) return o.Text == "Vox Seas" end,true))
	local touch = {UserInputType="Touch",Position=Vector2.new(4,5)}
	title.InputBegan:fire(touch)
	touch.Position = Vector2.new(9999,-100)
	input.InputChanged:fire(touch)
	input.InputEnded:fire(touch)
	assert(app.window.y == 0 and app.window.x >= 0 and app.window.x < 20)
end)

check("navigation churn releases UI nodes and connections",function()
	tab("Progression")
	local n,c = counts.nodes,counts.connections
	collectgarbage("collect")
	local before = gcinfo()
	for _ = 1,60 do tab("Settings") tab("Fruits") tab("Progression") end
	collectgarbage("collect")
	local after = gcinfo()
	print(string.format("churn: nodes=%d connections=%d Lua heap %.1f -> %.1f KiB",n,c,before,after))
	assert(counts.nodes == n and counts.connections == c and counts.tweens <= 2)
end)

check("confirmed shutdown, idempotence and clean restart",function()
	tab("Settings")
	click("Encerrar o Hub")
	click("Confirmar e")
	app:stop()
	released()
	app = assert(Main.start())
	assert(app.model.xp == 0 and app.tab == "Dashboard")
	app:stop()
	released()
end)

check("second package collision, renderer failure and retry",function()
	local other = Instance.new("ScreenGui")
	other.Name,other.Parent = "VoxSeasHubJournal",gui
	local no, why = Main.start()
	assert(not no and why == "Journal already mounted" and other.Parent == gui)
	other:Destroy()
	local first = true
	app = assert(Main.start({loader=function(id)
		if id == "Combat" and first then
			first = false
			return function(_,ui) ui:button("partial",function() error("stale") end) error("controlled fault") end
		end
		return Registry.get(id)
	end}))
	app:navigate("Combat")
	assert(app.status.Combat == "error" and contains("Aba indisponível"))
	click("Tentar novamente")
	assert(app.status.Combat == "ready" and #app.model.log == 1)
	gui:FindFirstChild("VoxSeasHubJournal"):Destroy()
	released()
end)
check("touch-only cold start and actual timer callbacks in the simulation",function()
	input.TouchEnabled,input.KeyboardEnabled = true,false
	app = assert(Main.start())
	assert(app.minimized and not app.pageScope and not app.cache.Dashboard)
	app.window.float.Activated:fire()
	assert(app.cache.Dashboard and app.status.Dashboard == "ready")
	app:setting("economy",true)
	assert(counts.timers == 1)
	local handle, callback = next(timers)
	task.cancel(handle)
	callback()
	assert(counts.timers == 1)
	app:stop()
	input.TouchEnabled = false
	released()
end)
print(string.format("%d integration/domain checks passed",runs))
