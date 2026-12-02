local D = require(script.Parent.Parent.Data.Catalog)
local B = require(script.Parent.Parent.UI.Browse)
return function(app,ui)
	local function t(a,b) return app:t(a,b) end
	local category = B.filter(app,ui,"category",t("Categoria","Category"),{"weapon","material","accessory"})
	local rarity = B.filter(app,ui,"rarity",t("Raridade","Rarity"),D.rarities)
	B.list(app,ui,D.items,function(row)
		return (category == "all" or category == row[2]) and (rarity == "all" or rarity == row[3])
	end,function(row)
		local name = row[1]
		local entry = app.model.stock[name] or {held = 0,target = 0}
		local remaining = math.max(0,entry.target-entry.held)
		ui:card(name,B.name(app,row[2]) .. "  ·  " .. B.name(app,row[3]) .. "\n" .. t("Faltam","Remaining") .. "  " .. remaining .. B.source(D,row[4]))
		local held = ui:field(t("Quantidade anotada","Recorded quantity"),entry.held)
		local target = ui:field(t("Meta de coleta","Collection target"),entry.target)
		ui:button(t("Salvar contagem","Save count") .. "  ·  " .. name,function() app:submit(app.model:collect(name,held.Text,target.Text)) end)
	end)
	ui:card(t("Comércio","Trading"),t("O Market do jogo lista itens negociáveis. A nota de 18/11 descreve uma média de sete dias por nível de melhoria. Consulte os preços dentro do jogo.",
		"The in-game Market lists tradable items. The Nov 18 notes describe a seven-day average per upgrade level. Check prices in game.") .. B.source(D,"Patch"))
end
