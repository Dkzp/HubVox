local D = require(script.Parent.Parent.Data.Catalog)
local B = require(script.Parent.Parent.UI.Browse)
return function(app,ui)
	local function t(a,b) return app:t(a,b) end
	ui:button(t("Fichas completas e favoritos","Full entries and favorites"),function()
		app.model.choices["Database/dbCategory"]="fruits"
		app:navigate("Database")
	end)
	local unknown = t("Não verificada","Unverified")
	local options, index = {}, {}
	for _, fruit in ipairs(D.fruits) do
		table.insert(options,fruit[1])
		index[fruit[1]] = fruit
	end
	local function details(fruit)
		local move = fruit[3] or unknown
		local route = if fruit[1] == "Mirror" then t("Loja ou Vox Gacha","Shop or Vox Gacha") else t("Vox Gacha segundo a ficha geral","Vox Gacha per general entry")
		return B.name(app,fruit[2]) .. "   ·   " .. t("Técnica","Move") .. "  " .. move .. "\n" .. route
	end
	ui:section(t("Comparar frutas","Compare fruits"))
	for _, slot in ipairs({"A","B"}) do
		local selected = app:choice(slot,if slot == "A" then "Thorn" else "Mirror")
		ui:select(slot,selected,options,function(name) app:choose(slot,name) end)
		ui:card(selected,details(index[selected]))
	end
	ui:section(t("Catálogo","Catalog"))
	local rarity = B.filter(app,ui,"rarity",t("Raridade","Rarity"),D.rarities)
	B.list(app,ui,D.fruits,function(row) return rarity == "all" or rarity == row[2] end,function(row)
		ui:card(row[1],details(row) .. B.source(D,"F") .. B.source(D,"FM") .. B.source(D,"Mirror"))
	end)
end
