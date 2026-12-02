local Main = require(script.Parent.Parent.Main)
local Bootstrap = {}
-- Optional file functions are passed explicitly. Names never imply executor support.
function Bootstrap.start(optional)
	optional = optional or {}
	local adapter
	local ok,http = pcall(function() return game:GetService("HttpService") end)
	if ok and http and type(optional.read)=="function" and type(optional.write)=="function" then
		adapter = {
			read=optional.read,write=optional.write,
			encode=function(value) return http:JSONEncode(value) end,
			decode=function(text) return http:JSONDecode(text) end,
		}
	end
	return Main.start({storage=adapter})
end
return Bootstrap
