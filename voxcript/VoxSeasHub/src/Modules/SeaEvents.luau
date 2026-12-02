local D = require(script.Parent.Parent.Data.Catalog)
local B = require(script.Parent.Parent.UI.Browse)
return function(app,ui)
	local function t(a,b) return app:t(a,b) end
	ui:card("Sea Beast",t("Encontro em alto-mar. A ficha cita Sea Essence e Abyssal Beast Heart. Intervalo não verificado.",
		"Open-sea encounter. The entry lists Sea Essence and Abyssal Beast Heart. Interval unverified.") .. B.source(D,"Sea"))
	ui:card(t("Navios inimigos","Enemy ships"),t("A nota de 18/11 descreve encontros ao navegar de Chalupa. Recompensas não verificadas.",
		"The Nov 18 notes describe encounters when sailing a Chalupa. Rewards unverified.") .. B.source(D,"Patch"))
	ui:card(t("Embarcações e exploração","Vessels and exploration"),table.concat(D.ships,"  ·  ") .. "\n" ..
		t("Para obter a Chalupa, procure o Shipwright. Antes de partir, marque o destino na bússola.",
		"See the Shipwright for a Chalupa. Mark a destination on your compass before leaving.") .. B.source(D,"Ship") .. B.source(D,"Ships"))
	ui:card("Marine Fort",t("O resumo comunitário de 26/11 relata baús de cofre por contribuição durante a incursão. Confira o painel do evento no jogo.",
		"The Nov 26 community report describes vault chests based on raid contribution. Check the in-game event panel.") .. B.source(D,"Fort"))
	local tags = {"Sea Beast","Marine Fort","ships","voyage"}
	local function display(v)
		if v == "ships" then return t("Navios inimigos","Enemy ships") end
		if v == "voyage" then return t("Travessia","Crossing") end
		return v
	end
	local selected = app:choice("activity",tags[1])
	ui:select(t("Atividade observada","Observed activity"),selected,tags,function(v) app:choose("activity",v) end,display)
	ui:button(t("Anotar no diário","Log activity"),function() app.model:voyage(selected) app:submit(true) end)
	local log = {}
	for i = #app.model.voyages,1,-1 do table.insert(log,i .. "   " .. display(app.model.voyages[i])) end
	ui:card(t("Diário marítimo","Voyage log"),if #log > 0 then table.concat(log,"\n") else t("Nenhuma viagem registrada.","No voyages logged."))
end
