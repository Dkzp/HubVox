-- Keep references lazy. Looking up one broken tab must not prevent the others from starting.
local Registry = {}
Registry.tabs = {
	{"Dashboard","Painel","Dashboard"}, {"Progression","Progressão","Progression"}, {"Combat","Combate","Combat"},
	{"Bosses","Chefes","Bosses"}, {"Fruits","Frutas","Fruits"}, {"Islands","Ilhas","Islands"},
	{"SeaEvents","Mar aberto","Sea events"}, {"Inventory","Inventário","Inventory"},
	{"Database","Biblioteca","Database"},{"Favorites","Favoritos","Favorites"},
	{"Weapons","Armas e espadas","Weapons and swords"},{"Races","Raças","Races"},
	{"Styles","Estilos de luta","Fighting styles"},{"NPCs","NPCs","NPCs"},{"Quests","Guia de missões","Quest guide"},
	{"Equipment","Itens e acessórios","Items and accessories"},{"Atlas","Atlas completo","Full atlas"},
	{"Stats","Atributos","Stats"}, {"Settings","Ajustes","Settings"},
}
local categories={Database="all",Favorites="all",Weapons="weapons",Races="races",Styles="styles",NPCs="npcs",
	Quests="quests",Equipment="items",Atlas="islands"}
local readers = {
	Dashboard = function() return require(script.Parent.Parent.Modules.Dashboard) end,
	Progression = function() return require(script.Parent.Parent.Modules.Progression) end,
	Combat = function() return require(script.Parent.Parent.Modules.Combat) end,
	Bosses = function() return require(script.Parent.Parent.Modules.Bosses) end,
	Fruits = function() return require(script.Parent.Parent.Modules.Fruits) end,
	Islands = function() return require(script.Parent.Parent.Modules.Islands) end,
	SeaEvents = function() return require(script.Parent.Parent.Modules.SeaEvents) end,
	Inventory = function() return require(script.Parent.Parent.Modules.Inventory) end,
	Stats = function() return require(script.Parent.Parent.Modules.Stats) end,
	Settings = function() return require(script.Parent.Parent.Modules.Settings) end,
}
function Registry.get(id)
	if categories[id] then
		local renderer=require(script.Parent.Parent.Modules.Database)
		return function(app,ui) renderer.render(app,ui,if categories[id]=="all" then nil else categories[id]) end
	end
	local reader = assert(readers[id],"Unknown tab")
	local render = reader()
	assert(type(render) == "function","Invalid tab contract")
	return render
end
return Registry
