return function(app,ui)
	local function t(a,b) return app:t(a,b) end
	local db=require(script.Parent.Parent.Data.Database)
	ui:card("Vox Seas Companion Hub",app.version .. "  ·  " .. t("Inicializado","Initialized") .. "\n" ..
		string.format(t("%d fichas · revisão %s","%d entries · checked %s"),#db.rows,db.date))
	ui:button(t("Explorar a biblioteca","Explore database"),function() app:navigate("Database") end)
	ui:button(t("Guia de missões","Quest guide"),function() app:navigate("Quests") end)
	local saved={}
	for id,order in pairs(app.model.saved) do if db.byId[id] then table.insert(saved,{id,order}) end end
	table.sort(saved,function(a,b) return a[2]>b[2] end)
	if #saved>0 then
		ui:section(t("Favoritos recentes","Recent favorites"))
		for i=1,math.min(3,#saved) do
			local row=db.byId[saved[i][1]]
			ui:button(row.name,function() app:openEntry(row.id) end)
		end
	end
	ui:card(t("Conteúdo consultado","Content checked"),t("Update 0.5 na página do Roblox. Resumo comunitário 0.5.2 de 28/11. Update 1 anunciada para 04/12.",
		"Update 0.5 on Roblox. Community 0.5.2 notes dated Nov 28. Update 1 announced for Dec 4.") ..
		"\nhttps://voxseasbrasil.com.br/updates/28-11-2026/")
	local vitals = ui:card(t("Caderno de bordo","Ship’s log"),"")
	local progress = ui:card(t("Progresso do personagem","Character progress"),"")
	local diagnostics = ui:card(t("Sessão do Hub","Hub session"),"")
	local function show(n) return if n == nil then "—" else tostring(math.floor(n)) end
	local function update(fps)
		local p = app:snapshot()
		vitals.Text = string.format("%s  %s / %s\n%s  %s / %s",t("Vida","Health"),show(p.health),show(p.maxHealth),
			t("Energia","Energy"),show(p.energy),show(p.maxEnergy))
		local level = if p.level then show(p.level) else show(app.model.level) .. t(" (manual)"," (manual)")
		progress.Text = string.format("%s  %s\nXP  %s / %s\n%s  %s",t("Nível","Level"),level,show(p.xp),show(p.nextXp),
			t("XP anotada","Logged XP"),show(app.model.xp))
		local seconds = math.floor(app.env.clock()-app.started)
		diagnostics.Text = string.format("%02d:%02d:%02d   ·   %s FPS\n%s",math.floor(seconds/3600),math.floor(seconds/60)%60,
			seconds%60,show(fps),t("— indica dado indisponível.","— means data unavailable."))
	end
	update(nil)
	if app.model.config.economy then
		local timer
		local function refresh()
			timer = nil
			if not ui.scope.alive then return end
			update(nil)
			timer = task.delay(5,app:guard(refresh))
		end
		timer = task.delay(5,app:guard(refresh))
		ui.scope:add(function() if timer then task.cancel(timer) end end)
	else
		local elapsed, frames = 0, 0
		ui.scope:listen(app.env.run.RenderStepped,app:guard(function(dt)
			elapsed += dt
			frames += 1
			if elapsed >= 1 then
				local fps = frames/elapsed
				elapsed,frames = 0,0
				update(fps)
			end
		end))
	end
	local states = {idle = t("sob demanda","on demand"),ready = t("carregado","loaded"),error = t("falha","failed")}
	local lines = {}
	for _, tab in ipairs(app.tabs) do table.insert(lines,t(tab[2],tab[3]) .. "   ·   " .. states[app.status[tab[1]]]) end
	ui:card(t("Módulos","Modules"),table.concat(lines,"\n"))
end
