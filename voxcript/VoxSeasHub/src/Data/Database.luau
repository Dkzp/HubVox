local Legacy = require(script.Parent.Catalog)
local Extra = require(script.Parent.Expanded)
local Search = require(script.Parent.Parent.Core.Search)
local DB = {date="2026-12-02",rows={},byId={},categories={
	{"fruits","Frutas","Fruits","fruit"}, {"weapons","Armas e espadas","Weapons and swords","sword"},
	{"races","Raças","Races","person"}, {"styles","Estilos de luta","Fighting styles","bolt"},
	{"npcs","NPCs","NPCs","person"}, {"quests","Missões","Quests","book"},
	{"islands","Ilhas","Islands","map"}, {"bosses","Chefes","Bosses","skull"},
	{"items","Itens e acessórios","Items and accessories","gem"}, {"systems","Sistemas e mar","Systems and sea","map"},
}}
local function add(category,name,fields,source)
	local id = category .. "/" .. name
	assert(not DB.byId[id],"Duplicate database ID: " .. id)
	local row = fields or {}
	row.id,row.category,row.name = id,category,name
	row.sources = row.sources or {source}
	row.rarity = row.rarity or "?"
	row.status = row.status or "documented"
	DB.byId[id] = row
	table.insert(DB.rows,row)
	return row
end
local function url(key) return "https://" .. Legacy.sources[key] end
local function pair(pt,en) return {pt,en} end
for _, f in ipairs(Legacy.fruits) do
	add("fruits",f[1],{rarity=f[2],abilities=f[3],sources={url("F"),url("FM")}},url("F"))
end
DB.byId["fruits/Elastic"].status = "conflict"
DB.byId["fruits/Elastic"].notes = pair("Raridade diverge entre Rare e Legendary nas fontes.","Sources disagree between Rare and Legendary.")
table.insert(DB.byId["fruits/Elastic"].sources,"https://voxseasbrasil.com.br/updates/21-11-2026/")
DB.byId["fruits/Mirror"].obtain = pair("Vox Gacha ou loja de frutas.","Vox Gacha or fruit shop.")
DB.byId["fruits/Mirror"].abilities = "Mirror Prison · Mirror Pull · Mirror Flash · Mirror Ultra Flash · Mirror Rift"
DB.byId["fruits/Mirror"].notes = pair("Fontes divergem sobre maestria. Consulte os requisitos no jogo.","Sources disagree on mastery thresholds. Check the in-game requirements.")
table.insert(DB.byId["fruits/Mirror"].sources,url("Mirror"))
local enrichedFruits = {
	{"Frozen","Ice Bow · Ice Breaker · Blizzard Lance · Permafrost · Ice Drift",
		"Poderes de gelo, com ataques e deslocamento descritos na ficha.",
		"Ice powers with attacks and movement documented in the entry."},
	{"Zen","Transformation · Celestial Barrage · Celestial Flight · Divine Palm Strike · Peace of Mind · Divine Punishment",
		"A ficha documenta transformação e técnicas de combate e voo.",
		"The entry documents transformation, combat moves and flight."},
}
for _, f in ipairs(enrichedFruits) do
	local row=DB.byId["fruits/"..f[1]]
	row.abilities,row.description=f[2],pair(f[3],f[4])
	row.obtain=pair("Vox Gacha ou loja de frutas.","Vox Gacha or fruit shop.")
	row.notes=pair("Requisitos de maestria divergem dos guias agregados.","Mastery thresholds differ from aggregate guides.")
	table.insert(row.sources,"https://voxseas.com.br/vox-fruits/"..string.lower(f[1]))
end
DB.byId["fruits/Mirror"].description=pair("Técnicas de espelhos com prisão e deslocamento.","Mirror-based prison and movement techniques.")
for _, row in ipairs(DB.rows) do
	if row.category=="fruits" and not row.obtain then
		row.obtain=pair("Vox Gacha segundo a ficha geral. Disponibilidade individual em loja não verificada.",
			"Vox Gacha according to the general entry. Individual shop availability unverified.")
		table.insert(row.sources,"https://voxseas.com.br/vox-fruits/mirror")
	end
end
for _, item in ipairs(Legacy.items) do
	local category = if item[2] == "weapon" then "weapons" else "items"
	add(category,item[1],{rarity=item[3],abilities=item[5],kind=item[2]},url(item[4]))
end
for _, w in ipairs(Extra.weapons) do add("weapons",w[1],{rarity=w[2],abilities=w[3],kind="weapon"},url("W")) end
for _, m in ipairs(Extra.materials) do add("items",m[1],{rarity=m[2],kind="material"},url("M")) end
for _, a in ipairs(Extra.accessories) do add("items",a,{kind="accessory"},url("A")) end
for _, key in ipairs(Extra.keys) do
	add("items",key[1],{location=key[2],kind="key",description=pair("Chave usada na sala do chefe da região indicada.","Key used at the boss room in the listed region.")},url("Keys"))
end
for _, r in ipairs(Extra.races) do
	add("races",r[1],{description=pair(r[2],r[3])},"https://voxseas.com.br/races/" .. string.lower(r[1]))
end
for _, style in ipairs(Legacy.styles) do
	add("styles",style[1],{abilities=style[2] .. " · " .. style[3]},url("S"))
end
DB.byId["styles/Fire Phantom Kick"].abilities = "El Diablo · Flying Kick · Rapid Collier · Triple Crown Drive"
DB.byId["styles/Hand-to-Hand"].obtain = pair("Estilo inicial segundo o guia.","Starting style according to the guide.")
DB.byId["styles/Fire Phantom Kick"].sources={"https://voxseas.com.br/fighting-styles/fire-phantom-kick",url("S")}
for _, npc in ipairs(Extra.npcs) do add("npcs",npc,{},"https://voxseas.com.br/npcs") end
local function npc(name,pt,en,location,source)
	local row = DB.byId["npcs/"..name]
	row.description,row.location = pair(pt,en),location
	table.insert(row.sources,source)
