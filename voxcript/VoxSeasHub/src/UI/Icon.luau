-- Small category pictograms drawn with built-in UI primitives.
local C = require(script.Parent.Components)
local Icon = {}
function Icon.draw(parent,kind,color)
	local holder=C.make("Frame",parent,{Name="CategoryIcon",Size=UDim2.fromOffset(24,24),
		BackgroundTransparency=1,LayoutOrder=-1})
	local function shape(x,y,w,h,angle,round)
		local p=C.make("Frame",holder,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
			BackgroundColor3=color,BorderSizePixel=0,Rotation=angle or 0})
		if round then C.round(p,round) end
	end
	if kind=="fruit" then shape(4,8,17,15,0,8) shape(12,2,9,4,-30,2)
	elseif kind=="sword" then shape(11,1,4,17,35,1) shape(4,15,13,3,35,1) shape(6,18,3,6,35,1)
	elseif kind=="person" or kind=="skull" then shape(8,1,9,9,0,5) shape(4,12,17,10,0,4)
	elseif kind=="gem" then shape(5,5,15,15,45,2)
	elseif kind=="bolt" then shape(7,1,5,13,35,1) shape(13,11,5,13,35,1)
	elseif kind=="map" then shape(2,5,7,16,-10,1) shape(10,3,6,16,0,1) shape(17,5,6,16,10,1)
	else shape(3,3,8,18,0,1) shape(13,3,8,18,0,1) end
	return holder
end
return Icon
