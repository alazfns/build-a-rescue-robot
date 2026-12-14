-- Paylaşılan panel kaplaması. Yalnız menü oluşturulurken çalışır.
local function wash(parent, from, to, angle)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(from,to)
	g.Rotation = angle
	g.Parent = parent
end
local white = Color3.new(1,1,1)
local ice = Color3.fromRGB(128,231,255)
local function plate(parent, x, y, w, h, tint, tilt)
	local p = Instance.new("Frame")
	p.BorderSizePixel = 0
	p.Position,p.Size = UDim2.fromOffset(x,y),UDim2.fromOffset(w,h)
	p.BackgroundColor3,p.Rotation = tint,tilt or 0
	p.Parent = parent
	Instance.new("UICorner",p).CornerRadius = UDim.new(1,0)
	return p
end
return function(obj,theme)
	if obj:IsA("TextButton") then
		wash(obj,white,Color3.fromRGB(211,225,253),85)
	elseif obj:IsA("Frame") then
		if obj.Name=="ExtrasPanel" or obj.Name=="ProgressPanel" or obj.Name=="MainPanel" then
			obj.BackgroundColor3 = white
			wash(obj,Color3.fromRGB(24,55,87),Color3.fromRGB(10,16,39),67)
			local planet = plate(obj,19,17,34,34,white)
			wash(planet,Color3.fromRGB(255,212,100),Color3.fromRGB(237,71,53),66)
			plate(obj,11,32,50,4,ice,-22)
			plate(obj,49,13,5,5,white)
			for i=0,2 do
				plate(obj,681+i*11,25,6,17,ice:Lerp(theme.panel,i*0.26),24)
			end
			local rule = plate(obj,20,61,753,2,white)
			wash(rule,ice,theme.panel,0)
		elseif obj.BackgroundColor3 == theme.card and obj.BackgroundTransparency == 0 then
			wash(obj,white,Color3.fromRGB(182,199,234),82)
		end
	end
end