end
npc("Vox Gacha","Distribuição aleatória de frutas. A ficha registra intervalo de 2 horas e custo máximo entre 3.000 Gold e nível × 30.",
	"Random fruit distribution. The entry lists a two-hour interval and cost max(3,000 Gold, level × 30).",
	"Harbor Island / Wandering Bastille","https://voxseas.com.br/npcs/vox-gacha")
npc("Blacksmith","Forja de itens e melhoria de equipamentos.","Item crafting and equipment upgrades.","Harbor Island","https://voxseas.com.br/npcs/blacksmith")
npc("Mirror Keeper","Viagem para ilhas já descobertas, com cobrança em Gold.","Travel to discovered islands for Gold.",nil,url("Patch"))
npc("Pawnbroker","Mapas de tesouro e tutorial de escavação.","Treasure maps and digging tutorial.","Harbor Island",url("Patch"))
npc("Sky Hermit | Heavenstep Trainer","Treinador de Heavenstep.","Heavenstep trainer.","Solmar Island",url("Solmar"))
npc("Weapons Dealers","Venda de equipamentos.","Equipment sales.","Solmar Island / Circus Town",url("Circus"))
npc("Shipwright","Obtenção da Chalupa.","Obtaining the Chalupa.",nil,url("Ship"))
for _, island in ipairs(Legacy.islands) do
	add("islands",island[1],{min=island[2],max=island[3],location=island[1],npcs=island[4]},url("Map"))
end
for _, name in ipairs({"Dark Arena","Heavenstep Mountain","Kraken's Rest"}) do add("islands",name,{location=name},"https://voxseas.com.br/islands") end
for _, name in ipairs({"Golden Dunes","Prison","Valoria","Nerúvia","Vulcan Island","Ashforge Bastion","Marine Ford"}) do
	local row = DB.byId["islands/"..name]
	row.status = "conflict"
	row.notes = pair("Faixas de nível divergem entre fontes. A faixa mostrada vem do mapa citado.","Level bands differ between sources. The displayed band follows the cited map.")
	table.insert(row.sources,"https://voxseas.com.br/islands")
	table.insert(row.sources,url("Route"))
end
for _, q in ipairs(Legacy.quests) do
	add("quests",q[1],{min=q[2],max=q[3],location=q[4],sources={url("Q"),url("Route")}},url("Q"))
end
DB.byId["quests/Defeat Pirates"].description = pair("Derrote 4 Cutlass Pirate e 4 Flint Pirate.","Defeat 4 Cutlass Pirate and 4 Flint Pirate.")
table.insert(DB.byId["quests/Defeat Pirates"].sources,url("Q1"))
for _, boss in ipairs(Legacy.bosses) do
	add("bosses",boss[1],{location=boss[2],rewards=boss[3],requirements=boss[5],sources={url(boss[4]),url("Keys")}},url(boss[4]))
end
for _, boss in ipairs(Extra.bosses) do
	add("bosses",boss[1],{location=boss[2]},"https://voxseasbrasil.com.br/chefes/")
end
for _, name in ipairs({"Black Beard","Tenrai"}) do DB.byId["bosses/"..name].sources={"https://voxseasgame.wiki/bosses/"} end
local systems = {
	{"Market","Negociação de itens e histórico de preços.","Item trading and price history.","https://voxseasbrasil.com.br/updates/26-11-2026/"},
	{"Marine Fort","Incursão marítima com recompensas por contribuição.","Sea raid with contribution-based rewards.","https://voxseasbrasil.com.br/updates/26-11-2026/"},
	{"Vox Armor","A nota de 18/11 descreve interação de inimigos com defesas Logia.","The Nov 18 note describes enemy interaction with Logia defenses.",url("Patch")},
	{"Treasure Hunt","Exploração guiada por mapas do Pawnbroker.","Exploration using Pawnbroker maps.",url("Patch")},
	{"Gold","Moeda citada no comércio, navegação e obtenção de frutas.","Currency documented for trading, travel and fruit acquisition.",url("Patch")},
	{"Progression","Personagem e maestria têm progressão própria. Planeje pelas missões disponíveis.","Character and mastery have their own progression. Plan around available quests.",url("S")},
}
for _, s in ipairs(systems) do add("systems",s[1],{description=pair(s[2],s[3])},s[4]) end
for _, ship in ipairs(Legacy.ships) do add("systems",ship,{kind="ship"},url("Ships")) end
DB.byId["systems/Chalupa"].obtain = pair("Converse com o Shipwright.","Speak with the Shipwright.")
table.insert(DB.byId["systems/Chalupa"].sources,url("Ship"))

local cached = false
function DB.prepare()
	if cached then return end
	for _, row in ipairs(DB.rows) do
		assert(type(row.name) == "string" and #row.sources > 0,"Invalid entry")
		for _, link in ipairs(row.sources) do assert(string.sub(link,1,8)=="https://","Invalid source URL") end
		row.sort = Search.normalize(row.name) .. "/" .. row.category
		row.search = Search.normalize(table.concat({row.name,row.category,row.location or "",row.abilities or "",
			row.description and row.description[1] or "",row.description and row.description[2] or ""}," "))
	end
	cached = true
end
function DB.related(entry)
	local rows = {}
	if entry.category ~= "islands" then return rows end
	for _, row in ipairs(DB.rows) do
		if row.category ~= "islands" and row.location and string.find(row.location,entry.name,1,true) then table.insert(rows,row) end
	end
	return rows
end
DB.prepare()
return DB
