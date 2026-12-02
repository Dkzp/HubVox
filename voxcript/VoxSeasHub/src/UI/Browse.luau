local Browse = {}

function Browse.name(app, key)
	local names = {Common = {"Comum","Common"}, Uncommon = {"Incomum","Uncommon"}, Rare = {"Rara","Rare"},
		Epic = {"Épica","Epic"}, Legendary = {"Lendária","Legendary"}, Mythical = {"Mítica","Mythical"},
		["?"] = {"Não verificada","Unverified"}, all = {"Todas","All"}, weapon = {"Arma","Weapon"},
		material = {"Material","Material"}, accessory = {"Acessório","Accessory"}}
	local pair = names[key]
	return if pair then app:t(pair[1],pair[2]) else key
end

function Browse.filter(app, ui, key, title, values)
	local current = app:choice(key,"all")
	local options = {"all"}
	for _, item in ipairs(values) do table.insert(options,item) end
	ui:select(title,current,options,function(v)
		app.model.choices[app.tab .. "/page"] = 1
		app:choose(key,v)
	end,function(v) return Browse.name(app,v) end)
	return current
end

function Browse.list(app, ui, rows, predicate, draw)
	local query = app:choice("query","")
	local field = ui:field(app:t("Pesquisar por nome","Search by name"),query)
	local function search()
		app.model.choices[app.tab .. "/page"] = 1
		app:choose("query",string.sub(field.Text,1,120))
	end
	ui:button(app:t("Pesquisar","Search"),search)
	ui.scope:listen(field.FocusLost,app:guard(function(enter) if enter then search() end end))
	local filtered = {}
	local needle = string.lower(query)
	for _, row in ipairs(rows) do
		if string.find(string.lower(row[1]),needle,1,true) and predicate(row) then table.insert(filtered,row) end
	end
	local pages = math.max(1,math.ceil(#filtered/4))
	local page = math.clamp(app:choice("page",1),1,pages)
	if #filtered == 0 then
		ui:card(app:t("Nenhum resultado","No results"),app:t("Altere a busca ou os filtros.","Change the search or filters."))
		return
	end
	ui:section(string.format("%s %d / %d",app:t("Página","Page"),page,pages))
	for i = (page-1)*4+1,math.min(page*4,#filtered) do draw(filtered[i]) end
	if page > 1 then ui:button(app:t("Anterior","Previous"),function() app:choose("page",page-1) end) end
	if page < pages then ui:button(app:t("Próxima","Next"),function() app:choose("page",page+1) end) end
end

function Browse.source(data, key)
	return "\n↗ " .. data.sources[key]
end

return Browse
