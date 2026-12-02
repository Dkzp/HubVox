local Model = require(script.Parent.Parent.Core.Model)
return function(app,ui)
	local function t(a,b) return app:t(a,b) end
	local function label(key)
		local pt = {Strength = "Força", Sword = "Espada", Gun = "Arma de fogo", ["Vox Fruit"] = "Fruta Vox", Endurance = "Resistência"}
		return t(pt[key],key)
	end
	local m = app.model
	local p = app:snapshot()
	local actual, comparison = {}, {}
	for _, key in ipairs(Model.stats) do
		table.insert(actual,label(key) .. "   " .. tostring(p[key] or "—"))
		local a,b = m.builds.A[key] or 0,m.builds.B[key] or 0
		table.insert(comparison,string.format("%s    A %d   /   B %d   (Δ %+d)",label(key),a,b,b-a))
	end
	ui:card(t("Atributos fornecidos pela experiência","Attributes supplied by the experience"),table.concat(actual,"\n"))
	ui:card(t("Comparação dos planos","Plan comparison"),table.concat(comparison,"\n"))
	local budget = ui:field(t("Orçamento de pontos simulado","Simulated point budget"),m.budget)
	ui:button(t("Definir orçamento","Set budget"),function() app:submit(m:setBudget(budget.Text)) end)
	local slot = app:choice("slot","A")
	ui:select(t("Plano","Plan"),slot,{"A","B"},function(v) app:choose("slot",v) end)
	local key = app:choice("stat",Model.stats[1])
	ui:select(t("Atributo","Attribute"),key,Model.stats,function(v) app:choose("stat",v) end,label)
	local points = ui:field(t("Total desejado neste atributo","Desired total in this attribute"),m.builds[slot][key] or 0)
	ui:button(t("Salvar distribuição","Save allocation"),function() app:submit(m:allocate(slot,key,points.Text)) end)
	ui:card(t("Saldo do plano","Plan balance"),tostring(m.budget-m:total(slot)) .. " / " .. m.budget)
end
