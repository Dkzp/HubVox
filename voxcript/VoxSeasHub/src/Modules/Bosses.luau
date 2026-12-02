local D = require(script.Parent.Parent.Data.Catalog)
local B = require(script.Parent.Parent.UI.Browse)
return function(app,ui)
	local function t(a,b) return app:t(a,b) end
	ui:button(t("Consultar todos os chefes","Browse all bosses"),function()
		app.model.choices["Database/dbCategory"]="bosses"
		app:navigate("Database")
	end)
	ui:card(t("Preparar o encontro","Plan an encounter"),t("Sugestão do Hub: observe um ciclo de ataques antes de se aproximar. Registre a vitória após a luta.",
		"Hub tip: observe an attack cycle before moving in. Log a win after the fight."))
	for _, row in ipairs(D.bosses) do
		local name = row[1]
		local count = app.model.defeats[name] or 0
		local access = if row[5] then t("Chave da sala","Room key") .. "  " .. row[5] .. B.source(D,"Keys")
			else t("Requisito de acesso não verificado.","Entry requirement unverified.")
		ui:card(name,(row[2] or t("Em alto-mar","Open sea")) .. "   ·   " .. t("Recompensa","Reward") .. "  " .. row[3] .. "\n" ..
			access .. "\n" .. t("Intervalo não verificado.","Respawn interval unverified.") .. B.source(D,row[4]))
		ui:button(t("Registrar vitória","Log victory") .. "   ·   " .. count,function()
			app.model.defeats[name] = count+1
			app:submit(true)
		end)
	end
end
