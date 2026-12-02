local Layout = {}

function Layout.fit(viewW, viewH, percent)
	local scale = math.clamp(percent, 80, 125) / 100
	local width = math.min(760, math.max(1, math.floor((viewW - 12) / scale)))
	local height = math.min(534, math.max(1, math.floor((viewH - 12) / scale)))
	return width, height, scale, width < 580
end

function Layout.position(x, y, viewW, viewH, width, height)
	return math.clamp(x, 0, math.max(0, viewW - width)), math.clamp(y, 0, math.max(0, viewH - height))
end

return Layout
