local DB = require(script.Parent.Parent.Data.Database)
local Search = require(script.Parent.Parent.Core.Search)
local Browse = require(script.Parent.Parent.UI.Browse)
local C = require(script.Parent.Parent.UI.Components)
local Icon = require(script.Parent.Parent.UI.Icon)
local Database = {}
local function category(app,id)
	for _, c in ipairs(DB.categories) do if c[1] == id then return app:t(c[2],c[3]),c[4] end end
	return app:t("Todas","All"),"book"
end
local function localized(app,value)
	if type(value)=="table" then return app:t(value[1],value[2]) end
	return value or app:t("Não verificado","Unverified")
end

function Database.detail(app,ui,id)
	local entry = DB.byId[id]
	ui:button(app:t("Voltar aos resultados","Back to results"),function() app.detail=nil app:render(true) end)
	if not entry then
		ui:card(app:t("Ficha indisponível","Entry unavailable"),id)
		return
	end
	local _,icon = category(app,entry.category)
	local title = ui:card(entry.name,category(app,entry.category))
	Icon.draw(title.Parent,icon,app:accent())
	ui:toggle(app:t("Favorito","Favorite"),app.model.saved[id]~=nil,function() app:favorite(id) end)
	ui:toggle(app:t("Obtido / concluído","Obtained / completed"),app.model.obtained[id]==true,function(v)
		app.model.obtained[id]=v or nil
		app:submit(true)
	end)
	local state = if entry.status=="conflict" then app:t("Fontes divergentes","Conflicting sources") else app:t("Documentado em fonte pública","Documented in a public source")
	ui:card(state,app:t("Consultado em ","Checked on ") .. DB.date .. "\n" .. localized(app,entry.notes or {
		"Os campos ausentes continuam abertos para verificação.","Missing fields remain open for verification."}))
	local fields = {
		{"Descrição","Description",entry.description}, {"Raridade","Rarity",Browse.name(app,entry.rarity)},
		{"Habilidades","Abilities",entry.abilities}, {"Obtenção","Obtaining",entry.obtain},
		{"Requisitos","Requirements",entry.requirements}, {"Localização","Location",entry.location},
		{"Recompensas","Rewards",entry.rewards}, {"NPCs","NPCs",entry.npcs},
		{"Estatísticas","Statistics",entry.stats}, {"Evolução","Evolution",entry.evolution},
	}
	if entry.min then
		table.insert(fields,1,{"Faixa publicada","Published range",entry.min .. "–" .. entry.max})
	end
	for _, f in ipairs(fields) do ui:card(app:t(f[1],f[2]),localized(app,f[3])) end
	local related = DB.related(entry)
	if #related > 0 then
		ui:section(app:t("Nesta região","In this region"))
		for _, row in ipairs(related) do ui:button(row.name,function() app:openEntry(row.id) end) end
	end
	ui:section(app:t("Fontes consultadas","Sources consulted"))
	for _, link in ipairs(entry.sources) do
		local field=ui:field(app:t("Endereço da fonte","Source address"),link)
		field.TextEditable=false
	end
end

function Database.render(app,ui,fixed)
	local categoryId = fixed or app:choice("dbCategory","all")
	local favorites = if app.tab=="Favorites" then app.model.saved else nil
	local obtained = if app:choice("dbObtained","all")=="obtained" then app.model.obtained else nil
	local function choose(key,v) app.model.choices[app.tab.."/dbPage"]=1 app:choose(key,v) end
	if not fixed then
		local values={"all"}
		for _, cat in ipairs(DB.categories) do table.insert(values,cat[1]) end
		ui:select(app:t("Categoria","Category"),categoryId,values,function(v) choose("dbCategory",v) end,
			function(v) return category(app,v) end)
	end
	local rarities={"all","Common","Uncommon","Rare","Epic","Legendary","Mythical","?"}
	local rarity=app:choice("dbRarity","all")
	ui:select(app:t("Raridade","Rarity"),rarity,rarities,function(v) choose("dbRarity",v) end,function(v) return Browse.name(app,v) end)
	local sort=app:choice("dbSort",if favorites then "recent" else "az")
	local sorts={az=app:t("Nome A–Z","Name A–Z"),za=app:t("Nome Z–A","Name Z–A"),level=app:t("Nível","Level"),recent=app:t("Favoritos recentes","Recent favorites")}
	ui:select(app:t("Ordenar","Sort"),sort,if favorites then {"recent","az","za","level"} else {"az","za","level"},function(v) choose("dbSort",v) end,function(v) return sorts[v] end)
	ui:toggle(app:t("Somente concluídos","Completed only"),obtained~=nil,function(v) choose("dbObtained",if v then "obtained" else "all") end)
	local rows = Search.filter(DB.rows,app.query,categoryId,rarity,sort,favorites,obtained)
	local pages=math.max(1,math.ceil(#rows/6))
	local page=math.clamp(app:choice("dbPage",1),1,pages)
	ui:section(string.format(app:t("%d resultados · página %d/%d","%d results · page %d/%d"),#rows,page,pages))
	if #rows==0 then
		ui:card(app:t("Nenhuma ficha encontrada","No entries found"),app:t("Ajuste a pesquisa ou marque favoritos nas fichas.","Adjust your search or save favorites on entry pages."))
	end
	for i=(page-1)*6+1,math.min(#rows,page*6) do
		local row=rows[i]
		local name,icon=category(app,row.category)
		local body = name .. "  ·  " .. Browse.name(app,row.rarity)
		if row.location then body ..= "\n" .. row.location end
		if app.model.obtained[row.id] then body ..= app:t("\nConcluído","\nCompleted") end
		local detail=ui:card(row.name,body)
		Icon.draw(detail.Parent,icon,app:accent())
		ui:button(app:t("Abrir ficha","Open entry") .. "  ·  " .. row.name,function() app:openEntry(row.id) end)
	end
	if page>1 then ui:button(app:t("Anterior","Previous"),function() app:choose("dbPage",page-1) end) end
	if page<pages then ui:button(app:t("Próxima","Next"),function() app:choose("dbPage",page+1) end) end
end
return Database
