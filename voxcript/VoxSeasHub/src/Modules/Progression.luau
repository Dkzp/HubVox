local D = require(script.Parent.Parent.Data.Catalog)
return function(app,ui)
	local m = app.model
	local function t(a,b) return app:t(a,b) end
	local db=require(script.Parent.Parent.Data.Database)
	local total=0
	for id,done in pairs(m.obtained) do if done and db.byId[id] then total+=1 end end
	ui:card(t("Checklist do catálogo","Catalog checklist"),total .. " / " .. #db.rows)
	ui:button(t("Ver fichas concluídas","View completed entries"),function()
		app.model.choices["Database/dbObtained"]="obtained"
		app:navigate("Database")
	end)
	local profile = app:snapshot()
	local level = m.level or profile.level
	local field = ui:field(t("Nível para planejar a rota","Level for route planning"),level)
	ui:button(t("Registrar nível","Log level"),function() app:submit(m:record("level",field.Text)) end)
	local function suggestions(rows)
		local names = {}
		for _, row in ipairs(D.forLevel(rows,level)) do table.insert(names,row[1]) end
		return if #names > 0 then table.concat(names," / ") else t("Consulte o rastreador de missões do jogo.","Consult the in-game quest tracker.")
	end
	ui:card(t("Rota sugerida","Suggested route"),suggestions(D.islands) .. "\n" .. suggestions(D.quests) .. "\n↗ " .. D.sources.Map .. " · " .. D.sources.Q)
	if level and level >= 400 and level <= 500 then
		local band = if level < 430 then "400–430" elseif level < 465 then "430–465" else "465–500"
		ui:card("Nerúvia",t("Procure a missão de repetição da faixa ","Look for the grinding quest in band ") .. band .. ".\n↗ " .. D.sources.Route)
	end
	local xp = ui:field(t("XP obtida nesta atividade","XP earned in this activity"))
	ui:button(t("Somar XP","Add XP") .. "   ·   Σ " .. m.xp,function() app:submit(m:record("xp",xp.Text)) end)
	local goal = ui:field(t("Novo objetivo pessoal","New personal objective"))
	ui:button(t("Adicionar objetivo","Add objective"),function() app:submit(m:record("objective",goal.Text)) end)
	for i, text in ipairs(m.objectives) do ui:button("✓  " .. text,function() app:submit(m:finish(i)) end) end
	local kinds = {xp = "+XP",level = t("Nível","Level"),done = "✓"}
	local lines = {}
	for i = #m.history,1,-1 do
		local entry = m.history[i]
		table.insert(lines,kinds[entry.kind] .. "   " .. tostring(entry.value))
	end
	ui:card(t("Histórico da sessão","Session history"),if #lines > 0 then table.concat(lines,"\n") else t("Nenhum registro.","No entries yet."))
end
