local Search = {}
local accents = {
	["á"]="a",["à"]="a",["ã"]="a",["â"]="a",["ä"]="a",["Á"]="a",["À"]="a",["Ã"]="a",["Â"]="a",
	["é"]="e",["ê"]="e",["É"]="e",["Ê"]="e",["í"]="i",["Í"]="i",["ó"]="o",["ô"]="o",["õ"]="o",["Ó"]="o",["Ô"]="o",["Õ"]="o",
	["ú"]="u",["ü"]="u",["Ú"]="u",["ç"]="c",["Ç"]="c",
}
function Search.normalize(text)
	local normalized = string.gsub(tostring(text), "[\194-\244][\128-\191]+", accents)
	return string.lower(normalized)
end
function Search.filter(rows, query, category, rarity, order, favorites, obtained)
	local words, matches = {}, {}
	for word in string.gmatch(Search.normalize(query),"%S+") do table.insert(words,word) end
	for _, row in ipairs(rows) do
		local include = (category == "all" or row.category == category) and (rarity == "all" or row.rarity == rarity)
		include = include and (not favorites or favorites[row.id] ~= nil) and (not obtained or obtained[row.id] == true)
		if include then
			for _, word in ipairs(words) do
				if not string.find(row.search,word,1,true) then include = false break end
			end
		end
		if include then table.insert(matches,row) end
	end
	table.sort(matches,function(a,b)
		if order == "level" and (a.min or math.huge) ~= (b.min or math.huge) then return (a.min or math.huge)<(b.min or math.huge) end
		if order == "recent" and favorites and favorites[a.id] ~= favorites[b.id] then return favorites[a.id]>favorites[b.id] end
		if order == "za" then return a.sort > b.sort end
		return a.sort < b.sort
	end)
	return matches
end
return Search
