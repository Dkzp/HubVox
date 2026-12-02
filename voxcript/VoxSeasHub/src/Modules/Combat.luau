local D = require(script.Parent.Parent.Data.Catalog)
return function(app,ui)
	local function t(a,b) return app:t(a,b) end
	local m = app.model
	ui:card(t("Treino simulado","Simulated training"),string.format(t("Alvo local · %d/100 de vida · %d acertos","Local target · %d/100 health · %d hits"),m.dummy,m.hits))
	for _, amount in ipairs({10,25}) do
		ui:button(t("Golpe de treino","Practice hit") .. "   −" .. amount,function()
			if m:train(amount) then app:render(true) else app.window:notice(t("Reinicie o alvo.","Reset the target."),true) end
		end)
	end
	ui:button(t("Reiniciar alvo","Reset target"),function() m.dummy,m.hits = 100,0 app:render(true) end)
	ui:section(t("Estilos e habilidades","Styles and abilities"))
	for _, row in ipairs(D.styles) do ui:card(row[1],row[2] .. " · " .. row[3] .. "\n↗ " .. D.sources.S) end
	ui:section(t("Armas e técnicas","Weapons and moves"))
	for _, row in ipairs(D.items) do if row[2] == "weapon" then ui:card(row[1],row[5] .. "\n↗ " .. D.sources.W) end end
	ui:card("Defeat Pirates",t("Alvos da missão: 4 Cutlass Pirates e 4 Flint Pirates.","Quest targets: 4 Cutlass Pirates and 4 Flint Pirates.") .. "\n↗ " .. D.sources.Q1)
	ui:card("Vox Armor",t("A nota de 18/11 documenta que inimigos de nível 325+ atravessam Logia. Resistências individuais: não verificadas.",
		"The Nov 18 notes report that level 325+ enemies bypass Logia. Individual resistances are unverified.") .. "\n↗ " .. D.sources.Patch)
end
