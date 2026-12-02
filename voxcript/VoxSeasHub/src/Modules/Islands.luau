local D = require(script.Parent.Parent.Data.Catalog)
local B = require(script.Parent.Parent.UI.Browse)
return function(app,ui)
	local function t(a,b) return app:t(a,b) end
	ui:button(t("Abrir atlas completo","Open full atlas"),function() app:navigate("Atlas") end)
	local favorites = app.model.favorites
	local only = app:choice("only","all") == "favorites"
	ui:card(t("Navegação","Navigation"),t("Marque uma missão na bússola do jogo. O Mirror Keeper oferece viagens a ilhas já visitadas mediante Gold.",
		"Track a quest on the in-game compass. The Mirror Keeper offers Gold travel to previously visited islands.") .. B.source(D,"Patch"))
	ui:toggle(t("Somente favoritas","Favorites only"),only,function(v) app:choose("only",if v then "favorites" else "all") end)
	B.list(app,ui,D.islands,function(row) return not only or favorites[row[1]] end,function(row)
		local quests = {}
		for _, q in ipairs(D.quests) do if q[4] == row[1] then table.insert(quests,q[1]) end end
		local unknown = t("não verificado","unverified")
		local levels = if row[2] then row[2] .. "–" .. row[3] else unknown
		local npcSource = if row[5] then B.source(D,row[5]) else ""
		ui:card(row[1],t("Faixa sugerida","Suggested range") .. "  " .. levels .. "\nNPC  " .. (row[4] or unknown) ..
			"\n" .. t("Missões","Quests") .. "  " .. (if #quests > 0 then table.concat(quests,", ") else unknown) .. B.source(D,"Map") .. B.source(D,"Q") .. npcSource)
		ui:button(if favorites[row[1]] then t("★ Remover favorita","★ Remove favorite") else t("☆ Favoritar ilha","☆ Favorite island"),function()
			favorites[row[1]] = not favorites[row[1]]
			app:render(true)
		end)
	end)
end
