-- Public editorial snapshot (2026-12-02). Source keys resolve in docs/PESQUISA.md.
local Catalog = {}
Catalog.sources = {
	F = "voxseas.com.br/vox-fruits", FM = "voxseasgame.wiki/fruits/",
	Mirror = "voxseas.com.br/vox-fruits/mirror", Map = "voxseasgame.wiki/map/",
	Q = "voxseas.com.br/quests", Q1 = "voxseas.com.br/quests/defeat-pirates-1-5",
	R = "voxseas.com.br/bosses/rovan-the-bandit-king", N = "voxseas.com.br/bosses/noctis-the-crimson-jester",
	Sea = "voxseas.com.br/bosses/sea-beast", Patch = "voxseas.com.br/updates/2026-11-18",
	Ship = "voxseas.com.br/ships/chalupa", Ships = "voxseas.com.br/ships",
	W = "voxseasgame.wiki/weapons/", S = "voxseasgame.wiki/combat-guide/",
	M = "voxseas.com.br/materials", A = "voxseas.com.br/accessories",
	Keys = "voxseasbrasil.com.br/itens/", Fort = "voxseasbrasil.com.br/updates/26-11-2026/",
	Route = "voxseasbrasil.com.br/guias/missoes/", Solmar = "voxseas.com.br/islands/solmar-island",
	Circus = "voxseas.com.br/islands/circus-town",
}
Catalog.rarities = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "?"}
-- Each move is a documented example, not a complete moveset.
Catalog.fruits = {
	{"Thorn","Common","Thorn Slash"}, {"Weight","Common","Weight Burst"},
	{"Boom","Rare","Grenade Toss"}, {"Elastic","?"}, {"Haze","Rare","Haze Cloud"},
	{"Protection","Rare","Barrier Jump"}, {"Blaze","Epic","Flame Flies"},
	{"Divide","Epic","Cross Slash"}, {"Dust","Epic","Sand Flight"}, {"Vulcanic","Epic"},
	{"Eclipse","Legendary","Dark Blade"}, {"Frozen","Legendary","Ice Bow"},
	{"Mirror","Legendary","Mirror Prison"}, {"Shine","Legendary","Light Kick"},
	{"Orbit","Mythical","Meteor Rain"}, {"Zen","Mythical","Divine Palm Strike"}, {"Poison","?"},
}
Catalog.islands = {
	{"Solmar Island",0,10,"Sky Hermit · Quest Giver","Solmar"}, {"Forbidden Island",10,45}, {"Circus Town",45,80,"Weapons Dealers","Circus"},
	{"Golden Dunes",80,100}, {"Frost Island",115,145}, {"Skull Island",145,150},
	{"Shark Park",150,180}, {"Rustfall",180,230}, {"Prison",230,255},
	{"Valoria",255,285}, {"Windhaven",290,325}, {"Vulcan Island",325,355},
	{"Ashforge Bastion",325,355}, {"Marine Ford",355,400}, {"Nerúvia",400,500},
	{"Harbor Island",nil,nil,"Pawnbroker","Patch"},
}
Catalog.quests = {
	{"Defeat Pirates",1,5,"Solmar Island"}, {"Corrupt Marine",5,10,"Solmar Island"},
	{"Defeat Werewolfs",10,20,"Forbidden Island"}, {"Defeat Prime Werewolfs",20,30,"Forbidden Island"},
	{"Free Old Friends",30,45,"Forbidden Island"}, {"Defeat Jester Pirates",45,55,"Circus Town"},
	{"Defeat Jester Pirate Leader",55,65,"Circus Town"}, {"Defeat The Clowns",65,80,"Circus Town"},
	{"Defeat Desert Outlaw",80,90,"Golden Dunes"}, {"Defeat Desert Ruffians",90,100,"Golden Dunes"},
	{"Defeat Ice Vikings",115,125,"Frost Island"}, {"Defeat Cursed Armors",125,135,"Frost Island"},
	{"Defeat Frost-Cursed",135,145,"Frost Island"}, {"Defeat Boars",145,150,"Skull Island"},
	{"Defeat Sharkmen Patrollers",150,160,"Shark Park"}, {"Defeat Sharkmen Guards",160,170,"Shark Park"},
	{"Defeat Narmers Guard",100,115,"Golden Dunes"}, {"Defeat Sharkmen Apprentice",170,180,"Shark Park"},
	{"Defeat Elite Prison Guards",230,240,"Prison"}, {"Defeat Ice Prison Guards",240,250,"Prison"},
	{"Defeat Lava Prison Guards",250,260,"Prison"},
}
Catalog.bosses = {
	{"Rovan, The Bandit King","Solmar Island","Forge Ember","R","Bandit King Rovan Key"},
	{"Noctis, The Crimson Jester","Circus Town","Jester's Bell","N","Crimson Jester Noctis Key"},
	{"Sea Beast",nil,"Sea Essence","Sea"},
}
Catalog.styles = {
	{"Hand-to-Hand","Basic Jab","Sand Throw"}, {"Ryusui Ken","Kairyuken","Suihadoken"},
	{"Raijin Kenpo","Thunder Jab","Lightning Blitz"}, {"Fire Phantom Kick","El Diablo","Flying Kick"},
}
Catalog.items = {
	{"Cutlass","weapon","Common","W","Moon Fang Slash"}, {"Katana","weapon","Common","W","Air Wave"},
	{"Trident","weapon","Epic","W","Shark Rain"}, {"Musket","weapon","Common","W","Eagle Strike"},
	{"Jester Scythe","weapon","Legendary","W","Madness Slash"},
	{"Wood","material","Common","M"}, {"Iron Rivets","material","Common","M"},
	{"Forge Ember","material","Rare","M"}, {"Storm Silk","material","Epic","M"}, {"Colossus Core","material","Legendary","M"},
	{"Sea Essence","material","?","Sea"}, {"Crimson Grin","accessory","?","A"},
	{"Abyssal Talisman","accessory","?","A"}, {"Deleted Eyes","accessory","Mythical","A"},
}
Catalog.ships = {"Boat","Chalupa","Coffin Boat","Striker Boat"}

function Catalog.forLevel(rows, level)
	local matches = {}
	for _, row in ipairs(rows) do
		if level and row[2] and level >= row[2] and level <= row[3] then table.insert(matches, row) end
	end
	return matches
end

-- Validate identifiers, references and ranges once, at first catalog use.
local function validate(rows)
	local seen = {}
	for _, row in ipairs(rows) do
		assert(type(row[1]) == "string" and row[1] ~= "" and not seen[row[1]], "Invalid catalog name")
		seen[row[1]] = true
	end
	return seen
end
local islands = validate(Catalog.islands)
for _, rows in ipairs({Catalog.fruits,Catalog.items,Catalog.bosses,Catalog.styles,Catalog.quests}) do validate(rows) end
for _, row in ipairs(Catalog.quests) do
	assert(islands[row[4]] and row[2] <= row[3],"Invalid quest route")
end
for _, row in ipairs(Catalog.items) do
	assert(Catalog.sources[row[4]] and table.find(Catalog.rarities,row[3]),"Invalid item metadata")
end
for _, row in ipairs(Catalog.fruits) do
	assert(table.find(Catalog.rarities,row[2]),"Unknown rarity")
end
return Catalog
